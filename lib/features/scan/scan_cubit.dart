import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../data/models/scan_record.dart';
import '../../data/repos/library_repository.dart';
import 'ocr_service.dart';

enum ScanStatus { pick, scanning, result, failure }

class ScanState {
  const ScanState({
    this.status = ScanStatus.pick,
    this.imagePath,
    this.record,
    this.history = const [],
    this.message,
  });

  final ScanStatus status;
  final String? imagePath;
  final ScanRecord? record;
  final List<ScanRecord> history;
  final String? message;

  List<Product> get drugs => record?.drugs ?? const [];
  double get total => drugs.fold(0, (s, p) => s + p.price);

  ScanState copyWith({
    ScanStatus? status,
    String? imagePath,
    ScanRecord? record,
    List<ScanRecord>? history,
    String? message,
    bool clearRecord = false,
  }) => ScanState(
    status: status ?? this.status,
    imagePath: imagePath ?? this.imagePath,
    record: clearRecord ? null : (record ?? this.record),
    history: history ?? this.history,
    message: message,
  );
}

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(this._ocr, this._lib) : super(const ScanState());
  final OCRService _ocr;
  final LibraryRepository _lib;

  Future<void> loadHistory() async =>
      emit(state.copyWith(history: await _lib.scans()));

  Future<void> pick({required bool fromCamera}) async {
    final path = await _ocr.pickImage(fromCamera: fromCamera);
    if (path == null) return;
    await scan(path);
  }

  Future<void> scan(String path) async {
    emit(
      state.copyWith(
        status: ScanStatus.scanning,
        imagePath: path,
        clearRecord: true,
      ),
    );
    try {
      final drugs = await _ocr.scanImage(path);
      final saved = await _lib.addScan(
        ScanRecord(imagePath: path, drugs: drugs, scannedAt: DateTime.now()),
      );
      emit(
        state.copyWith(
          status: ScanStatus.result,
          record: saved,
          history: [saved, ...state.history],
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: ScanStatus.failure,
          message:
              'We could not read this image. Try a sharper, well-lit photo.'
                  .tr(),
        ),
      );
    }
  }

  void open(ScanRecord r) => emit(
    state.copyWith(
      status: ScanStatus.result,
      imagePath: r.imagePath,
      record: r,
    ),
  );

  void reset() =>
      emit(state.copyWith(status: ScanStatus.pick, clearRecord: true));

  Future<void> removeDrug(Product p) =>
      _setDrugs(state.drugs.where((d) => d.id != p.id).toList());

  Future<void> addDrug(Product p) async {
    if (state.drugs.any((d) => d.id == p.id)) return;
    await _setDrugs([...state.drugs, p]);
  }

  Future<void> deleteRecord(ScanRecord r) async {
    emit(
      state.copyWith(
        history: state.history.where((e) => e.id != r.id).toList(),
      ),
    );
    await _lib.deleteScan(r);
  }

  Future<void> clearHistory() async {
    emit(state.copyWith(history: const []));
    await _lib.clearScans();
  }

  Future<void> _setDrugs(List<Product> drugs) async {
    final rec = state.record;
    if (rec == null) return;
    final updated = rec.copyWith(drugs: drugs);
    emit(
      state.copyWith(
        record: updated,
        history: [for (final h in state.history) h.id == rec.id ? updated : h],
      ),
    );
    if (rec.id != null) await _lib.updateScanDrugs(rec.id!, drugs);
  }
}
