// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'خاندانی شجرہ ساز';

  @override
  String get myFamilies => 'میرے خاندان';

  @override
  String get newFamily => 'نیا خاندان';

  @override
  String get familyName => 'خاندان کا نام';

  @override
  String get create => 'بنائیں';

  @override
  String get cancel => 'منسوخ کریں';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get delete => 'حذف کریں';

  @override
  String get edit => 'ترمیم کریں';

  @override
  String get rename => 'نام بدلیں';

  @override
  String get members => 'افراد';

  @override
  String get generations => 'نسلیں';

  @override
  String get tree => 'شجرہ';

  @override
  String get statistics => 'اعداد و شمار';

  @override
  String get searchMembers => 'افراد تلاش کریں';

  @override
  String get addMember => 'فرد شامل کریں';

  @override
  String get editMember => 'فرد میں ترمیم';

  @override
  String get name => 'نام';

  @override
  String get gender => 'جنس';

  @override
  String get male => 'مرد';

  @override
  String get female => 'عورت';

  @override
  String get other => 'دیگر';

  @override
  String get birthDate => 'تاریخ پیدائش';

  @override
  String get deathDate => 'تاریخ وفات';

  @override
  String get notes => 'نوٹس';

  @override
  String get father => 'والد';

  @override
  String get mother => 'والدہ';

  @override
  String get spouse => 'شریک حیات';

  @override
  String get children => 'بچے';

  @override
  String get siblings => 'بہن بھائی';

  @override
  String get parents => 'والدین';

  @override
  String get none => 'کوئی نہیں';

  @override
  String get notSet => 'مقرر نہیں';

  @override
  String get clear => 'صاف کریں';

  @override
  String get language => 'زبان';

  @override
  String get settings => 'ترتیبات';

  @override
  String get theme => 'تھیم';

  @override
  String get light => 'روشن';

  @override
  String get dark => 'تاریک';

  @override
  String get system => 'سسٹم';

  @override
  String get apiBaseUrl => 'API بنیادی URL';

  @override
  String get apiHint => 'آف لائن مقامی موڈ کے لیے خالی چھوڑیں';

  @override
  String get offlineMode => 'آف لائن مقامی موڈ';

  @override
  String get syncPush => 'سرور پر بھیجیں';

  @override
  String get syncPull => 'سرور سے لیں';

  @override
  String get syncSuccess => 'ہم آہنگی مکمل ہو گئی';

  @override
  String get syncFailed => 'ہم آہنگی ناکام۔ URL اور کنکشن چیک کریں۔';

  @override
  String get exportJson => 'JSON برآمد کریں';

  @override
  String get importJson => 'JSON درآمد کریں';

  @override
  String get copy => 'کاپی کریں';

  @override
  String get copied => 'کلپ بورڈ پر کاپی ہو گیا';

  @override
  String get pasteJsonHere => 'یہاں JSON چسپاں کریں';

  @override
  String get import => 'درآمد کریں';

  @override
  String get invalidJson => 'غلط JSON';

  @override
  String get deleteFamilyTitle => 'خاندان حذف کریں؟';

  @override
  String get deleteMemberTitle => 'فرد حذف کریں؟';

  @override
  String deleteConfirm(String name) {
    return '\"$name\" مستقل طور پر حذف ہو جائے گا۔';
  }

  @override
  String get noFamilies => 'ابھی کوئی خاندان نہیں۔ اپنا پہلا خاندان بنائیں۔';

  @override
  String get noMembers => 'ابھی کوئی فرد نہیں۔ پہلا فرد شامل کریں۔';

  @override
  String get noResults => 'کوئی مماثل فرد نہیں';

  @override
  String get demoFamily => 'نمونہ خاندان';

  @override
  String get totalMembers => 'کل افراد';

  @override
  String get totalGenerations => 'کل نسلیں';

  @override
  String get living => 'زندہ';

  @override
  String get deceased => 'وفات یافتہ';

  @override
  String get born => 'پیدائش';

  @override
  String get died => 'وفات';

  @override
  String ageYears(int age) {
    return '$age سال عمر';
  }

  @override
  String get unknown => 'نامعلوم';

  @override
  String memberCount(int count) {
    return '$count افراد';
  }

  @override
  String generationCount(int count) {
    return '$count نسلیں';
  }

  @override
  String get close => 'بند کریں';

  @override
  String get details => 'تفصیلات';

  @override
  String get oldestMember => 'سب سے بزرگ فرد';

  @override
  String get youngestMember => 'سب سے کم عمر فرد';

  @override
  String get importSuccess => 'درآمد مکمل ہو گئی';

  @override
  String get required => 'یہ خانہ ضروری ہے';

  @override
  String get apiEmail => 'API ای میل (اختیاری)';

  @override
  String get apiPassword => 'API پاس ورڈ (اختیاری)';

  @override
  String get panZoomHint =>
      'حرکت کے لیے گھسیٹیں، زوم کے لیے چٹکی بھریں۔ تفصیل کے لیے فرد پر ٹیپ کریں۔';

  @override
  String get connectFamily => 'خاندان جوڑیں';

  @override
  String get familyCode => 'خاندانی کوڈ';

  @override
  String get yourFamilyCode => 'آپ کا خاندانی کوڈ';

  @override
  String get generateCode => 'کوڈ بنائیں';

  @override
  String get regenerateCode => 'نیا کوڈ';

  @override
  String get shareCodeHint =>
      'یہ کوڈ رشتہ داروں کو دیں۔ وہ یہ کوڈ ڈال کر اس خاندان میں شامل ہو کر اپنی پروفائل جوڑ سکتے ہیں۔';

  @override
  String get joinFamily => 'خاندان میں شامل ہوں';

  @override
  String get enterFamilyCode => 'خاندانی کوڈ لکھیں';

  @override
  String get yourName => 'آپ کا نام';

  @override
  String get join => 'شامل ہوں';

  @override
  String joinedFamily(String name) {
    return '$name میں شامل ہو گئے';
  }

  @override
  String get codeNotFound =>
      'اس کوڈ کا خاندان اس ڈیوائس پر نہیں ملا۔ کوڈ چیک کریں، یا آن لائن شامل ہونے کے لیے سیٹنگز میں سرور لگائیں۔';

  @override
  String get privacy => 'پرائیویسی';

  @override
  String get discoverable => 'رشتہ دار تلاش کے لیے ظاہر کریں';

  @override
  String get discoverableHint =>
      'مشترکہ بزرگ ہونے پر دوسرے خاندانوں کو تجویز مل سکتی ہے۔ زندہ افراد چھپے رہیں گے۔';

  @override
  String get hideLiving => 'زندہ افراد چھپائیں';

  @override
  String get hideLivingHint =>
      'زندہ ارکان تلاش اور دیکھنے والوں سے چھپے رہیں گے۔';

  @override
  String get recommendations => 'ممکنہ رشتہ دار';

  @override
  String get noRecommendations =>
      'ابھی کوئی ممکنہ رشتہ دار نہیں ملا۔ خاندان کی دوسری شاخ شامل کریں یا ظاہر کرنا آن کریں۔';

  @override
  String get commonAncestor => 'مشترکہ بزرگ';

  @override
  String get possibleSamePerson => 'ممکنہ ایک ہی شخص';

  @override
  String matchScore(int score) {
    return '$score% مماثلت';
  }

  @override
  String generationsUp(int count) {
    return 'آپ سے $count نسلیں اوپر';
  }

  @override
  String get acceptLink => 'پروفائل جوڑیں';

  @override
  String get dismiss => 'چھوڑیں';

  @override
  String get linked => 'پروفائل جڑ گئیں';

  @override
  String get relationshipFinder => 'رشتہ معلوم کریں';

  @override
  String get selectPerson => 'شخص منتخب کریں';

  @override
  String relationshipResult(String result) {
    return 'رشتہ: $result';
  }

  @override
  String get relSelf => 'ایک ہی شخص';

  @override
  String get relSpouse => 'شریک حیات';

  @override
  String get relSibling => 'بہن بھائی';

  @override
  String relAncestor(int count) {
    return 'بزرگ ($count نسلیں اوپر)';
  }

  @override
  String relDescendant(int count) {
    return 'اولاد ($count نسلیں نیچے)';
  }

  @override
  String relCousin(int degree, int removed) {
    return 'کزن (درجہ $degree، فرق $removed)';
  }

  @override
  String get relUnrelated => 'کوئی معلوم رشتہ نہیں';

  @override
  String get selectFamily => 'خاندان منتخب کریں';

  @override
  String get onlineRecommendations => 'آن لائن تجاویز';

  @override
  String get linkRequests => 'جوڑنے کی درخواستیں';

  @override
  String get accept => 'قبول کریں';

  @override
  String get reject => 'مسترد کریں';

  @override
  String get requestSent => 'درخواست بھیج دی گئی';

  @override
  String get noRequests => 'کوئی درخواست نہیں';

  @override
  String get boundProfile => 'آپ کی پروفائل اس خاندان سے جڑی ہے';

  @override
  String get gedcomHint =>
      'GEDCOM Ancestry، MyHeritage اور FamilySearch کے ساتھ چلتا ہے۔';
}
