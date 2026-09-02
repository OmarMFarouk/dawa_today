import 'package:dawa_today/models/drug_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/ocr.dart';

part 'states.dart';

/// Thin BLoC layer. All domain logic lives in [OCRService]; this cubit only:
///   • holds UI-visible state
///   • calls the service and translates results into states
///   • exposes the minimal surface the UI widgets need
class ScanCubit extends Cubit<ScanStates> {
  ScanCubit({OCRService? service})
    : _service = service ?? OCRService(),
      super(ScanInitial());

  final OCRService _service;

  // ── Read-only accessors for the UI ────────────────────────────────────────

  /// Path of the image currently being scanned / already scanned.
  String? get pickedImagePath => _pickedImagePath;
  String? _pickedImagePath;

  /// Drugs identified in the most recent successful scan.
  List<Product> get recognizedDrugs => _recognizedDrugs;
  List<Product> _recognizedDrugs = const [];

  /// Delegated straight to the service so the UI can stay in sync.
  List<RecentScan> get recentScans => _service.recentScans;

  // ── Navigation helper ─────────────────────────────────────────────────────

  /// Resets transient scan data and returns to the pick step.
  void goToPickStep() {
    _pickedImagePath = null;
    _recognizedDrugs = const [];
    emit(ScanPickStep());
  }

  // ── Load a previous scan without re-running OCR ───────────────────────────

  /// Restores a [RecentScan] from history and jumps straight to the result
  /// step — no API call needed.
  void loadRecent(RecentScan scan) {
    _pickedImagePath = scan.imagePath;
    _recognizedDrugs = List.unmodifiable(scan.drugs);
    emit(ScanSuccess(msg: _resultMessage(_recognizedDrugs.length)));
  }

  // ── Image picking → scan ──────────────────────────────────────────────────

  /// Opens the camera or gallery, then immediately starts the OCR pipeline.
  /// Emits nothing if the user cancels.
  Future<void> pickImage(bool fromCamera) async {
    final path = await _service.pickImage(fromCamera: fromCamera);
    if (path == null) return; // user cancelled — stay on pick step

    _pickedImagePath = path;
    _recognizedDrugs = const [];
    emit(ScanLoading());

    await _runScan(path);
  }

  // ── Internal ──────────────────────────────────────────────────────────────

  Future<void> _runScan(String imagePath) async {
    final result = await _service.scanImage(imagePath);

    switch (result) {
      case OCRSuccess(:final drugs):
        _recognizedDrugs = List.unmodifiable(drugs);
        emit(ScanSuccess(msg: _resultMessage(drugs.length)));

      case OCRFailure(:final message):
        emit(ScanFailure(msg: message));
    }
  }

  String _resultMessage(int count) =>
      count == 0 ? 'No medications detected' : 'Detected $count medication(s)';

  void refreshState() => emit(ScanInitial());

  void removeDrug(Product drug) {
    final updated = List<Product>.from(_recognizedDrugs)
      ..removeWhere((d) => d.id == drug.id);
    _recognizedDrugs = List.unmodifiable(updated);

    // Also update the matching RecentScan in history so reloading it
    // doesn't restore the removed drug.
    _service.patchRecentScan(imagePath: _pickedImagePath!, drugs: updated);

    emit(ScanSuccess(msg: _resultMessage(_recognizedDrugs.length)));
  }
}
