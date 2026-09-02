enum DrugFormsEnum {
  all("All", "جميع الانواع"),
  tablet("tablet 💊", "💊 قرص"),
  capsule("capsule 💊", "💊 كبسولة"),
  vial("vial 💉", "💉 أمبول"),
  syrup("syrup 🍯", "🍯 شراب"),
  ointment("ointment 🧴", "🧴 مرهم"),
  cream("cream 🧴", "🧴 كريم"),
  suppository("suppository 💊", "💊 لبوس"),
  spray("spray 🌫️", "🌫️ بخاخ"),
  inhaler("inhaler 🌬️", "🌬️ بخاخ استنشاق"),
  solution("solution", "💧 محلول"),
  gel("gel", "🧴 جل"),
  eyeDrops("eye_drops 👁️", "👁️ نقط"),
  sachet("sachet 📦", "📦 كيس"),
  suspension("suspension 🧃", "🧃 معلق"),
  piece("piece 🧩", "🧩 قطعة"),
  powder("powder 🧂", "🧂 مسحوق"),
  drops("drops 💧", "💧 نقط"),
  lotion("lotion 🧴", "🧴 غسول"),
  patch("patch 🩹", "🩹 لصقة"),
  injection("injection 💉", "💉 حقنة"),
  granules("granules 🌾", "🌾 حبيبات"),
  other("other ✍", "✍ اخرى");

  final String en;
  final String ar;
  static String getAr(String form) {
    try {
      return DrugFormsEnum.values
          .firstWhere((f) => f.en.toLowerCase().contains(form.toLowerCase()))
          .ar;
    } catch (_) {
      return form;
    }
  }

  static String getEn(String form) {
    try {
      return DrugFormsEnum.values
          .firstWhere((f) => f.en.toLowerCase().contains(form.toLowerCase()))
          .en;
    } catch (_) {
      return form;
    }
  }

  const DrugFormsEnum(this.en, this.ar);
}
