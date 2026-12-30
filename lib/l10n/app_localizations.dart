import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('hi'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Tree Builder'**
  String get appTitle;

  /// No description provided for @myFamilies.
  ///
  /// In en, this message translates to:
  /// **'My Families'**
  String get myFamilies;

  /// No description provided for @newFamily.
  ///
  /// In en, this message translates to:
  /// **'New Family'**
  String get newFamily;

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyName;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @generations.
  ///
  /// In en, this message translates to:
  /// **'Generations'**
  String get generations;

  /// No description provided for @tree.
  ///
  /// In en, this message translates to:
  /// **'Tree'**
  String get tree;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get searchMembers;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMember;

  /// No description provided for @editMember.
  ///
  /// In en, this message translates to:
  /// **'Edit Member'**
  String get editMember;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @deathDate.
  ///
  /// In en, this message translates to:
  /// **'Death date'**
  String get deathDate;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @father.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get father;

  /// No description provided for @mother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get mother;

  /// No description provided for @spouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get spouse;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @siblings.
  ///
  /// In en, this message translates to:
  /// **'Siblings'**
  String get siblings;

  /// No description provided for @parents.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get parents;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @apiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get apiBaseUrl;

  /// No description provided for @apiHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for offline local mode'**
  String get apiHint;

  /// No description provided for @offlineMode.
  ///
  /// In en, this message translates to:
  /// **'Offline local mode'**
  String get offlineMode;

  /// No description provided for @syncPush.
  ///
  /// In en, this message translates to:
  /// **'Push to server'**
  String get syncPush;

  /// No description provided for @syncPull.
  ///
  /// In en, this message translates to:
  /// **'Pull from server'**
  String get syncPull;

  /// No description provided for @syncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sync completed'**
  String get syncSuccess;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Check the URL and connection.'**
  String get syncFailed;

  /// No description provided for @exportJson.
  ///
  /// In en, this message translates to:
  /// **'Export JSON'**
  String get exportJson;

  /// No description provided for @importJson.
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get importJson;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @pasteJsonHere.
  ///
  /// In en, this message translates to:
  /// **'Paste JSON here'**
  String get pasteJsonHere;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @invalidJson.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON'**
  String get invalidJson;

  /// No description provided for @deleteFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete family?'**
  String get deleteFamilyTitle;

  /// No description provided for @deleteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete member?'**
  String get deleteMemberTitle;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be permanently deleted.'**
  String deleteConfirm(String name);

  /// No description provided for @noFamilies.
  ///
  /// In en, this message translates to:
  /// **'No families yet. Create your first family.'**
  String get noFamilies;

  /// No description provided for @noMembers.
  ///
  /// In en, this message translates to:
  /// **'No members yet. Add the first member.'**
  String get noMembers;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matching members'**
  String get noResults;

  /// No description provided for @demoFamily.
  ///
  /// In en, this message translates to:
  /// **'Demo Family'**
  String get demoFamily;

  /// No description provided for @totalMembers.
  ///
  /// In en, this message translates to:
  /// **'Total members'**
  String get totalMembers;

  /// No description provided for @totalGenerations.
  ///
  /// In en, this message translates to:
  /// **'Total generations'**
  String get totalGenerations;

  /// No description provided for @living.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get living;

  /// No description provided for @deceased.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get deceased;

  /// No description provided for @born.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get born;

  /// No description provided for @died.
  ///
  /// In en, this message translates to:
  /// **'Died'**
  String get died;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} years old'**
  String ageYears(int age);

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @memberCount.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String memberCount(int count);

  /// No description provided for @generationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} generations'**
  String generationCount(int count);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @oldestMember.
  ///
  /// In en, this message translates to:
  /// **'Oldest member'**
  String get oldestMember;

  /// No description provided for @youngestMember.
  ///
  /// In en, this message translates to:
  /// **'Youngest member'**
  String get youngestMember;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Import completed'**
  String get importSuccess;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get required;

  /// No description provided for @apiEmail.
  ///
  /// In en, this message translates to:
  /// **'API email (optional)'**
  String get apiEmail;

  /// No description provided for @apiPassword.
  ///
  /// In en, this message translates to:
  /// **'API password (optional)'**
  String get apiPassword;

  /// No description provided for @panZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to pan, pinch or scroll to zoom. Tap a person for details.'**
  String get panZoomHint;

  /// No description provided for @connectFamily.
  ///
  /// In en, this message translates to:
  /// **'Connect Family'**
  String get connectFamily;

  /// No description provided for @familyCode.
  ///
  /// In en, this message translates to:
  /// **'Family code'**
  String get familyCode;

  /// No description provided for @yourFamilyCode.
  ///
  /// In en, this message translates to:
  /// **'Your family code'**
  String get yourFamilyCode;

  /// No description provided for @generateCode.
  ///
  /// In en, this message translates to:
  /// **'Generate code'**
  String get generateCode;

  /// No description provided for @regenerateCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get regenerateCode;

  /// No description provided for @shareCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Share this code with relatives. They enter it to join this family and bind their profile.'**
  String get shareCodeHint;

  /// No description provided for @joinFamily.
  ///
  /// In en, this message translates to:
  /// **'Join a family'**
  String get joinFamily;

  /// No description provided for @enterFamilyCode.
  ///
  /// In en, this message translates to:
  /// **'Enter family code'**
  String get enterFamilyCode;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @joinedFamily.
  ///
  /// In en, this message translates to:
  /// **'Joined {name}'**
  String joinedFamily(String name);

  /// No description provided for @codeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No family found with this code on this device. Check the code, or set up the server in Settings to join online.'**
  String get codeNotFound;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @discoverable.
  ///
  /// In en, this message translates to:
  /// **'Discoverable for relative matching'**
  String get discoverable;

  /// No description provided for @discoverableHint.
  ///
  /// In en, this message translates to:
  /// **'Other families can get a suggestion when you share a common ancestor. Living people stay hidden.'**
  String get discoverableHint;

  /// No description provided for @hideLiving.
  ///
  /// In en, this message translates to:
  /// **'Hide living people'**
  String get hideLiving;

  /// No description provided for @hideLivingHint.
  ///
  /// In en, this message translates to:
  /// **'Living members are hidden from matching and viewers.'**
  String get hideLivingHint;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Possible relatives'**
  String get recommendations;

  /// No description provided for @noRecommendations.
  ///
  /// In en, this message translates to:
  /// **'No possible relatives found yet. Import or add another family branch, or turn on discoverable.'**
  String get noRecommendations;

  /// No description provided for @commonAncestor.
  ///
  /// In en, this message translates to:
  /// **'Common ancestor'**
  String get commonAncestor;

  /// No description provided for @possibleSamePerson.
  ///
  /// In en, this message translates to:
  /// **'Possible same person'**
  String get possibleSamePerson;

  /// No description provided for @matchScore.
  ///
  /// In en, this message translates to:
  /// **'{score}% match'**
  String matchScore(int score);

  /// No description provided for @generationsUp.
  ///
  /// In en, this message translates to:
  /// **'{count} generations above you'**
  String generationsUp(int count);

  /// No description provided for @acceptLink.
  ///
  /// In en, this message translates to:
  /// **'Link profiles'**
  String get acceptLink;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @linked.
  ///
  /// In en, this message translates to:
  /// **'Profiles linked'**
  String get linked;

  /// No description provided for @relationshipFinder.
  ///
  /// In en, this message translates to:
  /// **'Relationship finder'**
  String get relationshipFinder;

  /// No description provided for @selectPerson.
  ///
  /// In en, this message translates to:
  /// **'Select person'**
  String get selectPerson;

  /// No description provided for @relationshipResult.
  ///
  /// In en, this message translates to:
  /// **'Relationship: {result}'**
  String relationshipResult(String result);

  /// No description provided for @relSelf.
  ///
  /// In en, this message translates to:
  /// **'same person'**
  String get relSelf;

  /// No description provided for @relSpouse.
  ///
  /// In en, this message translates to:
  /// **'spouse'**
  String get relSpouse;

  /// No description provided for @relSibling.
  ///
  /// In en, this message translates to:
  /// **'siblings'**
  String get relSibling;

  /// No description provided for @relAncestor.
  ///
  /// In en, this message translates to:
  /// **'ancestor ({count} generations up)'**
  String relAncestor(int count);

  /// No description provided for @relDescendant.
  ///
  /// In en, this message translates to:
  /// **'descendant ({count} generations down)'**
  String relDescendant(int count);

  /// No description provided for @relCousin.
  ///
  /// In en, this message translates to:
  /// **'cousin (degree {degree}, removed {removed})'**
  String relCousin(int degree, int removed);

  /// No description provided for @relUnrelated.
  ///
  /// In en, this message translates to:
  /// **'no known relation'**
  String get relUnrelated;

  /// No description provided for @selectFamily.
  ///
  /// In en, this message translates to:
  /// **'Select family'**
  String get selectFamily;

  /// No description provided for @onlineRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Online recommendations'**
  String get onlineRecommendations;

  /// No description provided for @linkRequests.
  ///
  /// In en, this message translates to:
  /// **'Link requests'**
  String get linkRequests;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Link request sent'**
  String get requestSent;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No link requests'**
  String get noRequests;

  /// No description provided for @boundProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile is bound to this family'**
  String get boundProfile;

  /// No description provided for @gedcomHint.
  ///
  /// In en, this message translates to:
  /// **'GEDCOM works with Ancestry, MyHeritage and FamilySearch.'**
  String get gedcomHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'hi', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'hi':
      return AppLocalizationsHi();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
