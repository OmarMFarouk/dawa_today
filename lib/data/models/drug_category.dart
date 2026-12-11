import '../../core/util/lang.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum DrugCategory {
  all("All Categories", "جميع الاقسام", FontAwesomeIcons.tableCells, ""),
  vitamins("Vitamins", "فيتامينات", FontAwesomeIcons.capsules, "vitamins"),
  cold("Cold & Flu", "ادوية البرد", FontAwesomeIcons.snowflake, "cold"),
  colon("Colon", "ادوية القولون", FontAwesomeIcons.bowlFood, "colon"),
  concentration(
    "Focus",
    "زيادة التركيز والانتباه",
    FontAwesomeIcons.brain,
    "concentration",
  ),
  muscle(
    "Muscle Relaxants",
    "ادوية العضلات",
    FontAwesomeIcons.dumbbell,
    "muscle",
  ),
  tonic("Men's Tonic", "مقوي للرجال", FontAwesomeIcons.personRunning, "tonic"),
  vitaminD("Vitamin D", "فيتامين D", FontAwesomeIcons.sun, "vitamind"),
  prostate("Prostate", "ادوية البروستاتا", FontAwesomeIcons.mars, "prostate"),
  gases(
    "Bloating & Gases",
    "الانتفاخ والغازات",
    FontAwesomeIcons.wind,
    "gases",
  ),
  sperm(
    "Fertility",
    "زيادة الخصوبة وتأخر الانجاب",
    FontAwesomeIcons.seedling,
    "sperm",
  ),
  acne("Acne", "حب الشباب", FontAwesomeIcons.faceMeh, "acne"),
  cough("Cough", "ادوية الكحة", FontAwesomeIcons.lungs, "cough"),
  scar("Scar Removal", "اخفاء الندبات", FontAwesomeIcons.bandage, "scar"),
  depression(
    "Antidepressants",
    "مضادات الاكتئاب",
    FontAwesomeIcons.cloudRain,
    "depression",
  ),
  iron(
    "Iron & Anemia",
    "ادوية الحديد والانيميا",
    FontAwesomeIcons.droplet,
    "iron",
  ),
  mucus("Mucolytics", "مذيبات البلغم", FontAwesomeIcons.lungs, "mucus"),
  diabetes("Diabetes", "ادوية السكر", FontAwesomeIcons.syringe, "diabetes"),
  antibiotic(
    "Antibiotics",
    "مضاد حيوي",
    FontAwesomeIcons.bacterium,
    "antibiotic",
  ),
  inflammatory(
    "Anti-inflammatory",
    "مضادات الالتهاب",
    FontAwesomeIcons.fire,
    "inflammatory",
  ),
  cholesterol(
    "Cholesterol",
    "الكوليسترول",
    FontAwesomeIcons.heartPulse,
    "cholesterol",
  ),
  ulcer("Stomach Ulcer", "قرحة المعدة", FontAwesomeIcons.tablets, "ulcer"),
  htn("Blood Pressure", "ادوية الضغط", FontAwesomeIcons.gauge, "htn"),
  allergy(
    "Antihistamines",
    "مضادات الحساسية",
    FontAwesomeIcons.shieldVirus,
    "allergy",
  ),
  psycho("Psychiatric", "امراض نفسية", FontAwesomeIcons.brain, "psycho"),
  analgesic("Analgesics", "المسكنات", FontAwesomeIcons.pills, "analgesic"),
  contraceptive(
    "Contraceptives",
    "موانع الحمل",
    FontAwesomeIcons.venus,
    "contraceptive",
  ),
  zinc("Zinc", "الزنك", FontAwesomeIcons.flask, "zinc"),
  massage(
    "Muscle Massage",
    "مساج العضلات والعظام",
    FontAwesomeIcons.handHoldingMedical,
    "massage",
  ),
  migraine(
    "Migraine",
    "الصداع النصفي",
    FontAwesomeIcons.headSideVirus,
    "migraine",
  ),
  calm("Sedatives", "مهدئات", FontAwesomeIcons.moon, "calm"),
  vitaminC("Vitamin C", "فيتامين C", FontAwesomeIcons.lemon, "vitaminc"),
  rheumatic("Rheumatism", "الروماتيزم", FontAwesomeIcons.bone, "rheumatic"),
  antifungal(
    "Antifungals",
    "مضاد فطريات",
    FontAwesomeIcons.spaghettiMonsterFlying,
    "antifungal",
  ),
  whitening(
    "Skin Whitening",
    "تفتيح البشرة",
    FontAwesomeIcons.sprayCan,
    "whitening",
  ),
  anesthesia(
    "Local Anesthesia",
    "مخدر موضعي",
    FontAwesomeIcons.syringe,
    "anethesia",
  ),
  delay("Delay", "للتأخير للرجال", FontAwesomeIcons.hourglassHalf, "delay");

  final String en;
  final String ar;
  final IconData icon;
  final String keyWord;

  const DrugCategory(this.en, this.ar, this.icon, this.keyWord);

  /// Name in the app's current language.
  String get title => isAr ? ar : en;

  static List<DrugCategory> list = values
      .where((r) => r != DrugCategory.all)
      .toList();

  static DrugCategory? fromEn(String en) {
    try {
      return values.firstWhere((c) => c.en.toLowerCase() == en.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  static DrugCategory? fromAr(String ar) {
    try {
      return values.firstWhere((c) => c.ar == ar);
    } catch (_) {
      return null;
    }
  }
}
