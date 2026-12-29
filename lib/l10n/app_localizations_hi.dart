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
}
