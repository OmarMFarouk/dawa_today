import '../../core/util/formatters.dart';

/// Immutable drug record. Favourite state lives in the library, not here.
class Product {
  const Product({
    required this.id,
    required this.name,
    this.nameAr,
    this.code,
    this.category,
    this.form,
    this.active,
    this.uses,
    this.desc,
    this.price = 0,
    this.oldPrice = 0,
    this.dateModified,
    this.image,
    this.company,
    this.shortage = false,
    this.score,
  });

  static const _host = 'https://dwaprices.com/';

  final int id;
  final String name;
  final String? nameAr;
  final String? code;
  final String? category;
  final String? form;
  final String? active;
  final String? uses;
  final String? desc;
  final double price;
  final double oldPrice;
  final String? dateModified;
  final String? image;
  final String? company;
  final bool shortage;

  /// OCR match confidence (0–100). Transient, not persisted.
  final int? score;

  // ── Derived ───────────────────────────────────────────────────────────────

  String get displayName => name.split('||').first.trim();
  String? get arabicName =>
      (nameAr == null || nameAr!.isEmpty || nameAr == 'null') ? null : nameAr;
  String? get imageUrl =>
      (image == null || image!.isEmpty || image!.endsWith('/')) ? null : image;
  String get activeText => active?.split('+').join(' • ').trim() ?? '';
  String get descText => desc?.replaceAll('--', '\n').trim() ?? '';
  String get usesText =>
      uses
          ?.replaceAll('--', ' • ')
          .replaceAll(RegExp(r'\d+\-\s*'), '• ')
          .trim() ??
      '';
  bool get hasPriceChange => oldPrice > 0 && oldPrice.round() != price.round();
  double get priceChangePct =>
      oldPrice <= 0 ? 0 : (price - oldPrice) / oldPrice * 100;

  Product copyWith({String? image, int? score}) => Product(
    id: id,
    name: name,
    nameAr: nameAr,
    code: code,
    category: category,
    form: form,
    active: active,
    uses: uses,
    desc: desc,
    price: price,
    oldPrice: oldPrice,
    dateModified: dateModified,
    image: image ?? this.image,
    company: company,
    shortage: shortage,
    score: score ?? this.score,
  );

  // ── Serialisation ─────────────────────────────────────────────────────────

  /// Parses the dwaprices.com API shape.
  factory Product.fromApi(Map<String, dynamic> j) {
    final updated = int.tryParse('${j['Date_updated']}');
    return Product(
      id: int.parse('${j['id']}'),
      name: '${j['name']}',
      nameAr: j['arabic']?.toString(),
      code: j['barcode']?.toString(),
      price: double.tryParse('${j['price']}') ?? 0,
      oldPrice: double.tryParse('${j['oldprice']}') ?? 0,
      form: j['dosage_form']?.toString(),
      active: j['active']?.toString(),
      category: j['description']?.toString(),
      desc: j['pharmacology']?.toString(),
      uses: j['uses']?.toString(),
      shortage: '${j['shortage']}' != '0' && j['shortage'] != null,
      image: '$_host${j['img']}',
      dateModified: updated == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              updated * 1000,
            ).toIso8601String(),
      company: titleCase('${j['company'] ?? ''}'),
    );
  }

  /// Canonical local format (database + cache).
  factory Product.fromMap(Map<String, dynamic> m) => Product(
    id: m['id'] as int,
    name: m['name'] as String,
    nameAr: m['nameAr'] as String?,
    code: m['code'] as String?,
    category: m['category'] as String?,
    form: m['form'] as String?,
    active: m['active'] as String?,
    uses: m['uses'] as String?,
    desc: m['desc'] as String?,
    price: (m['price'] as num?)?.toDouble() ?? 0,
    oldPrice: (m['oldPrice'] as num?)?.toDouble() ?? 0,
    dateModified: m['dateModified'] as String?,
    image: m['image'] as String?,
    company: m['company'] as String?,
    shortage: m['shortage'] == true || m['shortage'] == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'nameAr': nameAr,
    'code': code,
    'category': category,
    'form': form,
    'active': active,
    'uses': uses,
    'desc': desc,
    'price': price,
    'oldPrice': oldPrice,
    'dateModified': dateModified,
    'image': image,
    'company': company,
    'shortage': shortage,
  };

  /// Row from the v1 `favorites` table (kept so saved drugs survive the update).
  factory Product.fromLegacyRow(Map<String, Object?> r) => Product(
    id: r['id'] as int,
    name: '${r['name']}',
    nameAr: r['nameAr'] as String?,
    code: r['code'] as String?,
    category: r['category'] as String?,
    form: r['form'] as String?,
    active: r['active'] as String?,
    uses: r['uses'] as String?,
    desc: r['description'] as String?,
    price: (r['price'] as num?)?.toDouble() ?? 0,
    oldPrice: (r['oldPrice'] as num?)?.toDouble() ?? 0,
    dateModified: r['dateModified'] as String?,
    image: '$_host${r['image']}',
    company: r['company'] as String?,
    shortage: r['shortage'] == 1,
  );

  @override
  bool operator ==(Object other) => other is Product && other.id == id;
  @override
  int get hashCode => id;
}
