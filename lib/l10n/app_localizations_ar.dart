// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'منشئ شجرة العائلة';

  @override
  String get myFamilies => 'عائلاتي';

  @override
  String get newFamily => 'عائلة جديدة';

  @override
  String get familyName => 'اسم العائلة';

  @override
  String get create => 'إنشاء';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get edit => 'تعديل';

  @override
  String get rename => 'إعادة تسمية';

  @override
  String get members => 'الأعضاء';

  @override
  String get generations => 'الأجيال';

  @override
  String get tree => 'الشجرة';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get searchMembers => 'ابحث عن الأعضاء';

  @override
  String get addMember => 'إضافة عضو';

  @override
  String get editMember => 'تعديل العضو';

  @override
  String get name => 'الاسم';

  @override
  String get gender => 'الجنس';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get other => 'آخر';

  @override
  String get birthDate => 'تاريخ الميلاد';

  @override
  String get deathDate => 'تاريخ الوفاة';

  @override
  String get notes => 'ملاحظات';

  @override
  String get father => 'الأب';

  @override
  String get mother => 'الأم';

  @override
  String get spouse => 'الزوج/الزوجة';

  @override
  String get children => 'الأبناء';

  @override
  String get siblings => 'الإخوة';

  @override
  String get parents => 'الوالدان';

  @override
  String get none => 'لا شيء';

  @override
  String get notSet => 'غير محدد';

  @override
  String get clear => 'مسح';

  @override
  String get language => 'اللغة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get theme => 'المظهر';

  @override
  String get light => 'فاتح';

  @override
  String get dark => 'داكن';

  @override
  String get system => 'النظام';

  @override
  String get apiBaseUrl => 'عنوان API الأساسي';

  @override
  String get apiHint => 'اتركه فارغًا للوضع المحلي دون اتصال';

  @override
  String get offlineMode => 'الوضع المحلي دون اتصال';

  @override
  String get syncPush => 'إرسال إلى الخادم';

  @override
  String get syncPull => 'جلب من الخادم';

  @override
  String get syncSuccess => 'اكتملت المزامنة';

  @override
  String get syncFailed => 'فشلت المزامنة. تحقق من العنوان والاتصال.';

  @override
  String get exportJson => 'تصدير JSON';

  @override
  String get importJson => 'استيراد JSON';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ إلى الحافظة';

  @override
  String get pasteJsonHere => 'الصق JSON هنا';

  @override
  String get import => 'استيراد';

  @override
  String get invalidJson => 'JSON غير صالح';

  @override
  String get deleteFamilyTitle => 'حذف العائلة؟';

  @override
  String get deleteMemberTitle => 'حذف العضو؟';

  @override
  String deleteConfirm(String name) {
    return 'سيتم حذف \"$name\" نهائيًا.';
  }

  @override
  String get noFamilies => 'لا توجد عائلات بعد. أنشئ عائلتك الأولى.';

  @override
  String get noMembers => 'لا يوجد أعضاء بعد. أضف العضو الأول.';

  @override
  String get noResults => 'لا يوجد أعضاء مطابقون';

  @override
  String get demoFamily => 'العائلة التجريبية';

  @override
  String get totalMembers => 'إجمالي الأعضاء';

  @override
  String get totalGenerations => 'إجمالي الأجيال';

  @override
  String get living => 'على قيد الحياة';

  @override
  String get deceased => 'متوفى';

  @override
  String get born => 'وُلد';

  @override
  String get died => 'توفي';

  @override
  String ageYears(int age) {
    return 'العمر $age سنة';
  }

  @override
  String get unknown => 'غير معروف';

  @override
  String memberCount(int count) {
    return '$count أعضاء';
  }

  @override
  String generationCount(int count) {
    return '$count أجيال';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get details => 'التفاصيل';

  @override
  String get oldestMember => 'أكبر عضو سنًا';

  @override
  String get youngestMember => 'أصغر عضو سنًا';

  @override
  String get importSuccess => 'اكتمل الاستيراد';

  @override
  String get required => 'هذا الحقل مطلوب';

  @override
  String get apiEmail => 'بريد API (اختياري)';

  @override
  String get apiPassword => 'كلمة مرور API (اختيارية)';

  @override
  String get panZoomHint =>
      'اسحب للتحريك وقرّص للتكبير. اضغط على شخص للتفاصيل.';

  @override
  String get connectFamily => 'ربط العائلة';

  @override
  String get familyCode => 'رمز العائلة';

  @override
  String get yourFamilyCode => 'رمز عائلتك';

  @override
  String get generateCode => 'إنشاء رمز';

  @override
  String get regenerateCode => 'رمز جديد';

  @override
  String get shareCodeHint =>
      'شارك هذا الرمز مع الأقارب. يدخلونه للانضمام إلى هذه العائلة وربط ملفهم.';

  @override
  String get joinFamily => 'الانضمام إلى عائلة';

  @override
  String get enterFamilyCode => 'أدخل رمز العائلة';

  @override
  String get yourName => 'اسمك';

  @override
  String get join => 'انضم';

  @override
  String joinedFamily(String name) {
    return 'انضممت إلى $name';
  }

  @override
  String get codeNotFound =>
      'لم يتم العثور على عائلة بهذا الرمز على هذا الجهاز. تحقق من الرمز أو أعدّ الخادم في الإعدادات للانضمام عبر الإنترنت.';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get discoverable => 'قابل للاكتشاف لمطابقة الأقارب';

  @override
  String get discoverableHint =>
      'يمكن للعائلات الأخرى تلقي اقتراح عند وجود جد مشترك. يبقى الأحياء مخفيين.';

  @override
  String get hideLiving => 'إخفاء الأحياء';

  @override
  String get hideLivingHint => 'يُخفى الأعضاء الأحياء عن المطابقة والمشاهدين.';

  @override
  String get recommendations => 'أقارب محتملون';

  @override
  String get noRecommendations =>
      'لا يوجد أقارب محتملون بعد. أضف فرعًا آخر أو فعّل الاكتشاف.';

  @override
  String get commonAncestor => 'جد مشترك';

  @override
  String get possibleSamePerson => 'ربما نفس الشخص';

  @override
  String matchScore(int score) {
    return 'تطابق $score%';
  }

  @override
  String generationsUp(int count) {
    return '$count أجيال فوقك';
  }

  @override
  String get acceptLink => 'ربط الملفات';

  @override
  String get dismiss => 'تجاهل';

  @override
  String get linked => 'تم ربط الملفات';

  @override
  String get relationshipFinder => 'حاسبة القرابة';

  @override
  String get selectPerson => 'اختر شخصًا';

  @override
  String relationshipResult(String result) {
    return 'القرابة: $result';
  }

  @override
  String get relSelf => 'نفس الشخص';

  @override
  String get relSpouse => 'زوج/زوجة';

  @override
  String get relSibling => 'إخوة';

  @override
  String relAncestor(int count) {
    return 'جد ($count أجيال فوق)';
  }

  @override
  String relDescendant(int count) {
    return 'نسل ($count أجيال تحت)';
  }

  @override
  String relCousin(int degree, int removed) {
    return 'ابن عم (درجة $degree، إزالة $removed)';
  }

  @override
  String get relUnrelated => 'لا قرابة معروفة';

  @override
  String get selectFamily => 'اختر العائلة';

  @override
  String get onlineRecommendations => 'اقتراحات عبر الإنترنت';

  @override
  String get linkRequests => 'طلبات الربط';

  @override
  String get accept => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get requestSent => 'تم إرسال طلب الربط';

  @override
  String get noRequests => 'لا توجد طلبات ربط';

  @override
  String get boundProfile => 'ملفك مرتبط بهذه العائلة';

  @override
  String get gedcomHint => 'يعمل GEDCOM مع Ancestry وMyHeritage وFamilySearch.';

  @override
  String get timeline => 'الخط الزمني';

  @override
  String get insights => 'رؤى';

  @override
  String get reminders => 'تذكيرات قادمة';

  @override
  String get birthday => 'عيد ميلاد';

  @override
  String get anniversary => 'ذكرى الزواج';

  @override
  String get remembrance => 'ذكرى الوفاة';

  @override
  String daysAway(int count) {
    return 'خلال $count يوم';
  }

  @override
  String turningYears(int years) {
    return 'يبلغ $years';
  }

  @override
  String yearsSince(int years) {
    return '$years سنة';
  }

  @override
  String get places => 'الأماكن';

  @override
  String get openMap => 'افتح الخريطة';

  @override
  String get photos => 'الصور';

  @override
  String get photoUrl => 'رابط الصورة';

  @override
  String get addPhoto => 'أضف رابط صورة';

  @override
  String get lifeEvents => 'أحداث الحياة';

  @override
  String get addEvent => 'أضف حدثًا';

  @override
  String get eventTitle => 'عنوان الحدث';

  @override
  String get memories => 'ذكريات وقصص';

  @override
  String get addMemory => 'أضف ذكرى';

  @override
  String get memoryTitle => 'عنوان الذكرى';

  @override
  String get story => 'القصة';

  @override
  String get birthPlace => 'مكان الولادة';

  @override
  String get deathPlace => 'مكان الوفاة';

  @override
  String get occupation => 'المهنة';

  @override
  String get marriageDate => 'تاريخ الزواج';

  @override
  String get place => 'المكان';

  @override
  String get date => 'التاريخ';

  @override
  String get duplicates => 'تكرارات محتملة';

  @override
  String get merge => 'دمج';

  @override
  String mergeConfirm(String drop, String keep) {
    return 'دمج $drop في $keep؟ ستنتقل الصور والأحداث والروابط.';
  }

  @override
  String get noDuplicates => 'لا تكرارات. الشجرة نظيفة.';

  @override
  String get exportGedcom => 'تصدير GEDCOM';

  @override
  String get importGedcom => 'استيراد GEDCOM';

  @override
  String get pasteGedcom => 'الصق نص GEDCOM هنا';

  @override
  String get printablePoster => 'ملصق للطباعة (SVG)';

  @override
  String get printablePdf => 'PDF للطباعة (base64)';

  @override
  String get averageLifespan => 'متوسط العمر';

  @override
  String get longestLived => 'الأطول عمرًا';

  @override
  String get mostChildren => 'الأكثر أبناءً';

  @override
  String get completeness => 'اكتمال الملفات';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterLiving => 'أحياء';

  @override
  String get filterDeceased => 'متوفون';

  @override
  String get filterPhoto => 'مع صورة';

  @override
  String get filterMemories => 'مع ذكريات';

  @override
  String get filterRoots => 'الجذور';

  @override
  String get onboardingTitle => 'مرحبًا بقصة عائلتك';

  @override
  String get onboardingBody =>
      'أضف الأشخاص والصور والأماكن والذكريات. شارك رمز العائلة لينضم الأقارب البعيدون.';

  @override
  String get gotIt => 'فهمت';

  @override
  String get exploreDemo => 'استكشف العائلة التجريبية';

  @override
  String get noReminders => 'لا أعياد قريبة.';

  @override
  String get noTimeline => 'أضف تواريخ لرؤية الخط الزمني.';

  @override
  String get noPlaces => 'أضف أماكن الولادة والأحداث لتظهر هنا.';

  @override
  String bornIn(String place) {
    return 'وُلد في $place';
  }

  @override
  String memberPhoto(String name) {
    return 'صورة $name';
  }
}
