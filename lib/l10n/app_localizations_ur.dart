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
  String get myFamilies => 'میرا خاندان';

  @override
  String get newFamily => 'میرا خاندان بنائیں';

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
  String get noFamilies =>
      'ابھی آپ کا کوئی خاندان نہیں۔ اپنا ایک خاندان بنائیں یا فیملی کوڈ سے شامل ہوں۔';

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
      'ابھی کوئی ممکنہ رشتہ دار نہیں ملا۔ مزید بزرگ شامل کریں یا ظاہر کرنا آن کریں۔';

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

  @override
  String get timeline => 'ٹائم لائن';

  @override
  String get insights => 'بصیرت';

  @override
  String get reminders => 'آنے والی یاد دہانیاں';

  @override
  String get birthday => 'سالگرہ';

  @override
  String get anniversary => 'شادی کی سالگرہ';

  @override
  String get remembrance => 'یاد کا دن';

  @override
  String daysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن میں',
      one: '1 دن میں',
    );
    return '$_temp0';
  }

  @override
  String turningYears(int years) {
    return '$years سال کے ہو رہے ہیں';
  }

  @override
  String yearsSince(int years) {
    return '$years سال';
  }

  @override
  String get places => 'مقامات';

  @override
  String get openMap => 'نقشہ کھولیں';

  @override
  String get photos => 'تصاویر';

  @override
  String get photoUrl => 'تصویر کا لنک';

  @override
  String get addPhoto => 'تصویر کا لنک شامل کریں';

  @override
  String get lifeEvents => 'زندگی کے واقعات';

  @override
  String get addEvent => 'واقعہ شامل کریں';

  @override
  String get eventTitle => 'واقعے کا عنوان';

  @override
  String get memories => 'یادیں اور کہانیاں';

  @override
  String get addMemory => 'یاد شامل کریں';

  @override
  String get memoryTitle => 'یاد کا عنوان';

  @override
  String get story => 'کہانی';

  @override
  String get birthPlace => 'جائے پیدائش';

  @override
  String get deathPlace => 'جائے وفات';

  @override
  String get occupation => 'پیشہ';

  @override
  String get marriageDate => 'شادی کی تاریخ';

  @override
  String get place => 'مقام';

  @override
  String get date => 'تاریخ';

  @override
  String get duplicates => 'ممکنہ نقل';

  @override
  String get merge => 'ضم کریں';

  @override
  String mergeConfirm(String drop, String keep) {
    return '$drop کو $keep میں ضم کریں؟ تصاویر، واقعات اور رشتے منتقل ہو جائیں گے۔';
  }

  @override
  String get noDuplicates => 'کوئی نقل نہیں ملی۔ درخت صاف ہے۔';

  @override
  String get exportGedcom => 'GEDCOM برآمد کریں';

  @override
  String get importGedcom => 'GEDCOM درآمد کریں';

  @override
  String get pasteGedcom => 'GEDCOM متن یہاں لگائیں';

  @override
  String get printablePoster => 'چھپنے والا پوسٹر (SVG)';

  @override
  String get printablePdf => 'چھپنے والی PDF (base64)';

  @override
  String get averageLifespan => 'اوسط عمر';

  @override
  String get longestLived => 'سب سے لمبی عمر';

  @override
  String get mostChildren => 'سب سے زیادہ بچے';

  @override
  String get completeness => 'پروفائل مکمل';

  @override
  String get filterAll => 'تمام';

  @override
  String get filterLiving => 'زندہ';

  @override
  String get filterDeceased => 'وفات یافتہ';

  @override
  String get filterPhoto => 'تصویر کے ساتھ';

  @override
  String get filterMemories => 'یادوں کے ساتھ';

  @override
  String get filterRoots => 'جڑیں';

  @override
  String get onboardingTitle => 'اپنی خاندانی کہانی میں خوش آمدید';

  @override
  String get onboardingBody =>
      'ایک شخص کا ایک ہی خاندان ہوتا ہے۔ لوگ، تصاویر، مقامات اور یادیں شامل کریں — پردادا اور پردادی سمیت۔ فیملی کوڈ شیئر کریں تاکہ دور کے رشتے دار شامل ہو کر اپنا پروفائل جوڑ سکیں۔';

  @override
  String get gotIt => 'سمجھ گیا';

  @override
  String get exploreDemo => 'ڈیمو خاندان دیکھیں';

  @override
  String get noReminders => 'جلد کوئی سالگرہ نہیں آ رہی۔';

  @override
  String get noTimeline => 'ٹائم لائن کے لیے تاریخیں شامل کریں۔';

  @override
  String get noPlaces => 'مقامات یہاں دیکھنے کے لیے جائے پیدائش شامل کریں۔';

  @override
  String bornIn(String place) {
    return '$place میں پیدا ہوئے';
  }

  @override
  String memberPhoto(String name) {
    return '$name کی تصویر';
  }

  @override
  String get oneFamilyTitle => 'ایک شخص، ایک خاندان';

  @override
  String get oneFamilyBody =>
      'آپ پہلے ہی اس خاندان کا حصہ ہیں، اس لیے دوسرا خاندان نہیں بنا سکتے اور نہ شامل ہو سکتے ہیں۔ اسی میں مزید لوگ شامل کریں — والدین، دادا دادی، پردادا پردادی اور ان سے اوپر کی ہر نسل۔';

  @override
  String get leaveFamily => 'خاندان چھوڑیں';

  @override
  String get leaveFamilyTitle => 'یہ خاندان چھوڑیں؟';

  @override
  String leaveFamilyBody(String name) {
    return 'آپ کا پروفائل \"$name\" سے الگ ہو جائے گا اور یہ آلہ اسے مزید نہیں دکھائے گا۔ اس کے بعد ہی آپ دوسرا خاندان بنا یا شامل ہو سکتے ہیں۔';
  }

  @override
  String get leave => 'چھوڑیں';

  @override
  String get alreadyOneFamily =>
      'آپ پہلے ہی ایک خاندان کا حصہ ہیں۔ دوسرا خاندان بنانے یا شامل ہونے کے لیے پہلے اسے چھوڑیں۔';

  @override
  String get joinOnlyNoFamily =>
      'کوڈ سے شامل ہونا صرف اس کے لیے ہے جو ابھی کسی خاندان کا حصہ نہ ہو۔';

  @override
  String get thisIsMe => 'یہ میں ہوں';

  @override
  String get unbindProfile => 'میرا پروفائل الگ کریں';

  @override
  String get myProfile => 'میرا پروفائل';

  @override
  String get addFather => 'والد شامل کریں';

  @override
  String get addMother => 'والدہ شامل کریں';

  @override
  String addFatherOf(String name) {
    return '$name کے والد شامل کریں';
  }

  @override
  String addMotherOf(String name) {
    return '$name کی والدہ شامل کریں';
  }

  @override
  String profileBoundTo(String name) {
    return 'آپ کا پروفائل: $name';
  }

  @override
  String get importIntoMyFamily =>
      'درآمد شدہ لوگ آپ کے ایک خاندان میں شامل ہوتے ہیں۔';

  @override
  String get uploadPhoto => 'پروفائل تصویر اپ لوڈ کریں';

  @override
  String get changePhoto => 'تصویر بدلیں';

  @override
  String get removePhoto => 'تصویر ہٹائیں';

  @override
  String get takePhoto => 'تصویر لیں';

  @override
  String get chooseFromGallery => 'گیلری سے منتخب کریں';

  @override
  String get usePhotoUrl => 'تصویر کا لنک استعمال کریں';

  @override
  String get cropPhoto => 'تصویر کاٹیں';

  @override
  String get usePhoto => 'تصویر استعمال کریں';

  @override
  String get dragToPosition =>
      'جگہ بدلنے کے لیے کھینچیں، زوم کے لیے سلائیڈر استعمال کریں';

  @override
  String get profilePhoto => 'پروفائل تصویر';

  @override
  String get photoUploadFailed =>
      'تصویر اپ لوڈ نہ ہو سکی۔ یہ اسی آلے پر محفوظ ہو گئی ہے۔';

  @override
  String get parentsChildren => 'والدین سے بچے';

  @override
  String get spouseLink => 'شریک حیات کا تعلق';

  @override
  String generationLabel(int number) {
    return 'نسل $number';
  }

  @override
  String get dashboard => 'ڈیش بورڈ';

  @override
  String get familyMap => 'خاندانی نقشہ';

  @override
  String get whereRelativesLive => 'رشتہ دار کہاں رہتے ہیں';

  @override
  String get livingCity => 'رہائشی شہر';

  @override
  String get livingCountry => 'رہائشی ملک';

  @override
  String get showOnMap => 'خاندانی نقشے پر دکھائیں';

  @override
  String get showOnMapHint =>
      'صرف شہر، درست پتہ کبھی نہیں۔ جب تک آپ آن نہ کریں، بند رہے گا۔';

  @override
  String get mapPrivacyNote =>
      'پن شہر کے مرکز پر ہے۔ درست گھر کبھی محفوظ یا ظاہر نہیں ہوتا۔';

  @override
  String get noMapLocations =>
      'ابھی نقشے پر کوئی رشتہ دار نہیں۔ رہائشی شہر لکھیں اور ”خاندانی نقشے پر دکھائیں“ آن کریں۔';

  @override
  String get quickActions => 'فوری اعمال';

  @override
  String get recentMembers => 'خاندان کے افراد';

  @override
  String get viewMap => 'نقشہ دیکھیں';

  @override
  String citiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شہر',
      one: '1 شہر',
    );
    return '$_temp0';
  }

  @override
  String countriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ممالک',
      one: '1 ملک',
    );
    return '$_temp0';
  }

  @override
  String relativesHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رشتہ دار',
      one: '1 رشتہ دار',
    );
    return '$_temp0';
  }

  @override
  String hiddenFromMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زندہ رشتہ دار ظاہر نہیں (پرائیویسی یا شہر نہیں)',
      one: '1 زندہ رشتہ دار ظاہر نہیں (پرائیویسی یا شہر نہیں)',
    );
    return '$_temp0';
  }

  @override
  String get profileCompleteness => 'پروفائل کی تکمیل';

  @override
  String livingIn(String place) {
    return '$place میں رہائش';
  }

  @override
  String get openTree => 'شجرہ کھولیں';

  @override
  String get noRemindersSoon =>
      'اگلے 60 دن میں کوئی سالگرہ یا شادی کی سالگرہ نہیں۔';

  @override
  String get today => 'آج';

  @override
  String get photoAlbums => 'تصویری البمز';

  @override
  String get albumsSubtitle =>
      'ایک رشتہ دار اپ لوڈ کرے، سب دیکھ اور ڈاؤن لوڈ کر سکتے ہیں';

  @override
  String get newAlbum => 'نیا البم';

  @override
  String get albumTitle => 'البم کا عنوان';

  @override
  String get albumDescription => 'تفصیل (اختیاری)';

  @override
  String get noAlbumsYet => 'ابھی کوئی البم نہیں۔ پہلا خاندانی البم بنائیں۔';

  @override
  String photosCount(int count) {
    return '$count تصاویر';
  }

  @override
  String get addPhotos => 'تصاویر شامل کریں';

  @override
  String get uploadPhotos => 'تصاویر اپ لوڈ کریں';

  @override
  String get captionOptional => 'کیپشن (اختیاری)';

  @override
  String get downloadPhoto => 'ڈاؤن لوڈ';

  @override
  String get deletePhoto => 'تصویر حذف کریں';

  @override
  String get deleteAlbum => 'البم حذف کریں';

  @override
  String get editAlbum => 'البم میں تبدیلی';

  @override
  String get albumVisibility => 'یہ البم کون دیکھ سکتا ہے';

  @override
  String get visibilityFamily => 'پورا خاندان';

  @override
  String get visibilityEditors => 'صرف ایڈیٹرز';

  @override
  String uploadedBy(String name) {
    return '$name نے اپ لوڈ کی';
  }

  @override
  String get photoSaved => 'تصویر محفوظ/شیئر کرنے کے لیے تیار ہے';

  @override
  String get notifications => 'اطلاعات';

  @override
  String get noNotifications => 'ابھی کوئی اطلاع نہیں';

  @override
  String get markAllRead => 'سب پڑھی ہوئی نشان زد کریں';

  @override
  String birthdayIn(int days) {
    return 'سالگرہ $days دن میں';
  }

  @override
  String get birthdayToday => 'آج سالگرہ ہے';

  @override
  String anniversaryIn(int days) {
    return 'شادی کی سالگرہ $days دن میں';
  }

  @override
  String get anniversaryToday => 'آج شادی کی سالگرہ ہے';

  @override
  String remembranceIn(int days) {
    return 'برسی $days دن میں';
  }

  @override
  String get remembranceToday => 'آج برسی ہے';

  @override
  String yearsTogether(int years) {
    return 'ساتھ $years سال';
  }

  @override
  String newMemberJoined(String name) {
    return '$name خاندان میں شامل ہوئے';
  }

  @override
  String linkRequestReceived(String name) {
    return '$name کی طرف سے رشتہ لنک کی درخواست';
  }

  @override
  String albumPhotoAdded(String album) {
    return '$album میں نئی تصویر';
  }

  @override
  String get notificationSettings => 'اطلاعات کی ترتیبات';

  @override
  String get notifyBirthdays => 'سالگرہ یاد دہانی';

  @override
  String get notifyAnniversaries => 'شادی کی سالگرہ یاد دہانی';

  @override
  String get notifyRemembrances => 'برسی یاد دہانی';

  @override
  String get notifyFamilyActivity => 'خاندانی سرگرمی';

  @override
  String remindDaysBefore(int days) {
    return '$days دن پہلے یاد دلائیں';
  }

  @override
  String get syncStatus => 'ہم آہنگی';

  @override
  String get syncLocalOnly => 'اس ڈیوائس پر محفوظ ہے';

  @override
  String syncPending(int count) {
    return '$count تبدیلیاں ہم آہنگی کی منتظر ہیں';
  }

  @override
  String get syncSyncing => 'ہم آہنگ ہو رہا ہے…';

  @override
  String get syncSynced => 'تمام تبدیلیاں ہم آہنگ ہیں';

  @override
  String get syncError => 'ہم آہنگی ناکام — دوبارہ کوشش ہوگی';

  @override
  String get syncNow => 'ابھی ہم آہنگ کریں';

  @override
  String lastSynced(String time) {
    return 'آخری ہم آہنگی $time';
  }

  @override
  String get offlineSaved => 'آف لائن محفوظ، آن لائن ہونے پر ہم آہنگ ہوگا';

  @override
  String conflictsResolved(int count) {
    return '$count اختلاف حل ہوئے (نئی تبدیلی رکھی گئی)';
  }

  @override
  String get familyEvents => 'خاندانی تقریبات';

  @override
  String get eventsSubtitle =>
      'تقریب بنائیں اور سب کی تصاویر اور ویڈیوز اس کے اپنے البم میں جمع کریں۔';

  @override
  String get createEvent => 'تقریب بنائیں';

  @override
  String get editFamilyEvent => 'تقریب میں ترمیم';

  @override
  String get deleteFamilyEvent => 'تقریب حذف کریں';

  @override
  String get eventType => 'تقریب کی قسم';

  @override
  String get eventDate => 'تاریخ اور وقت';

  @override
  String get eventPlace => 'جگہ';

  @override
  String get eventDescription => 'تفصیل';

  @override
  String get eventHost => 'میزبان';

  @override
  String get inviteWholeFamily => 'پورے خاندان کو دعوت دیں';

  @override
  String get invitedMembers => 'مدعو ارکان';

  @override
  String get rsvp => 'جواب دیں';

  @override
  String get going => 'آ رہا ہوں';

  @override
  String get maybeGoing => 'شاید';

  @override
  String get cantGo => 'نہیں آ سکتا';

  @override
  String get noEventsYet => 'ابھی کوئی تقریب نہیں۔ پہلی خاندانی تقریب بنائیں۔';

  @override
  String get upcomingEvents => 'آنے والی';

  @override
  String get pastEvents => 'گزشتہ تقریبات';

  @override
  String get calendarView => 'کیلنڈر';

  @override
  String get listView => 'فہرست';

  @override
  String get eventAlbum => 'تقریب البم';

  @override
  String get addMedia => 'میڈیا شامل کریں';

  @override
  String get uploadMedia => 'تصاویر اور ویڈیوز اپ لوڈ کریں';

  @override
  String mediaCount(int count) {
    return '$count تصاویر اور ویڈیوز';
  }

  @override
  String get downloadMedia => 'ڈاؤن لوڈ';

  @override
  String get deleteMedia => 'میڈیا حذف کریں';

  @override
  String get wedding => 'شادی';

  @override
  String get birthdayParty => 'سالگرہ';

  @override
  String get gathering => 'اجتماع';

  @override
  String get reunion => 'خاندانی ملاقات';

  @override
  String get religiousEvent => 'مذہبی';

  @override
  String get otherEvent => 'دیگر';

  @override
  String guestsGoing(int count) {
    return '$count آ رہے ہیں';
  }

  @override
  String eventReminder(String event) {
    return '$event آنے والی ہے';
  }

  @override
  String eventCreatedNote(String event) {
    return 'نئی خاندانی تقریب: $event';
  }

  @override
  String eventMediaAdded(String event) {
    return '$event میں نئی تصاویر/ویڈیوز';
  }

  @override
  String get notifyEvents => 'تقریب یاد دہانیاں';

  @override
  String get watchVideo => 'ویڈیو دیکھیں';

  @override
  String get noMediaYet => 'ابھی کوئی تصویر یا ویڈیو نہیں۔ پہلی شامل کریں۔';
}
