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
  String get myFamilies => 'मेरे परिवार';

  @override
  String get newFamily => 'नया परिवार';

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
  String get noFamilies => 'अभी कोई परिवार नहीं। अपना पहला परिवार बनाएं।';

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
      'अभी कोई संभावित रिश्तेदार नहीं मिला। दूसरी शाखा जोड़ें या दिखाना चालू करें।';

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
    return '$count दिनों में';
  }

  @override
  String turningYears(int years) {
    return '$years वर्ष के होंगे';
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
      'लोग, तस्वीरें, स्थान और यादें जोड़ें। परिवार कोड साझा करें ताकि दूर के रिश्तेदार जुड़ सकें।';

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
}
