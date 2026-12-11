import 'package:easy_localization/easy_localization.dart';

/// Dosage-form filter options. [key] is matched against the API `form` field.
enum DrugForm {
  tablet('Tablet', 'tablet'),
  capsule('Capsule', 'capsule'),
  syrup('Syrup', 'syrup'),
  injection('Injection', 'vial'),
  cream('Cream / Ointment', 'cream'),
  drops('Drops', 'drops'),
  spray('Spray', 'spray'),
  suppository('Suppository', 'suppository'),
  sachet('Sachet / Powder', 'sachet'),
  gel('Gel', 'gel');

  const DrugForm(this.label, this.key);
  final String label;
  final String key;

  String get title => label.tr();

  bool matches(String? form) {
    final f = (form ?? '').toLowerCase();
    if (this == cream) return f.contains('cream') || f.contains('ointment');
    if (this == sachet) return f.contains('sachet') || f.contains('powder');
    if (this == injection) return f.contains('vial') || f.contains('inject');
    return f.contains(key);
  }
}
