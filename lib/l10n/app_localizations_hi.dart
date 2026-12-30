// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'परिवार वृक्ष निर्माता';

  @override
  String get myFamilies => 'मेरा परिवार';

  @override
  String get newFamily => 'मेरा परिवार बनाएं';

  @override
  String get familyName => 'परिवार का नाम';

  @override
  String get create => 'बनाएं';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get delete => 'हटाएं';

  @override
  String get edit => 'संपादित करें';

  @override
  String get rename => 'नाम बदलें';

  @override
  String get members => 'सदस्य';

  @override
  String get generations => 'पीढ़ियाँ';

  @override
  String get tree => 'वृक्ष';

  @override
  String get statistics => 'आँकड़े';

  @override
  String get searchMembers => 'सदस्य खोजें';

  @override
  String get addMember => 'सदस्य जोड़ें';

  @override
  String get editMember => 'सदस्य संपादित करें';

  @override
  String get name => 'नाम';

  @override
  String get gender => 'लिंग';

  @override
  String get male => 'पुरुष';

  @override
  String get female => 'महिला';

  @override
  String get other => 'अन्य';

  @override
  String get birthDate => 'जन्म तिथि';

  @override
  String get deathDate => 'मृत्यु तिथि';

  @override
  String get notes => 'नोट्स';

  @override
  String get father => 'पिता';

  @override
  String get mother => 'माता';

  @override
  String get spouse => 'जीवनसाथी';

  @override
  String get children => 'बच्चे';

  @override
  String get siblings => 'भाई-बहन';

  @override
  String get parents => 'माता-पिता';

  @override
  String get none => 'कोई नहीं';

  @override
  String get notSet => 'निर्धारित नहीं';

  @override
  String get clear => 'साफ़ करें';

  @override
  String get language => 'भाषा';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get theme => 'थीम';

  @override
  String get light => 'हल्का';

  @override
  String get dark => 'गहरा';

  @override
  String get system => 'सिस्टम';

  @override
  String get apiBaseUrl => 'API बेस URL';

  @override
  String get apiHint => 'ऑफ़लाइन स्थानीय मोड के लिए खाली छोड़ें';

  @override
  String get offlineMode => 'ऑफ़लाइन स्थानीय मोड';

  @override
  String get syncPush => 'सर्वर पर भेजें';

  @override
  String get syncPull => 'सर्वर से लाएं';

  @override
  String get syncSuccess => 'सिंक पूरा हुआ';

  @override
  String get syncFailed => 'सिंक विफल। URL और कनेक्शन जांचें।';

  @override
  String get exportJson => 'JSON निर्यात करें';

  @override
  String get importJson => 'JSON आयात करें';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get copied => 'क्लिपबोर्ड पर कॉपी हुआ';

  @override
  String get pasteJsonHere => 'यहाँ JSON चिपकाएं';

  @override
  String get import => 'आयात करें';

  @override
  String get invalidJson => 'अमान्य JSON';

  @override
  String get deleteFamilyTitle => 'परिवार हटाएं?';

  @override
  String get deleteMemberTitle => 'सदस्य हटाएं?';

  @override
  String deleteConfirm(String name) {
    return '\"$name\" स्थायी रूप से हटा दिया जाएगा।';
  }

  @override
  String get noFamilies =>
      'अभी आपका कोई परिवार नहीं है। अपना एक परिवार बनाएं या परिवार कोड से जुड़ें।';

  @override
  String get noMembers => 'अभी कोई सदस्य नहीं। पहला सदस्य जोड़ें।';

  @override
  String get noResults => 'कोई मेल खाता सदस्य नहीं';

  @override
  String get demoFamily => 'डेमो परिवार';

  @override
  String get totalMembers => 'कुल सदस्य';

  @override
  String get totalGenerations => 'कुल पीढ़ियाँ';

  @override
  String get living => 'जीवित';

  @override
  String get deceased => 'मृत';

  @override
  String get born => 'जन्म';

  @override
  String get died => 'मृत्यु';

  @override
  String ageYears(int age) {
    return '$age वर्ष के';
  }

  @override
  String get unknown => 'अज्ञात';

  @override
  String memberCount(int count) {
    return '$count सदस्य';
  }

  @override
  String generationCount(int count) {
    return '$count पीढ़ियाँ';
  }

  @override
  String get close => 'बंद करें';

  @override
  String get details => 'विवरण';

  @override
  String get oldestMember => 'सबसे बुज़ुर्ग सदस्य';

  @override
  String get youngestMember => 'सबसे युवा सदस्य';

  @override
  String get importSuccess => 'आयात पूरा हुआ';

  @override
  String get required => 'यह फ़ील्ड आवश्यक है';

  @override
  String get apiEmail => 'API ईमेल (वैकल्पिक)';

  @override
  String get apiPassword => 'API पासवर्ड (वैकल्पिक)';

  @override
  String get panZoomHint =>
      'घुमाने के लिए खींचें, ज़ूम के लिए पिंच करें। विवरण के लिए व्यक्ति पर टैप करें।';

  @override
  String get connectFamily => 'परिवार जोड़ें';

  @override
  String get familyCode => 'परिवार कोड';

  @override
  String get yourFamilyCode => 'आपका परिवार कोड';

  @override
  String get generateCode => 'कोड बनाएँ';

  @override
  String get regenerateCode => 'नया कोड';

  @override
  String get shareCodeHint =>
      'यह कोड रिश्तेदारों को दें। वे इसे डालकर इस परिवार में शामिल होकर अपनी प्रोफ़ाइल जोड़ सकते हैं।';

  @override
  String get joinFamily => 'परिवार में शामिल हों';

  @override
  String get enterFamilyCode => 'परिवार कोड लिखें';

  @override
  String get yourName => 'आपका नाम';

  @override
  String get join => 'शामिल हों';

  @override
  String joinedFamily(String name) {
    return '$name में शामिल हो गए';
  }

  @override
  String get codeNotFound =>
      'इस कोड का परिवार इस डिवाइस पर नहीं मिला। कोड जाँचें, या ऑनलाइन शामिल होने के लिए सेटिंग्स में सर्वर लगाएँ।';

  @override
  String get privacy => 'गोपनीयता';

  @override
  String get discoverable => 'रिश्तेदार मिलान के लिए दिखाएँ';

  @override
  String get discoverableHint =>
      'साझा पूर्वज होने पर दूसरे परिवारों को सुझाव मिल सकता है। जीवित लोग छिपे रहेंगे।';

  @override
  String get hideLiving => 'जीवित लोगों को छिपाएँ';

  @override
  String get hideLivingHint =>
      'जीवित सदस्य मिलान और देखने वालों से छिपे रहेंगे।';

  @override
  String get recommendations => 'संभावित रिश्तेदार';

  @override
  String get noRecommendations =>
      'अभी कोई संभावित रिश्तेदार नहीं मिला। और पूर्वज जोड़ें या दिखाना चालू करें।';

  @override
  String get commonAncestor => 'साझा पूर्वज';

  @override
  String get possibleSamePerson => 'संभवतः एक ही व्यक्ति';

  @override
  String matchScore(int score) {
    return '$score% मिलान';
  }

  @override
  String generationsUp(int count) {
    return 'आपसे $count पीढ़ियाँ ऊपर';
  }

  @override
  String get acceptLink => 'प्रोफ़ाइल जोड़ें';

  @override
  String get dismiss => 'छोड़ें';

  @override
  String get linked => 'प्रोफ़ाइल जुड़ गईं';

  @override
  String get relationshipFinder => 'रिश्ता जानें';

  @override
  String get selectPerson => 'व्यक्ति चुनें';

  @override
  String relationshipResult(String result) {
    return 'रिश्ता: $result';
  }

  @override
  String get relSelf => 'एक ही व्यक्ति';

  @override
  String get relSpouse => 'पति/पत्नी';

  @override
  String get relSibling => 'भाई-बहन';

  @override
  String relAncestor(int count) {
    return 'पूर्वज ($count पीढ़ियाँ ऊपर)';
  }

  @override
  String relDescendant(int count) {
    return 'वंशज ($count पीढ़ियाँ नीचे)';
  }

  @override
  String relCousin(int degree, int removed) {
    return 'चचेरा भाई/बहन (दर्जा $degree, अंतर $removed)';
  }

  @override
  String get relUnrelated => 'कोई ज्ञात रिश्ता नहीं';

  @override
  String get selectFamily => 'परिवार चुनें';

  @override
  String get onlineRecommendations => 'ऑनलाइन सुझाव';

  @override
  String get linkRequests => 'जोड़ने के अनुरोध';

  @override
  String get accept => 'स्वीकार करें';

  @override
  String get reject => 'अस्वीकार करें';

  @override
  String get requestSent => 'अनुरोध भेज दिया गया';

  @override
  String get noRequests => 'कोई अनुरोध नहीं';

  @override
  String get boundProfile => 'आपकी प्रोफ़ाइल इस परिवार से जुड़ी है';

  @override
  String get gedcomHint =>
      'GEDCOM Ancestry, MyHeritage और FamilySearch के साथ चलता है।';

  @override
  String get timeline => 'समयरेखा';

  @override
  String get insights => 'जानकारी';

  @override
  String get reminders => 'आगामी अनुस्मारक';

  @override
  String get birthday => 'जन्मदिन';

  @override
  String get anniversary => 'विवाह वर्षगांठ';

  @override
  String get remembrance => 'स्मृति दिवस';

  @override
  String daysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों में',
      one: '1 दिन में',
    );
    return '$_temp0';
  }

  @override
  String turningYears(int years) {
    return '$years साल के हो रहे हैं';
  }

  @override
  String yearsSince(int years) {
    return '$years वर्ष';
  }

  @override
  String get places => 'स्थान';

  @override
  String get openMap => 'मानचित्र खोलें';

  @override
  String get photos => 'तस्वीरें';

  @override
  String get photoUrl => 'तस्वीर URL';

  @override
  String get addPhoto => 'तस्वीर URL जोड़ें';

  @override
  String get lifeEvents => 'जीवन घटनाएँ';

  @override
  String get addEvent => 'घटना जोड़ें';

  @override
  String get eventTitle => 'घटना शीर्षक';

  @override
  String get memories => 'यादें और कहानियाँ';

  @override
  String get addMemory => 'याद जोड़ें';

  @override
  String get memoryTitle => 'याद का शीर्षक';

  @override
  String get story => 'कहानी';

  @override
  String get birthPlace => 'जन्म स्थान';

  @override
  String get deathPlace => 'मृत्यु स्थान';

  @override
  String get occupation => 'व्यवसाय';

  @override
  String get marriageDate => 'विवाह तिथि';

  @override
  String get place => 'स्थान';

  @override
  String get date => 'तिथि';

  @override
  String get duplicates => 'संभावित डुप्लिकेट';

  @override
  String get merge => 'मर्ज करें';

  @override
  String mergeConfirm(String drop, String keep) {
    return '$drop को $keep में मर्ज करें? तस्वीरें, घटनाएँ और संबंध स्थानांतरित होंगे।';
  }

  @override
  String get noDuplicates => 'कोई डुप्लिकेट नहीं। पेड़ साफ़ है।';

  @override
  String get exportGedcom => 'GEDCOM निर्यात';

  @override
  String get importGedcom => 'GEDCOM आयात';

  @override
  String get pasteGedcom => 'GEDCOM पाठ यहाँ चिपकाएँ';

  @override
  String get printablePoster => 'मुद्रण योग्य पोस्टर (SVG)';

  @override
  String get printablePdf => 'मुद्रण योग्य PDF (base64)';

  @override
  String get averageLifespan => 'औसत आयु';

  @override
  String get longestLived => 'सबसे लंबी आयु';

  @override
  String get mostChildren => 'सबसे अधिक बच्चे';

  @override
  String get completeness => 'प्रोफ़ाइल पूर्णता';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterLiving => 'जीवित';

  @override
  String get filterDeceased => 'दिवंगत';

  @override
  String get filterPhoto => 'तस्वीर सहित';

  @override
  String get filterMemories => 'यादों सहित';

  @override
  String get filterRoots => 'जड़ें';

  @override
  String get onboardingTitle => 'आपकी पारिवारिक कहानी में स्वागत है';

  @override
  String get onboardingBody =>
      'एक व्यक्ति का एक ही परिवार होता है। लोग, तस्वीरें, स्थान और यादें जोड़ें — परदादा और परदादी समेत। परिवार कोड साझा करें ताकि दूर के रिश्तेदार जुड़कर अपनी प्रोफ़ाइल जोड़ सकें।';

  @override
  String get gotIt => 'समझ गया';

  @override
  String get exploreDemo => 'डेमो परिवार देखें';

  @override
  String get noReminders => 'जल्द कोई जन्मदिन नहीं।';

  @override
  String get noTimeline => 'समयरेखा के लिए तिथियाँ जोड़ें।';

  @override
  String get noPlaces => 'स्थान देखने के लिए जन्म स्थान जोड़ें।';

  @override
  String bornIn(String place) {
    return '$place में जन्म';
  }

  @override
  String memberPhoto(String name) {
    return '$name की तस्वीर';
  }

  @override
  String get oneFamilyTitle => 'एक व्यक्ति, एक परिवार';

  @override
  String get oneFamilyBody =>
      'आप पहले से इस परिवार का हिस्सा हैं, इसलिए दूसरा परिवार नहीं बना सकते और न जुड़ सकते हैं। इसके बजाय यहीं और लोग जोड़ें — माता-पिता, दादा-दादी, परदादा-परदादी और उनसे ऊपर की हर पीढ़ी।';

  @override
  String get leaveFamily => 'परिवार छोड़ें';

  @override
  String get leaveFamilyTitle => 'यह परिवार छोड़ें?';

  @override
  String leaveFamilyBody(String name) {
    return 'आपकी प्रोफ़ाइल \"$name\" से अलग हो जाएगी और यह डिवाइस उसे अब नहीं दिखाएगा। तभी आप दूसरा परिवार बना या उससे जुड़ सकेंगे।';
  }

  @override
  String get leave => 'छोड़ें';

  @override
  String get alreadyOneFamily =>
      'आप पहले से एक परिवार का हिस्सा हैं। दूसरा परिवार बनाने या जुड़ने के लिए पहले उसे छोड़ें।';

  @override
  String get joinOnlyNoFamily =>
      'कोड से जुड़ना केवल उसके लिए है जो अभी किसी परिवार का हिस्सा न हो।';

  @override
  String get thisIsMe => 'यह मैं हूँ';

  @override
  String get unbindProfile => 'मेरी प्रोफ़ाइल अलग करें';

  @override
  String get myProfile => 'मेरी प्रोफ़ाइल';

  @override
  String get addFather => 'पिता जोड़ें';

  @override
  String get addMother => 'माता जोड़ें';

  @override
  String addFatherOf(String name) {
    return '$name के पिता जोड़ें';
  }

  @override
  String addMotherOf(String name) {
    return '$name की माता जोड़ें';
  }

  @override
  String profileBoundTo(String name) {
    return 'आपकी प्रोफ़ाइल: $name';
  }

  @override
  String get importIntoMyFamily =>
      'आयात किए गए लोग आपके एक परिवार में जुड़ते हैं।';

  @override
  String get uploadPhoto => 'प्रोफ़ाइल फ़ोटो अपलोड करें';

  @override
  String get changePhoto => 'फ़ोटो बदलें';

  @override
  String get removePhoto => 'फ़ोटो हटाएँ';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String get usePhotoUrl => 'फ़ोटो URL उपयोग करें';

  @override
  String get cropPhoto => 'फ़ोटो क्रॉप करें';

  @override
  String get usePhoto => 'फ़ोटो उपयोग करें';

  @override
  String get dragToPosition =>
      'स्थिति बदलने के लिए खींचें, ज़ूम के लिए स्लाइडर उपयोग करें';

  @override
  String get profilePhoto => 'प्रोफ़ाइल फ़ोटो';

  @override
  String get photoUploadFailed =>
      'फ़ोटो अपलोड नहीं हो सकी। यह इसी डिवाइस पर सहेजी गई है।';

  @override
  String get parentsChildren => 'माता-पिता से बच्चे';

  @override
  String get spouseLink => 'पति/पत्नी संबंध';

  @override
  String generationLabel(int number) {
    return 'पीढ़ी $number';
  }

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get familyMap => 'परिवार मानचित्र';

  @override
  String get whereRelativesLive => 'रिश्तेदार कहाँ रहते हैं';

  @override
  String get livingCity => 'निवास शहर';

  @override
  String get livingCountry => 'निवास देश';

  @override
  String get showOnMap => 'परिवार मानचित्र पर दिखाएं';

  @override
  String get showOnMapHint =>
      'केवल शहर, सटीक पता कभी नहीं। जब तक आप चालू न करें, बंद रहेगा।';

  @override
  String get mapPrivacyNote =>
      'पिन शहर के केंद्र पर है। सटीक घर कभी संग्रहीत या दिखाए नहीं जाते।';

  @override
  String get noMapLocations =>
      'मानचित्र पर अभी कोई रिश्तेदार नहीं। निवास शहर जोड़ें और “परिवार मानचित्र पर दिखाएं” चालू करें।';

  @override
  String get quickActions => 'त्वरित कार्य';

  @override
  String get recentMembers => 'परिवार के सदस्य';

  @override
  String get viewMap => 'मानचित्र देखें';

  @override
  String citiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शहर',
      one: '1 शहर',
    );
    return '$_temp0';
  }

  @override
  String countriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count देश',
      one: '1 देश',
    );
    return '$_temp0';
  }

  @override
  String relativesHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिश्तेदार',
      one: '1 रिश्तेदार',
    );
    return '$_temp0';
  }

  @override
  String hiddenFromMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जीवित रिश्तेदार नहीं दिखाए (गोपनीयता या शहर नहीं)',
      one: '1 जीवित रिश्तेदार नहीं दिखाया (गोपनीयता या शहर नहीं)',
    );
    return '$_temp0';
  }

  @override
  String get profileCompleteness => 'प्रोफ़ाइल पूर्णता';

  @override
  String livingIn(String place) {
    return '$place में रहते हैं';
  }

  @override
  String get openTree => 'वृक्ष खोलें';

  @override
  String get noRemindersSoon =>
      'अगले 60 दिनों में कोई जन्मदिन या वर्षगांठ नहीं।';

  @override
  String get today => 'आज';

  @override
  String get photoAlbums => 'फोटो एल्बम';

  @override
  String get albumsSubtitle =>
      'एक रिश्तेदार अपलोड करे, सब देख और डाउनलोड कर सकते हैं';

  @override
  String get newAlbum => 'नया एल्बम';

  @override
  String get albumTitle => 'एल्बम शीर्षक';

  @override
  String get albumDescription => 'विवरण (वैकल्पिक)';

  @override
  String get noAlbumsYet => 'अभी कोई एल्बम नहीं। पहला पारिवारिक एल्बम बनाएं।';

  @override
  String photosCount(int count) {
    return '$count फोटो';
  }

  @override
  String get addPhotos => 'फोटो जोड़ें';

  @override
  String get uploadPhotos => 'फोटो अपलोड करें';

  @override
  String get captionOptional => 'कैप्शन (वैकल्पिक)';

  @override
  String get downloadPhoto => 'डाउनलोड';

  @override
  String get deletePhoto => 'फोटो हटाएं';

  @override
  String get deleteAlbum => 'एल्बम हटाएं';

  @override
  String get editAlbum => 'एल्बम बदलें';

  @override
  String get albumVisibility => 'यह एल्बम कौन देख सकता है';

  @override
  String get visibilityFamily => 'पूरा परिवार';

  @override
  String get visibilityEditors => 'केवल संपादक';

  @override
  String uploadedBy(String name) {
    return '$name ने अपलोड किया';
  }

  @override
  String get photoSaved => 'फोटो सहेजने/साझा करने के लिए तैयार है';

  @override
  String get notifications => 'सूचनाएं';

  @override
  String get noNotifications => 'अभी कोई सूचना नहीं';

  @override
  String get markAllRead => 'सभी पढ़ा हुआ करें';

  @override
  String birthdayIn(int days) {
    return 'जन्मदिन $days दिन में';
  }

  @override
  String get birthdayToday => 'आज जन्मदिन है';

  @override
  String anniversaryIn(int days) {
    return 'शादी की सालगिरह $days दिन में';
  }

  @override
  String get anniversaryToday => 'आज शादी की सालगिरह है';

  @override
  String remembranceIn(int days) {
    return 'पुण्यतिथि $days दिन में';
  }

  @override
  String get remembranceToday => 'आज पुण्यतिथि है';

  @override
  String yearsTogether(int years) {
    return 'साथ $years साल';
  }

  @override
  String newMemberJoined(String name) {
    return '$name परिवार में शामिल हुए';
  }

  @override
  String linkRequestReceived(String name) {
    return '$name से रिश्तेदार लिंक अनुरोध';
  }

  @override
  String albumPhotoAdded(String album) {
    return '$album में नई फोटो';
  }

  @override
  String get notificationSettings => 'सूचना सेटिंग';

  @override
  String get notifyBirthdays => 'जन्मदिन अनुस्मारक';

  @override
  String get notifyAnniversaries => 'सालगिरह अनुस्मारक';

  @override
  String get notifyRemembrances => 'पुण्यतिथि अनुस्मारक';

  @override
  String get notifyFamilyActivity => 'पारिवारिक गतिविधि';

  @override
  String remindDaysBefore(int days) {
    return '$days दिन पहले याद दिलाएं';
  }

  @override
  String get syncStatus => 'सिंक';

  @override
  String get syncLocalOnly => 'इस डिवाइस पर सहेजा गया';

  @override
  String syncPending(int count) {
    return '$count बदलाव सिंक की प्रतीक्षा में';
  }

  @override
  String get syncSyncing => 'सिंक हो रहा है…';

  @override
  String get syncSynced => 'सभी बदलाव सिंक हो गए';

  @override
  String get syncError => 'सिंक विफल — फिर प्रयास होगा';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String lastSynced(String time) {
    return 'अंतिम सिंक $time';
  }

  @override
  String get offlineSaved => 'ऑफ़लाइन सहेजा गया, ऑनलाइन होने पर सिंक होगा';

  @override
  String conflictsResolved(int count) {
    return '$count टकराव सुलझे (नया बदलाव रखा गया)';
  }

  @override
  String get familyEvents => 'पारिवारिक कार्यक्रम';

  @override
  String get eventsSubtitle =>
      'कार्यक्रम बनाएं और सबकी तस्वीरें व वीडियो उसके अपने एल्बम में इकट्ठा करें।';

  @override
  String get createEvent => 'कार्यक्रम बनाएं';

  @override
  String get editFamilyEvent => 'कार्यक्रम संपादित करें';

  @override
  String get deleteFamilyEvent => 'कार्यक्रम हटाएं';

  @override
  String get eventType => 'कार्यक्रम का प्रकार';

  @override
  String get eventDate => 'तारीख और समय';

  @override
  String get eventPlace => 'स्थान';

  @override
  String get eventDescription => 'विवरण';

  @override
  String get eventHost => 'मेज़बान';

  @override
  String get inviteWholeFamily => 'पूरे परिवार को आमंत्रित करें';

  @override
  String get invitedMembers => 'आमंत्रित सदस्य';

  @override
  String get rsvp => 'उपस्थिति बताएं';

  @override
  String get going => 'आऊंगा/आऊंगी';

  @override
  String get maybeGoing => 'शायद';

  @override
  String get cantGo => 'नहीं आ सकता';

  @override
  String get noEventsYet =>
      'अभी कोई कार्यक्रम नहीं। पहला पारिवारिक कार्यक्रम बनाएं।';

  @override
  String get upcomingEvents => 'आगामी';

  @override
  String get pastEvents => 'पिछले कार्यक्रम';

  @override
  String get calendarView => 'कैलेंडर';

  @override
  String get listView => 'सूची';

  @override
  String get eventAlbum => 'कार्यक्रम एल्बम';

  @override
  String get addMedia => 'मीडिया जोड़ें';

  @override
  String get uploadMedia => 'तस्वीरें और वीडियो अपलोड करें';

  @override
  String mediaCount(int count) {
    return '$count तस्वीरें और वीडियो';
  }

  @override
  String get downloadMedia => 'डाउनलोड';

  @override
  String get deleteMedia => 'मीडिया हटाएं';

  @override
  String get wedding => 'शादी';

  @override
  String get birthdayParty => 'जन्मदिन';

  @override
  String get gathering => 'मिलन';

  @override
  String get reunion => 'पुनर्मिलन';

  @override
  String get religiousEvent => 'धार्मिक';

  @override
  String get otherEvent => 'अन्य';

  @override
  String guestsGoing(int count) {
    return '$count आ रहे हैं';
  }

  @override
  String eventReminder(String event) {
    return '$event आने वाला है';
  }

  @override
  String eventCreatedNote(String event) {
    return 'नया पारिवारिक कार्यक्रम: $event';
  }

  @override
  String eventMediaAdded(String event) {
    return '$event में नई तस्वीरें/वीडियो';
  }

  @override
  String get notifyEvents => 'कार्यक्रम अनुस्मारक';

  @override
  String get watchVideo => 'वीडियो देखें';

  @override
  String get noMediaYet => 'अभी कोई तस्वीर या वीडियो नहीं। पहली जोड़ें।';
}
