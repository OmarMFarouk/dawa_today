import 'dart:developer';
import 'dart:io';
import 'dart:math' hide log;

import 'package:dawa_today/models/drug_model.dart';
import 'package:dawa_today/apis/drugs.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ── Result type ───────────────────────────────────────────────────────────────

sealed class OCRResult {
  const OCRResult();
}

final class OCRSuccess extends OCRResult {
  const OCRSuccess({required this.drugs, required this.imagePath});
  final List<Product> drugs;
  final String imagePath;
}

final class OCRFailure extends OCRResult {
  const OCRFailure({required this.message});
  final String message;
}

// ── OCRService ────────────────────────────────────────────────────────────────

/// Owns every step of the AI prescription pipeline:
///
///   1. Image picking / copying to persistent storage
///   2. ML Kit OCR
///   3. Block fusion — nearby blocks merged into drug-name candidates
///   4. Candidate keyword extraction via [PrescriptionParser]
///   5. Pre-flight guard — skips clearly-non-drug queries before hitting API
///   6. Drug API look-up with fallback from longest → shortest candidate
///   7. Tiered scoring (exact → brand-stub → prefix → Jaro-Winkler composite)
///   8. De-duplication by product id
///   9. Recent-scan history management (capped at [maxRecentScans])
class OCRService {
  OCRService({DrugsApi? api, int maxRecentScans = 10})
    : _api = api ?? DrugsApi(),
      _maxRecentScans = maxRecentScans;

  final DrugsApi _api;
  final int _maxRecentScans;

  // ── Tuning constants ──────────────────────────────────────────────────────

  /// Minimum confidence to accept a product match.
  static const int _minAcceptScore = 90;

  /// A candidate keyword must have at least this many characters to be sent
  /// to the API. Prevents short noise fragments like "ster", "film", "than"
  /// from triggering spurious lookups.
  static const int _minKeywordLength = 5;

  /// A candidate keyword must consist of at least this many words to be
  /// sent as a multi-word query. Single words below [_minSingleWordLength]
  /// are rejected.
  static const int _minSingleWordLength = 6;

  // ── Caches ────────────────────────────────────────────────────────────────

  final Map<String, List<Product>> _apiCache = {};

  // ── Public state ──────────────────────────────────────────────────────────

  List<RecentScan> get recentScans => List.unmodifiable(_recentScans);
  final List<RecentScan> _recentScans = [];

  /// Called after the user removes a drug from the results screen.
  void patchRecentScan({
    required String imagePath,
    required List<Product> drugs,
  }) {
    final index = _recentScans.indexWhere((s) => s.imagePath == imagePath);
    if (index == -1) return;
    _recentScans[index] = RecentScan(
      imagePath: imagePath,
      drugs: drugs,
      scannedAt: _recentScans[index].scannedAt,
    );
  }

  // ── Image picking ─────────────────────────────────────────────────────────

  Future<String?> pickImage({required bool fromCamera}) async {
    final picked = await ImagePicker().pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (picked == null) return null;
    return _copyToDocuments(picked);
  }

  Future<String> _copyToDocuments(XFile file) async {
    final dir = await getApplicationDocumentsDirectory();
    final scansDir = Directory(p.join(dir.path, 'rx_scans'));
    await scansDir.create(recursive: true);
    final dest = p.join(
      scansDir.path,
      '${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}',
    );
    await File(file.path).copy(dest);
    return dest;
  }

  // ── Main pipeline ─────────────────────────────────────────────────────────

  Future<OCRResult> scanImage(String imagePath) async {
    final recognizer = TextRecognizer();
    try {
      final input = InputImage.fromFilePath(imagePath);
      final result = await recognizer.processImage(input);
      final drugs = await _matchDrugs(result.blocks);

      _pushRecentScan(
        RecentScan(
          imagePath: imagePath,
          drugs: drugs,
          scannedAt: DateTime.now(),
        ),
      );

      return OCRSuccess(drugs: drugs, imagePath: imagePath);
    } catch (e, st) {
      log('OCRService.scanImage error', error: e, stackTrace: st);
      return OCRFailure(message: 'Failed to scan the prescription: $e');
    } finally {
      recognizer.close();
    }
  }

  void _pushRecentScan(RecentScan scan) {
    _recentScans.insert(0, scan);
    if (_recentScans.length > _maxRecentScans) _recentScans.removeLast();
  }

  // ── Block fusion & drug matching ──────────────────────────────────────────

  /// Converts raw OCR blocks into drug matches.
  ///
  /// Key insight: ML Kit often splits a single drug line across multiple
  /// blocks, e.g. "Panadol" in one block and "Extra" in the next.  We fuse
  /// adjacent candidate blocks into a combined query so "panadol extra" is
  /// tried before falling back to "panadol" alone.
  Future<List<Product>> _matchDrugs(List<TextBlock> blocks) async {
    // 1. Pre-filter blocks that are clearly not drug names
    final candidateBlocks = blocks
        .where((b) => !PrescriptionParser.isNonDrugBlock(b.text))
        .toList();

    // 2. Extract candidate lists per block
    final perBlock = candidateBlocks
        .map(
          (b) => _BlockCandidates(
            rawText: b.text,
            candidates: PrescriptionParser.extract(b.text),
          ),
        )
        .where((bc) => bc.candidates.isNotEmpty)
        .toList();

    // 3. Build deduplicated work items.
    //    For every block we also try fusing it with the next block to handle
    //    split brand names (e.g. "Panadol" + "Extra").
    final seen = <String>{};
    final tasks = <Future<Product?>>[];

    for (int i = 0; i < perBlock.length; i++) {
      final bc = perBlock[i];

      // Fused query: merge this block's text with the next block's text
      // so "Panadol\nExtra" becomes "panadol extra" before trying "panadol".
      if (i + 1 < perBlock.length) {
        final fusedText = '${bc.rawText} ${perBlock[i + 1].rawText}';
        final fusedCandidates = PrescriptionParser.extract(fusedText);
        if (fusedCandidates.isNotEmpty) {
          final key = '_fused_${fusedCandidates.first}_${fusedCandidates.last}';
          if (seen.add(key)) {
            tasks.add(_resolveCandidate(fusedCandidates, fusedText));
          }
        }
      }

      // Individual block query
      final dedupKey = '${bc.candidates.first}_${bc.candidates.last}';

      if (seen.add(dedupKey)) {
        tasks.add(_resolveCandidate(bc.candidates, bc.rawText));
      }
    }

    final results = await Future.wait(tasks);

    // De-duplicate by product id, preserving order
    final drugs = <Product>[];
    for (final product in results) {
      if (product != null && !drugs.any((d) => d.id == product.id)) {
        drugs.add(product);
      }
    }
    return drugs;
  }

  // ── Candidate resolution ──────────────────────────────────────────────────

  /// Tries each candidate keyword from longest to shortest.
  /// Returns the first product that clears [_minAcceptScore], or null.
  Future<Product?> _resolveCandidate(
    List<String> candidates,
    String originalText,
  ) async {
    for (final keyword in candidates) {
      // ── Pre-flight guards (prevent junk API calls) ────────────────────────
      if (!_isQueryable(keyword)) continue;

      try {
        log('OCR query: "$keyword" (original: "$originalText")');

        List<Product>? products;
        if (_apiCache.containsKey(keyword)) {
          products = _apiCache[keyword];
          log('Cache hit: $keyword');
        } else {
          final response = await _api.fetchApiDrugs(keyWord: keyword);
          if (response == null || response.toString().startsWith('error'))
            continue;
          products = ProductsModel.fromApiJson(response).products ?? [];
          if (products.isNotEmpty) _apiCache[keyword] = products;
        }

        if (products == null || products.isEmpty) continue;

        final best = _pickBestProduct(
          products: products,
          keyword: keyword,
          candidates: candidates,
          originalText: originalText,
        );

        if (best != null) {
          log(
            'OCR matched: "${best.name}" via "$keyword" (score: ${best.score})',
          );
          return best;
        }
      } catch (e) {
        log('OCR resolve error for "$keyword": $e');
      }
    }
    return null;
  }

  /// Returns false for keywords that are too short, too common, or known
  /// noise fragments — preventing unnecessary API calls.
  ///
  /// Multi-word queries like "coloverin d" (brand + single-letter variant) are
  /// explicitly allowed even though the last token is one character.
  bool _isQueryable(String keyword) {
    if (keyword.length < _minKeywordLength) return false;

    final words = keyword.trim().split(' ');

    if (words.length == 1) {
      // Single-word: must be long enough to be a real brand name
      if (keyword.length < _minSingleWordLength) return false;
    } else {
      // Multi-word: the leading word (the brand) must be substantial;
      // a trailing single letter is the variant suffix and is fine.
      if (words.first.length < 4) return false;
    }

    // Reject keywords that are entirely composed of noise/common words
    if (PrescriptionParser.isPureNoise(keyword)) return false;

    // Reject if majority of tokens have no vowels — Arabic cursive hallucinated
    // as Latin by ML Kit (e.g. "ayel yly atig", "ayl llg ibl").
    final noVowelCount = words
        .where(
          (t) =>
              t.length > 2 &&
              !RegExp(r'[aeiou]', caseSensitive: false).hasMatch(t),
        )
        .length;
    if (noVowelCount > words.length / 2) return false;

    return true;
  }

  // ── Scoring entry point ───────────────────────────────────────────────────

  Product? _pickBestProduct({
    required List<Product> products,
    required String keyword,
    required List<String> candidates,
    required String originalText,
  }) {
    Product? best;
    int bestScore = 0;

    final normKeyword = PrescriptionParser.normalizeForScoring(keyword);
    final normOriginal = PrescriptionParser.normalizeForScoring(originalText);
    // candidates: longest → shortest; last element is the single first word
    final brandStub = PrescriptionParser.normalizeForScoring(candidates.last);

    for (final prod in products) {
      final score = _score(
        product: prod,
        normKeyword: normKeyword,
        normOriginal: normOriginal,
        brandStub: brandStub,
        allCandidates: candidates,
      );

      if (score > bestScore) {
        bestScore = score;
        best = prod;
        best.score = score;
      }
    }

    return (bestScore >= _minAcceptScore) ? best : null;
  }

  // ── Core scoring ──────────────────────────────────────────────────────────

  /// Returns an integer score 0–100 for how well [product] matches the query.
  ///
  /// Tier 1 (100) – exact normalised match against product name or brand
  /// Tier 2 (96)  – brand stub exactly equals product brand (e.g. "panadol")
  ///                 AND query has ≥2 words (strong multi-word brand signal)
  /// Tier 3 (93)  – brand stub exactly equals product brand (single-word query)
  /// Tier 4 (91)  – brand prefix overlap ≥ 85 %
  /// Tier 5       – weighted Jaro-Winkler / Levenshtein / Bigram composite
  ///                 with length-ratio penalty
  int _score({
    required Product product,
    required String normKeyword,
    required String normOriginal,
    required String brandStub,
    required List<String> allCandidates,
  }) {
    final rawName = product.name ?? '';
    if (rawName.isEmpty) return 0;

    final normProduct = PrescriptionParser.normalizeForScoring(rawName);
    if (normProduct.isEmpty) return 0;

    final correctedKeyword = _fixOcrErrors(normKeyword);
    final correctedBrand = _fixOcrErrors(brandStub);

    final productBrand = _extractBrand(normProduct);
    final productFirstWord = normProduct.split(' ').first;

    // ── Tier 1: exact full-name or brand match ────────────────────────────
    for (final kw in [normKeyword, correctedKeyword]) {
      if (normProduct == kw || productBrand == kw) return 100;
    }

    // ── Tier 2/3: brand stub == product brand ─────────────────────────────
    final brandMatch =
        productBrand == brandStub ||
        productBrand == correctedBrand ||
        productFirstWord == brandStub ||
        productFirstWord == correctedBrand;

    if (brandMatch) {
      // Reward multi-word queries more — they carry subtype info
      // (e.g. "panadol extra" beats bare "panadol")
      return allCandidates.first.split(' ').length >= 2 ? 96 : 93;
    }

    // ── Tier 4: brand prefix overlap ─────────────────────────────────────
    for (final stub in [brandStub, correctedBrand]) {
      if (stub.length < 4) continue;
      if (productBrand.startsWith(stub) || stub.startsWith(productBrand)) {
        final overlapRatio =
            min(stub.length, productBrand.length) /
            max(stub.length, productBrand.length);
        if (overlapRatio >= 0.85) return 91;
      }
    }

    // ── Tier 5: composite fuzzy score ─────────────────────────────────────
    double best = 0;

    for (final productTarget in [normProduct, productBrand, productFirstWord]) {
      for (final queryTarget in [
        normKeyword,
        correctedKeyword,
        brandStub,
        correctedBrand,
      ]) {
        if (queryTarget.length < 4) continue;

        final jw = _jaroWinkler(productTarget, queryTarget);
        final lev = _levenshteinSimilarity(productTarget, queryTarget);
        final bigram = _bigramSimilarity(productTarget, queryTarget);

        // Jaro-Winkler dominates — it rewards shared prefixes, ideal for brands
        final composite = (jw * 0.55) + (lev * 0.25) + (bigram * 0.20);

        // Length-ratio penalty: "pan" matching "panadol extra 48 tabs" should
        // score lower than "panadol" matching it.
        final lenRatio = queryTarget.length / max(productTarget.length, 1);
        final penalty = lenRatio < 0.45 ? (0.45 - lenRatio) * 30 : 0.0;

        final adjusted = (composite * 100) - penalty;
        if (adjusted > best) best = adjusted;
      }
    }

    // ── Variant-suffix bonus ──────────────────────────────────────────────
    // Egyptian drugs often differ only by a trailing letter: "coloverin d"
    // vs "coloverin sr".  When the query carries a variant letter AND the
    // product brand ends with that same letter, strongly reward the match.
    // When the query has a variant letter but the product does NOT match it,
    // penalise so the wrong variant never beats the right one.
    final queryWords = normKeyword.split(' ');
    final queryVariant = (queryWords.length >= 2 && queryWords.last.length == 1)
        ? queryWords.last
        : null;

    if (queryVariant != null) {
      final productWords = productBrand.split(' ');
      final productVariant =
          (productWords.length >= 2 && productWords.last.length == 1)
          ? productWords.last
          : null;

      if (productVariant == queryVariant) {
        // Same variant letter — strong positive signal
        best = min(best + 15, 100);
      } else if (productVariant != null && productVariant != queryVariant) {
        // Different variant letter — definite mismatch, hard penalise
        best = max(best - 30, 0);
      }
      // productVariant == null: product has no letter suffix, mild penalty
      else {
        best = max(best - 10, 0);
      }
    }

    // Bonus: longest candidate contains the product's first word
    if (allCandidates.first.contains(productFirstWord)) {
      best = min(best + 5, 100);
    }

    return best.round().clamp(0, 100);
  }

  // ── Brand extractor ───────────────────────────────────────────────────────

  /// Extracts the brand portion of a normalised product name.
  ///
  /// Egyptian drug API names follow: "<brand> [qualifier] [size] [form]"
  ///   "panadol extra 24 f c tabs"  → "panadol"      (stops at "extra")
  ///   "coloverin d 10 mg 20 caps"  → "coloverin d"  (single letter kept — it's the variant)
  ///   "panadol advance 500 mg …"   → "panadol"      (stops at "advance")
  ///   "panax life 20 capsules"     → "panax life"   (both words are brand)
  ///
  /// Single-letter tokens are treated as variant suffixes and kept as part of
  /// the brand (e.g. "coloverin d", "brufen p").  Only dose/form/route words
  /// terminate the brand scan.
  static final _brandTerminators = RegExp(
    r'^(\d|tab|cap|syrup|susp|inj|soln|sol|cream|oint|drop|gel|sachet|'
    r'vial|amp|patch|spray|powder|supp|lozenge|f\.?c|e\.?r|e\.?c|s\.?r|'
    r'mg|mcg|ml|gm|iu|ug|miu|mmol|oral|top|ext|vag|'
    r'extra|advance|joint|migraine|sinus|cold|flu|night|day|'
    r'junior|infant|baby|forte|plus|sr|er|xr|cr|mr)$',
    caseSensitive: false,
  );

  String _extractBrand(String normProductName) {
    final words = normProductName.split(' ');
    final brandWords = <String>[];

    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      if (_brandTerminators.hasMatch(w)) break;

      brandWords.add(w);

      // A single-letter suffix (variant code) always ends the brand scan —
      // nothing meaningful follows it in the brand portion.
      if (w.length == 1) break;

      if (brandWords.length == 3) break; // brand is at most 3 tokens
    }

    return brandWords.isEmpty ? normProductName : brandWords.join(' ');
  }

  // ── Jaro-Winkler ─────────────────────────────────────────────────────────

  double _jaroWinkler(String a, String b, {double p = 0.1}) {
    final jaro = _jaro(a, b);
    if (jaro == 0) return 0;
    int l = 0;
    final maxL = min(4, min(a.length, b.length));
    while (l < maxL && a[l] == b[l]) l++;
    return jaro + (l * p * (1 - jaro));
  }

  double _jaro(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;

    final matchWindow = (max(a.length, b.length) ~/ 2) - 1;
    if (matchWindow < 0) return 0.0;

    final aMatched = List.filled(a.length, false);
    final bMatched = List.filled(b.length, false);
    int matches = 0;

    for (int i = 0; i < a.length; i++) {
      final start = max(0, i - matchWindow);
      final end = min(i + matchWindow + 1, b.length);
      for (int j = start; j < end; j++) {
        if (bMatched[j] || a[i] != b[j]) continue;
        aMatched[i] = true;
        bMatched[j] = true;
        matches++;
        break;
      }
    }

    if (matches == 0) return 0.0;

    int transpositions = 0;
    int k = 0;
    for (int i = 0; i < a.length; i++) {
      if (!aMatched[i]) continue;
      while (!bMatched[k]) k++;
      if (a[i] != b[k]) transpositions++;
      k++;
    }

    return (matches / a.length +
            matches / b.length +
            (matches - transpositions / 2) / matches) /
        3;
  }

  // ── Levenshtein (two-row optimised) ──────────────────────────────────────

  double _levenshteinSimilarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;
    return 1.0 - (_levenshteinDistance(a, b) / max(a.length, b.length));
  }

  int _levenshteinDistance(String a, String b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);

    for (int i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (int j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = [
          prev[j] + 1,
          curr[j - 1] + 1,
          prev[j - 1] + cost,
        ].reduce(min);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }

    return prev[b.length];
  }

  // ── Bigram similarity ─────────────────────────────────────────────────────

  double _bigramSimilarity(String a, String b) {
    if (a.length < 2 || b.length < 2) return 0.0;
    final aG = _bigrams(a);
    final bG = _bigrams(b);
    if (aG.isEmpty || bG.isEmpty) return 0.0;
    return (2.0 * aG.intersection(bG).length) / (aG.length + bG.length);
  }

  Set<String> _bigrams(String text) {
    final s = text.replaceAll(' ', '');
    return {for (int i = 0; i < s.length - 1; i++) s.substring(i, i + 2)};
  }

  // ── OCR error corrections ─────────────────────────────────────────────────

  static final _ocrCorrections = <String, String>{
    'rn': 'm',
    'vv': 'w',
    '0': 'o',
    '1': 'i',
    '5': 's',
    '8': 'b',
    'colorverin': 'coloverin',
    'colouerin': 'coloverin',
    'colorverind': 'coloverind',
  };

  String _fixOcrErrors(String text) {
    var s = text;
    _ocrCorrections.forEach((err, fix) => s = s.replaceAll(err, fix));
    return s;
  }
}

// ── PrescriptionParser ────────────────────────────────────────────────────────

/// Stateless helper that converts raw OCR text blocks into ranked API keyword
/// candidates (longest → shortest).
class PrescriptionParser {
  PrescriptionParser._();

  // ── Patterns ──────────────────────────────────────────────────────────────

  /// Matches any Arabic Unicode character, including presentation forms.
  /// Used to scrub Arabic text at the character level before extraction.
  static final _arabicRange = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
  );

  static final _dosage = RegExp(
    r'\b\d+[\.,]?\d*\s*(mg|mcg|ml|g|iu|ug|miu|mmol|%|gm)\b',
    caseSensitive: false,
  );

  static final _noise = RegExp(
    r'\b('
    r'tab|tablet|tabs|cap|caps|capsule|capsules|amp|amps|ampoule|ampoules|'
    r'vial|vials|syrup|susp|suspension|supp|suppository|inj|injection|'
    r'oint|ointment|cream|drop|drops|sachet|sachets|patch|spray|solution|'
    r'soln|sol|elixir|inf|infusion|oral|powder|'
    r'i\.v|iv|i\.m|im|s\.c|sc|subcut|topical|ext|sublingual|'
    r'once|twice|daily|bid|tid|qid|nocte|mane|prn|sos|stat|od|bd|tds|qds|'
    r'x\d+|no\.\d+|\d+x|\d+\/\d+|'
    r'forte|plus|sr|er|xr|cr|mr|dr|f\.c|e\.c|e\.r|'
    r'box|pack|bottle|tube|'
    r'and|with|for|the|use|film|coated'
    r')\b',
    caseSensitive: false,
  );

  static final _nonAlpha = RegExp(r'[^a-zA-Z0-9 ]');
  static final _whitespace = RegExp(r'\s+');

  /// Tokens that are consonant clusters with no vowels — characteristic of
  /// Arabic cursive being hallucinated as Latin by ML Kit.
  static final _nonsenseToken = RegExp(
    r'^[^aeiou]{4,}$|^([a-z]{1,3}-)+[a-z]{1,3}$',
    caseSensitive: false,
  );

  /// Words that are never part of a drug name — used to reject pure-noise
  /// candidates before hitting the API.
  static final _pureNoiseWords = <String>{
    // Packaging / ingredient noise
    'contains', 'paracetamol', 'caffeine', 'standard', 'absorbed',
    'effective', 'gentle', 'stomach', 'relief', 'faster', 'coated',
    'film', 'than', 'gsk', 'lucan', 'pharmacy', 'ibuprofen',
    'copyright', 'registered', 'trademark',
    // Diagnosis / vitals column (right-side on Egyptian prescriptions)
    'mild', 'right', 'left', 'pleural', 'bilateral',
    'hypertension', 'htn', 'diabetes', 'hyperlipidem',
    'hyperuricem', 'genetic', 'eff', 'pain',
    'bw', 'bp', 'hr', 'rr', 'bt', 'rbgs', 'ldl', 'lol',
  };

  /// Matches blocks that are almost certainly not drug-name lines.
  static final _nonDrugBlocks = RegExp(
    r'\b(manufactured|distributed|by|company|ltd|inc|gmbh|pharma|'
    r'prescribing|information|dosage|administration|contraindications|'
    r'warnings|precautions|adverse|reactions|storage|conditions|'
    r'keep|out|of|reach|children|store|below|30°c)\b',
    caseSensitive: false,
  );

  /// Matches diagnosis / vitals keywords that appear in the right column of
  /// Egyptian prescriptions. Even 2 matches is enough to reject a block.
  static final _diagnosisBlock = RegExp(
    r'\b(htn|hypertension|dm|diabetes|pleural|hyperlipidem|hyperuricem|'
    r'pain:|rbgs|ldl|lol|eff\.|genetic|mild|bilateral|'
    r'bw:|bp:|hr:|rr:|bt:)\b',
    caseSensitive: false,
  );

  // ── Public API ────────────────────────────────────────────────────────────

  /// Returns true if the block is almost certainly not a drug brand line
  /// (diagnosis column, manufacturer info, instructions, legal text, etc.).
  static bool isNonDrugBlock(String text) {
    final lower = text.toLowerCase();

    // Diagnosis/vitals column: 2 matches is enough to reject
    if (_diagnosisBlock.allMatches(lower).length >= 2) return true;

    final matches = _nonDrugBlocks.allMatches(lower).length;
    return matches > 3 || (lower.length > 100 && matches > 1);
  }

  static bool _isNoisyToken(String w) {
    if (w.length > 6) return false; // long words are probably real
    final consonants = w.replaceAll(
      RegExp(r'[aeiou]', caseSensitive: false),
      '',
    );
    return consonants.length / w.length > 0.60 && w.length <= 5;
  }

  /// Returns true when every meaningful word in [keyword] is a known noise
  /// word — used as a pre-flight guard to avoid junk API queries.
  static bool isPureNoise(String keyword) {
    final words = keyword
        .toLowerCase()
        .replaceAll(_nonAlpha, ' ')
        .replaceAll(_whitespace, ' ')
        .trim()
        .split(' ')
        .where((w) => w.length >= 3)
        .toList();

    if (words.isEmpty) return true;
    return words.every((w) => _pureNoiseWords.contains(w));
  }

  /// Extracts a ranked list of candidate query strings from [rawOcrBlock],
  /// longest (most specific) first.
  ///
  /// Pipeline (in order):
  ///   1. Strip Arabic Unicode characters at the character level
  ///   2. Strip Rx / R/ prescription prefix (handles glued form "RDiamicron")
  ///   3. Strip dosage patterns
  ///   4. Strip noise words
  ///   5. Strip non-alphanumeric characters
  ///   6. Tokenise, drop pure-digit tokens, drop consonant-cluster noise tokens
  ///   7. Build candidates from longest to shortest phrase
  ///
  /// Single-letter variant suffixes (D, N, P, S, …) that appear immediately
  /// after a multi-character word are preserved so "ColoVerin D" produces
  /// candidates ["coloverin d", "coloverin"] rather than just ["coloverin"].
  ///
  /// Example:
  /// ```dart
  /// extract("R/ Panadol Extra 500mg Tab x2")  // → ["panadol extra", "panadol"]
  /// extract("RDiamicron - 60 MR tab")          // → ["diamicron"]
  /// extract("ColoVerin D 135mg 30 tabs")       // → ["coloverin d", "coloverin"]
  /// extract("aylällg āųiblųl olyal")           // → []  (Arabic noise → empty)
  /// ```
  static List<String> extract(String rawOcrBlock) {
    var text = rawOcrBlock.toLowerCase();

    // 1. Remove Arabic characters (including any transliterated neighbours)
    text = text.replaceAll(_arabicRange, ' ');

    // 2. Strip Rx / R/ prefix — including when glued to the drug name.
    //    Lookahead (?=[a-z]) ensures we only strip when followed by a letter,
    //    so "rdiamicron" → "diamicron" and "r/ plavix" → "plavix".
    text = text.replaceAll(
      RegExp(r'\br\s*[/\\]?\s*(?=[a-z])', caseSensitive: false),
      '',
    );

    // 3–5. Dosage, noise words, non-alphanumeric
    text = text.replaceAll(_dosage, ' ');
    text = text.replaceAll(_noise, ' ');
    text = text.replaceAll(_nonAlpha, ' ');
    text = text.replaceAll(_whitespace, ' ').trim();

    if (text.length < 3) return [];

    // 6. Tokenise
    final rawWords = text.split(' ');
    final words = <String>[];
    for (int i = 0; i < rawWords.length; i++) {
      final w = rawWords[i];
      if (w.isEmpty) continue;
      if (RegExp(r'^\d').hasMatch(w)) continue; // skip pure-digit tokens

      // Drop consonant-cluster tokens (Arabic cursive hallucinated as Latin)
      if (w.length > 2 && (_nonsenseToken.hasMatch(w) || _isNoisyToken(w)))
        continue;

      if (w.length == 1) {
        // Accept single letter only when it follows a word with ≥ 4 chars
        // (the base brand name) — prevents isolated noise letters.
        if (words.isNotEmpty && words.last.length >= 4) {
          words.add(w);
        }
      } else if (w.length >= 3) {
        words.add(w);
      }
    }

    if (words.isEmpty) return [];

    // 7. Build candidates longest → shortest
    final candidates = <String>[];
    for (int len = words.length; len >= 1; len--) {
      final phrase = words.take(len).join(' ');
      if (phrase.length >= 3) candidates.add(phrase);
    }

    return candidates;
  }

  /// Lightweight normalisation for scoring only: lowercase, strip
  /// non-alphanumeric, collapse whitespace.
  static String normalizeForScoring(String text) => text
      .toLowerCase()
      .replaceAll(_nonAlpha, ' ')
      .replaceAll(_whitespace, ' ')
      .trim();
}

// ── Internal helpers ──────────────────────────────────────────────────────────

class _BlockCandidates {
  const _BlockCandidates({required this.rawText, required this.candidates});
  final String rawText;
  final List<String> candidates;
}

// ── Models ────────────────────────────────────────────────────────────────────

class RecentScan {
  final String imagePath;
  final List<Product> drugs;
  final DateTime scannedAt;

  RecentScan({
    required this.imagePath,
    required this.drugs,
    required this.scannedAt,
  });
}
