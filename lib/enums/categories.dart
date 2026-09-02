import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum DrugCategoryEnum {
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
  acne(
    "Acne",
    "حب الشباب",
    FontAwesomeIcons.faceSmileWink, // closest free FA
    "acne",
  ),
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
    FontAwesomeIcons
        .shieldVirus, // FA Pro — fallback: FontAwesomeIcons.shieldVirus
    "allergy",
  ),
  psycho(
    "Psychiatric",
    "امراض نفسية",
    FontAwesomeIcons.brain, // FA Pro — fallback: FontAwesomeIcons.brain
    "psycho",
  ),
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
    FontAwesomeIcons.headSideCough, // closest free FA
    "migraine",
  ),
  calm("Sedatives", "مهدئات", FontAwesomeIcons.moon, "calm"),
  vitaminC("Vitamin C", "فيتامين C", FontAwesomeIcons.lemon, "vitaminc"),
  rheumatic(
    "Rheumatism",
    "الروماتيزم",
    FontAwesomeIcons.bone, // FA Pro — fallback: FontAwesomeIcons.bone
    "rheumatic",
  ),
  antifungal(
    "Antifungals",
    "مضاد فطريات",
    FontAwesomeIcons
        .spaghettiMonsterFlying, // fallback: FontAwesomeIcons.bacterium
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

  String get imageUrl =>
      keyWord.isEmpty ? "" : "https://dwaprices.com/img/$keyWord.png";

  const DrugCategoryEnum(this.en, this.ar, this.icon, this.keyWord);

  static List<DrugCategoryEnum> list = values
      .where((r) => r != DrugCategoryEnum.all)
      .toList();

  static DrugCategoryEnum? fromEn(String en) {
    try {
      return values.firstWhere((c) => c.en.toLowerCase() == en.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  static DrugCategoryEnum? fromAr(String ar) {
    try {
      return values.firstWhere((c) => c.ar == ar);
    } catch (_) {
      return null;
    }
  }
}
