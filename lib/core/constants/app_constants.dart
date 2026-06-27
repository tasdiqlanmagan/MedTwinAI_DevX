// Loyiha DevX jamoasi tomonidan tuzildi!!!
class AppConstants {
  AppConstants._();

  static const String appName = 'MedTwin AI';
  static const String appVersion = '1.0.0';

  // Safety disclaimers (Uzbek)
  static const String mainDisclaimer =
      'MedTwin AI tashxis qo\'ymaydi. Yakuniy tashxis va davolash qarorini faqat shifokor qabul qiladi.';

  static const String chatDisclaimer =
      'Men tashxis qo\'ymayman. Siz yozgan belgilarni tartiblashga yordam beraman.';

  static const String redRiskDisclaimer =
      'Bu belgilar shoshilinch tibbiy baholashni talab qilishi mumkin. Iltimos, kechiktirmasdan tibbiy yordamga murojaat qiling.';

  static const String doctorChatDisclaimer =
      'Bu umumiy maslahat, yakuniy qaror shifokor ko\'rigidan keyin beriladi.';

  static const String welcomeSubtitle =
      'AI yordamchi bemorni shifokorga tayyorlaydi, xavf belgilarini tartiblaydi va mos mutaxassisga yo\'naltiradi.';

  // SharedPreferences keys
  static const String keyPatientProfile = 'patient_profile';
  static const String keyHistoryList = 'history_list';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyPatientId = 'patient_id';
  static const String keyLatestAnalysis = 'latest_analysis';
  static const String keyDoctorVisits = 'doctor_visits';

  // Risk levels text
  static const String riskGreenLabel = 'Kuzatuv yetarli';
  static const String riskYellowLabel = 'Shifokor ko\'rigi tavsiya qilinadi';
  static const String riskRedLabel =
      'Kechiktirmasdan tibbiy yordamga murojaat qiling';

  // AI response templates
  static const String aiGreeting =
      'Salom! Men MedTwin AI yordamchisiman. Siz yozgan belgilarni tartiblab, '
      'mos mutaxassisni topishga yordam beraman.\n\n'
      'Iltimos, o\'zingizni qanday his qilayotganingizni yozing.';

  static const String aiAnalysisPrefix =
      'Men tashxis qo\'ymayman, lekin siz yozgan belgilarni tartiblab beraman.\n\n';

  static const String aiDoctorAutoReply =
      'Assalomu alaykum. Ma\'lumotlaringizni ko\'rdim. Iltimos, oxirgi qon bosimi / '
      'glyukoza / analiz natijalarini yuboring. Yakuniy xulosa uchun qabulga kelishingiz '
      'tavsiya qilinadi.\n\n'
      '⚠️ Bu umumiy maslahat, yakuniy qaror shifokor ko\'rigidan keyin beriladi.';

  // Bottom nav labels
  static const String navChat = 'Chat';
  static const String navRisk = 'Xavf';
  static const String navSpecialists = 'Shifokorlar';
  static const String navHistory = 'Tarix';
  static const String navProfile = 'Profil';

  // Genders
  static const List<String> genders = ['Erkak', 'Ayol', 'Boshqa'];

  // Uzbek regions
  static const List<String> regions = [
    'Toshkent shahri',
    'Toshkent viloyati',
    'Samarqand viloyati',
    'Buxoro viloyati',
    'Namangan viloyati',
    'Andijon viloyati',
    'Farg\'ona viloyati',
    'Xorazm viloyati',
    'Qashqadaryo viloyati',
    'Surxondaryo viloyati',
    'Sirdaryo viloyati',
    'Jizzax viloyati',
    'Navoiy viloyati',
    'Qoraqalpog\'iston Respublikasi',
  ];
}
