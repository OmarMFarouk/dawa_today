import 'product.dart';

/// One prescription scan kept in history.
class ScanRecord {
  const ScanRecord({
    this.id,
    required this.imagePath,
    required this.drugs,
    required this.scannedAt,
  });

  final int? id;
  final String imagePath;
  final List<Product> drugs;
  final DateTime scannedAt;

  ScanRecord copyWith({int? id, List<Product>? drugs}) => ScanRecord(
    id: id ?? this.id,
    imagePath: imagePath,
    drugs: drugs ?? this.drugs,
    scannedAt: scannedAt,
  );
}
