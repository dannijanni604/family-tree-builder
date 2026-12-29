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
}
