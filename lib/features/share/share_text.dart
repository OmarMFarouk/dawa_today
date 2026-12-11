import 'package:easy_localization/easy_localization.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';

String get _credit => 'Dawa Today · Powered by barmajha.com'.tr();

String productShareText(Product p) {
  final b = StringBuffer(p.displayName);
  if (p.arabicName != null) b.write('\n${p.arabicName}');
  b.write('\n${'Price: {}'.tr(args: [egp(p.price)])}');
  if (p.hasPriceChange) b.write(' ${'(was {})'.tr(args: [egp(p.oldPrice)])}');
  if (p.company?.isNotEmpty == true)
    b.write('\n${'Company: {}'.tr(args: [p.company!])}');
  if (p.form?.isNotEmpty == true)
    b.write('\n${'Form: {}'.tr(args: [p.form!])}');
  if (p.activeText.isNotEmpty)
    b.write('\n${'Active: {}'.tr(args: [p.activeText])}');
  if (p.shortage) b.write('\n${'Currently in shortage'.tr()}');
  if (p.code?.isNotEmpty == true)
    b.write('\n${'Barcode: {}'.tr(args: [p.code!])}');
  b.write('\n\n$_credit');
  return b.toString();
}

String listShareText(String title, List<Product> items) {
  final total = items.fold<double>(0, (s, p) => s + p.price);
  final b = StringBuffer('$title (${items.length})\n');
  for (final p in items) {
    b.write('• ${p.displayName} — ${egp(p.price)}\n');
  }
  b.write('\n${'Total: {}'.tr(args: [egp(total)])}\n\n$_credit');
  return b.toString();
}
