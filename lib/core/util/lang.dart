import 'package:easy_localization/easy_localization.dart';

/// True when the app is currently showing Arabic. Works without a context;
/// the `lang` entry in each translation file holds the language code.
bool get isAr => 'lang'.tr() == 'ar';

/// "3 drugs" with the right Arabic plural form (1, 2, 3-10, 11+).
String drugCount(int n) {
  if (!isAr) return n == 1 ? '1 drug' : '$n drugs';
  if (n == 1) return 'دواء واحد';
  if (n == 2) return 'دواءان';
  return n <= 10 ? '$n أدوية' : '$n دواءً';
}

/// "3 results" with the right Arabic plural form.
String resultCount(int n) {
  if (!isAr) return n == 1 ? '1 result' : '$n results';
  if (n == 1) return 'نتيجة واحدة';
  if (n == 2) return 'نتيجتان';
  return n <= 10 ? '$n نتائج' : '$n نتيجة';
}
