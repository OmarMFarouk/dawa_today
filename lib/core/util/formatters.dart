import 'package:easy_localization/easy_localization.dart';

String egp(num? v) {
  final value = v ?? 0;
  final s = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
  return '{} EGP'.tr(args: [s]);
}

String titleCase(String s) => s
    .trim()
    .split(RegExp(r'\s+'))
    .map(
      (w) => w.isEmpty
          ? w
          : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
    )
    .join(' ');

String timeAgo(DateTime t, [DateTime? now]) {
  final d = (now ?? DateTime.now()).difference(t);
  if (d.inMinutes < 1) return 'Just now'.tr();
  if (d.inMinutes < 60) return '{}m ago'.tr(args: ['${d.inMinutes}']);
  if (d.inHours < 24) return '{}h ago'.tr(args: ['${d.inHours}']);
  if (d.inDays < 7) return '{}d ago'.tr(args: ['${d.inDays}']);
  return '${t.year}/${t.month.toString().padLeft(2, '0')}/${t.day.toString().padLeft(2, '0')}';
}
