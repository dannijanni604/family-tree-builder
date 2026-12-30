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
  String get myFamilies => 'عائلتي';

  @override
  String get newFamily => 'إنشاء عائلتي';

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
  String get noFamilies =>
      'ليس لديك عائلة بعد. أنشئ عائلتك الواحدة أو انضم برمز العائلة.';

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
      'لا يوجد أقارب محتملون بعد. أضف المزيد من الأجداد أو فعّل الاكتشاف.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return 'خلال $_temp0';
  }

  @override
  String turningYears(int years) {
    return 'يبلغ $years عامًا';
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
      'لكل شخص عائلة واحدة. أضف الأشخاص والصور والأماكن والذكريات — بما في ذلك جد جدك وجدة جدتك. شارك رمز العائلة لينضم الأقارب البعيدون ويربطوا ملفهم.';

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

  @override
  String get oneFamilyTitle => 'شخص واحد، عائلة واحدة';

  @override
  String get oneFamilyBody =>
      'أنت تنتمي بالفعل إلى هذه العائلة، فلا يمكنك إنشاء عائلة أخرى أو الانضمام إليها. أضف المزيد من الأشخاص هنا بدلاً من ذلك — الوالدين والأجداد وجد الجد وجدة الجدة وكل جيل فوقهم.';

  @override
  String get leaveFamily => 'مغادرة العائلة';

  @override
  String get leaveFamilyTitle => 'مغادرة هذه العائلة؟';

  @override
  String leaveFamilyBody(String name) {
    return 'سيتم فك ارتباطك بـ \"$name\" ولن يعرضها هذا الجهاز بعد الآن. عندها فقط يمكنك إنشاء عائلة مختلفة أو الانضمام إليها.';
  }

  @override
  String get leave => 'مغادرة';

  @override
  String get alreadyOneFamily =>
      'أنت تنتمي بالفعل إلى عائلة. غادرها أولاً إذا أردت إنشاء عائلة مختلفة أو الانضمام إليها.';

  @override
  String get joinOnlyNoFamily =>
      'الانضمام برمز متاح فقط لمن لا ينتمي إلى عائلة بعد.';

  @override
  String get thisIsMe => 'هذا أنا';

  @override
  String get unbindProfile => 'فك ارتباط ملفي';

  @override
  String get myProfile => 'ملفي';

  @override
  String get addFather => 'إضافة الأب';

  @override
  String get addMother => 'إضافة الأم';

  @override
  String addFatherOf(String name) {
    return 'إضافة والد $name';
  }

  @override
  String addMotherOf(String name) {
    return 'إضافة والدة $name';
  }

  @override
  String profileBoundTo(String name) {
    return 'ملفك: $name';
  }

  @override
  String get importIntoMyFamily =>
      'يُضاف الأشخاص المستوردون إلى عائلتك الواحدة.';

  @override
  String get uploadPhoto => 'رفع صورة الملف الشخصي';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get usePhotoUrl => 'استخدام رابط الصورة';

  @override
  String get cropPhoto => 'قص الصورة';

  @override
  String get usePhoto => 'استخدام الصورة';

  @override
  String get dragToPosition => 'اسحب لتحديد الموضع واستخدم المنزلق للتكبير';

  @override
  String get profilePhoto => 'صورة الملف الشخصي';

  @override
  String get photoUploadFailed => 'تعذر رفع الصورة. تم حفظها على هذا الجهاز.';

  @override
  String get parentsChildren => 'من الوالدين إلى الأبناء';

  @override
  String get spouseLink => 'رابط الزوجين';

  @override
  String generationLabel(int number) {
    return 'جيل $number';
  }

  @override
  String get dashboard => 'لوحة المعلومات';

  @override
  String get familyMap => 'خريطة العائلة';

  @override
  String get whereRelativesLive => 'أين يعيش الأقارب';

  @override
  String get livingCity => 'مدينة الإقامة';

  @override
  String get livingCountry => 'بلد الإقامة';

  @override
  String get showOnMap => 'إظهار على خريطة العائلة';

  @override
  String get showOnMapHint =>
      'المدينة فقط، وليس العنوان الدقيق أبدًا. متوقف ما لم تفعّله.';

  @override
  String get mapPrivacyNote =>
      'الدبابيس في مركز المدينة. لا تُحفظ المنازل الدقيقة ولا تُعرض أبدًا.';

  @override
  String get noMapLocations =>
      'لا أقارب على الخريطة بعد. أضف مدينة إقامة وفعّل «إظهار على خريطة العائلة».';

  @override
  String get quickActions => 'إجراءات سريعة';

  @override
  String get recentMembers => 'أفراد العائلة';

  @override
  String get viewMap => 'عرض الخريطة';

  @override
  String citiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مدن',
      one: 'مدينة واحدة',
    );
    return '$_temp0';
  }

  @override
  String countriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count بلدان',
      one: 'بلد واحد',
    );
    return '$_temp0';
  }

  @override
  String relativesHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أقارب',
      one: 'قريب واحد',
    );
    return '$_temp0';
  }

  @override
  String hiddenFromMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أقارب أحياء غير معروضين (خصوصية أو لا مدينة بعد)',
      one: 'قريب حي واحد غير معروض (خصوصية أو لا مدينة بعد)',
    );
    return '$_temp0';
  }

  @override
  String get profileCompleteness => 'اكتمال الملفات';

  @override
  String livingIn(String place) {
    return 'يعيش في $place';
  }

  @override
  String get openTree => 'فتح الشجرة';

  @override
  String get noRemindersSoon =>
      'لا أعياد ميلاد أو ذكرى زواج في الستين يومًا القادمة.';

  @override
  String get today => 'اليوم';

  @override
  String get photoAlbums => 'ألبومات الصور';

  @override
  String get albumsSubtitle =>
      'يرفع أحد الأقارب، ويمكن للجميع المشاهدة والتنزيل';

  @override
  String get newAlbum => 'ألبوم جديد';

  @override
  String get albumTitle => 'عنوان الألبوم';

  @override
  String get albumDescription => 'الوصف (اختياري)';

  @override
  String get noAlbumsYet => 'لا توجد ألبومات بعد. أنشئ أول ألبوم عائلي.';

  @override
  String photosCount(int count) {
    return '$count صورة';
  }

  @override
  String get addPhotos => 'إضافة صور';

  @override
  String get uploadPhotos => 'رفع الصور';

  @override
  String get captionOptional => 'تعليق (اختياري)';

  @override
  String get downloadPhoto => 'تنزيل';

  @override
  String get deletePhoto => 'حذف الصورة';

  @override
  String get deleteAlbum => 'حذف الألبوم';

  @override
  String get editAlbum => 'تعديل الألبوم';

  @override
  String get albumVisibility => 'من يمكنه رؤية هذا الألبوم';

  @override
  String get visibilityFamily => 'العائلة كلها';

  @override
  String get visibilityEditors => 'المحررون فقط';

  @override
  String uploadedBy(String name) {
    return 'رفعها $name';
  }

  @override
  String get photoSaved => 'الصورة جاهزة للحفظ/المشاركة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا إشعارات بعد';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String birthdayIn(int days) {
    return 'عيد الميلاد بعد $days يوم';
  }

  @override
  String get birthdayToday => 'عيد الميلاد اليوم';

  @override
  String anniversaryIn(int days) {
    return 'ذكرى الزواج بعد $days يوم';
  }

  @override
  String get anniversaryToday => 'ذكرى الزواج اليوم';

  @override
  String remembranceIn(int days) {
    return 'ذكرى الوفاة بعد $days يوم';
  }

  @override
  String get remembranceToday => 'ذكرى الوفاة اليوم';

  @override
  String yearsTogether(int years) {
    return '$years عامًا معًا';
  }

  @override
  String newMemberJoined(String name) {
    return 'انضم $name إلى العائلة';
  }

  @override
  String linkRequestReceived(String name) {
    return 'طلب ربط قريب من $name';
  }

  @override
  String albumPhotoAdded(String album) {
    return 'صورة جديدة في $album';
  }

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get notifyBirthdays => 'تذكير أعياد الميلاد';

  @override
  String get notifyAnniversaries => 'تذكير ذكرى الزواج';

  @override
  String get notifyRemembrances => 'تذكير ذكرى الوفاة';

  @override
  String get notifyFamilyActivity => 'نشاط العائلة';

  @override
  String remindDaysBefore(int days) {
    return 'ذكّرني قبل $days يوم';
  }

  @override
  String get syncStatus => 'المزامنة';

  @override
  String get syncLocalOnly => 'محفوظ على هذا الجهاز';

  @override
  String syncPending(int count) {
    return '$count تغييرات بانتظار المزامنة';
  }

  @override
  String get syncSyncing => 'جارٍ المزامنة…';

  @override
  String get syncSynced => 'تمت مزامنة كل التغييرات';

  @override
  String get syncError => 'فشلت المزامنة — ستتم إعادة المحاولة';

  @override
  String get syncNow => 'زامن الآن';

  @override
  String lastSynced(String time) {
    return 'آخر مزامنة $time';
  }

  @override
  String get offlineSaved => 'حُفظ دون اتصال، سيُزامن عند الاتصال';

  @override
  String conflictsResolved(int count) {
    return 'حُلّ $count تعارض (احتُفظ بالأحدث)';
  }

  @override
  String get familyEvents => 'مناسبات العائلة';

  @override
  String get eventsSubtitle =>
      'أنشئ مناسبة واجمع صور وفيديوهات الجميع في ألبومها الخاص।';

  @override
  String get createEvent => 'إنشاء مناسبة';

  @override
  String get editFamilyEvent => 'تعديل المناسبة';

  @override
  String get deleteFamilyEvent => 'حذف المناسبة';

  @override
  String get eventType => 'نوع المناسبة';

  @override
  String get eventDate => 'التاريخ والوقت';

  @override
  String get eventPlace => 'المكان';

  @override
  String get eventDescription => 'الوصف';

  @override
  String get eventHost => 'المضيف';

  @override
  String get inviteWholeFamily => 'دعوة العائلة كلها';

  @override
  String get invitedMembers => 'الأعضاء المدعوون';

  @override
  String get rsvp => 'تأكيد الحضور';

  @override
  String get going => 'سأحضر';

  @override
  String get maybeGoing => 'ربما';

  @override
  String get cantGo => 'لا أستطيع الحضور';

  @override
  String get noEventsYet => 'لا مناسبات بعد. أنشئ أول مناسبة عائلية।';

  @override
  String get upcomingEvents => 'القادمة';

  @override
  String get pastEvents => 'المناسبات السابقة';

  @override
  String get calendarView => 'التقويم';

  @override
  String get listView => 'القائمة';

  @override
  String get eventAlbum => 'ألبوم المناسبة';

  @override
  String get addMedia => 'إضافة وسائط';

  @override
  String get uploadMedia => 'رفع الصور والفيديوهات';

  @override
  String mediaCount(int count) {
    return '$count صور وفيديوهات';
  }

  @override
  String get downloadMedia => 'تنزيل';

  @override
  String get deleteMedia => 'حذف الوسائط';

  @override
  String get wedding => 'زفاف';

  @override
  String get birthdayParty => 'عيد ميلاد';

  @override
  String get gathering => 'تجمع';

  @override
  String get reunion => 'لقاء عائلي';

  @override
  String get religiousEvent => 'ديني';

  @override
  String get otherEvent => 'أخرى';

  @override
  String guestsGoing(int count) {
    return '$count سيحضرون';
  }

  @override
  String eventReminder(String event) {
    return '$event قادمة';
  }

  @override
  String eventCreatedNote(String event) {
    return 'مناسبة عائلية جديدة: $event';
  }

  @override
  String eventMediaAdded(String event) {
    return 'صور/فيديوهات جديدة في $event';
  }

  @override
  String get notifyEvents => 'تذكيرات المناسبات';

  @override
  String get watchVideo => 'مشاهدة الفيديو';

  @override
  String get noMediaYet => 'لا صور أو فيديوهات بعد. أضف الأولى।';
}
