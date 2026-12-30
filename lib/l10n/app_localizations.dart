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
  /// **'My Family'**
  String get myFamilies;

  /// No description provided for @newFamily.
  ///
  /// In en, this message translates to:
  /// **'Create my family'**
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
  /// **'You have no family yet. Create your one family, or join with a family code.'**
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
  /// **'No possible relatives found yet. Add more ancestors, or turn on discoverable.'**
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

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get timeline;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming reminders'**
  String get reminders;

  /// No description provided for @birthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthday;

  /// No description provided for @anniversary.
  ///
  /// In en, this message translates to:
  /// **'Anniversary'**
  String get anniversary;

  /// No description provided for @remembrance.
  ///
  /// In en, this message translates to:
  /// **'Remembrance'**
  String get remembrance;

  /// No description provided for @daysAway.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, =1{1 day} other{{count} days}}'**
  String daysAway(int count);

  /// No description provided for @turningYears.
  ///
  /// In en, this message translates to:
  /// **'Turning {years}'**
  String turningYears(int years);

  /// No description provided for @yearsSince.
  ///
  /// In en, this message translates to:
  /// **'{years} years'**
  String yearsSince(int years);

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get places;

  /// No description provided for @openMap.
  ///
  /// In en, this message translates to:
  /// **'Open map'**
  String get openMap;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @photoUrl.
  ///
  /// In en, this message translates to:
  /// **'Photo URL'**
  String get photoUrl;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo URL'**
  String get addPhoto;

  /// No description provided for @lifeEvents.
  ///
  /// In en, this message translates to:
  /// **'Life events'**
  String get lifeEvents;

  /// No description provided for @addEvent.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get addEvent;

  /// No description provided for @eventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event title'**
  String get eventTitle;

  /// No description provided for @memories.
  ///
  /// In en, this message translates to:
  /// **'Memories & stories'**
  String get memories;

  /// No description provided for @addMemory.
  ///
  /// In en, this message translates to:
  /// **'Add memory'**
  String get addMemory;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory title'**
  String get memoryTitle;

  /// No description provided for @story.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get story;

  /// No description provided for @birthPlace.
  ///
  /// In en, this message translates to:
  /// **'Birth place'**
  String get birthPlace;

  /// No description provided for @deathPlace.
  ///
  /// In en, this message translates to:
  /// **'Death place'**
  String get deathPlace;

  /// No description provided for @occupation.
  ///
  /// In en, this message translates to:
  /// **'Occupation'**
  String get occupation;

  /// No description provided for @marriageDate.
  ///
  /// In en, this message translates to:
  /// **'Marriage date'**
  String get marriageDate;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @duplicates.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get duplicates;

  /// No description provided for @merge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get merge;

  /// No description provided for @mergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Merge {drop} into {keep}? Photos, events and family links move over.'**
  String mergeConfirm(String drop, String keep);

  /// No description provided for @noDuplicates.
  ///
  /// In en, this message translates to:
  /// **'No duplicates found. Your tree looks clean.'**
  String get noDuplicates;

  /// No description provided for @exportGedcom.
  ///
  /// In en, this message translates to:
  /// **'Export GEDCOM'**
  String get exportGedcom;

  /// No description provided for @importGedcom.
  ///
  /// In en, this message translates to:
  /// **'Import GEDCOM'**
  String get importGedcom;

  /// No description provided for @pasteGedcom.
  ///
  /// In en, this message translates to:
  /// **'Paste GEDCOM text here'**
  String get pasteGedcom;

  /// No description provided for @printablePoster.
  ///
  /// In en, this message translates to:
  /// **'Printable poster (SVG)'**
  String get printablePoster;

  /// No description provided for @printablePdf.
  ///
  /// In en, this message translates to:
  /// **'Printable PDF (base64)'**
  String get printablePdf;

  /// No description provided for @averageLifespan.
  ///
  /// In en, this message translates to:
  /// **'Average lifespan'**
  String get averageLifespan;

  /// No description provided for @longestLived.
  ///
  /// In en, this message translates to:
  /// **'Longest lived'**
  String get longestLived;

  /// No description provided for @mostChildren.
  ///
  /// In en, this message translates to:
  /// **'Most children'**
  String get mostChildren;

  /// No description provided for @completeness.
  ///
  /// In en, this message translates to:
  /// **'Profile completeness'**
  String get completeness;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterLiving.
  ///
  /// In en, this message translates to:
  /// **'Living'**
  String get filterLiving;

  /// No description provided for @filterDeceased.
  ///
  /// In en, this message translates to:
  /// **'Deceased'**
  String get filterDeceased;

  /// No description provided for @filterPhoto.
  ///
  /// In en, this message translates to:
  /// **'With photo'**
  String get filterPhoto;

  /// No description provided for @filterMemories.
  ///
  /// In en, this message translates to:
  /// **'With memories'**
  String get filterMemories;

  /// No description provided for @filterRoots.
  ///
  /// In en, this message translates to:
  /// **'Roots'**
  String get filterRoots;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your family story'**
  String get onboardingTitle;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'One person has one family. Add people, photos, places and memories — including your great-grandfather and great-grandmother. Share your family code so distant relatives can join and bind their profile.'**
  String get onboardingBody;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @exploreDemo.
  ///
  /// In en, this message translates to:
  /// **'Explore the demo family'**
  String get exploreDemo;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No birthdays or anniversaries coming up soon.'**
  String get noReminders;

  /// No description provided for @noTimeline.
  ///
  /// In en, this message translates to:
  /// **'Add dates to see your family timeline.'**
  String get noTimeline;

  /// No description provided for @noPlaces.
  ///
  /// In en, this message translates to:
  /// **'Add birth places and event places to see them here.'**
  String get noPlaces;

  /// No description provided for @bornIn.
  ///
  /// In en, this message translates to:
  /// **'Born in {place}'**
  String bornIn(String place);

  /// No description provided for @memberPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String memberPhoto(String name);

  /// No description provided for @oneFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'One person, one family'**
  String get oneFamilyTitle;

  /// No description provided for @oneFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'You already belong to this family, so you cannot create or join another one. Add more people here instead — parents, grandparents, great-grandfather and great-grandmother, and every generation above them.'**
  String get oneFamilyBody;

  /// No description provided for @leaveFamily.
  ///
  /// In en, this message translates to:
  /// **'Leave family'**
  String get leaveFamily;

  /// No description provided for @leaveFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this family?'**
  String get leaveFamilyTitle;

  /// No description provided for @leaveFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'You will be unbound from \"{name}\" and this device will no longer show it. Only then can you create or join a different family.'**
  String leaveFamilyBody(String name);

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @alreadyOneFamily.
  ///
  /// In en, this message translates to:
  /// **'You already belong to a family. Leave it first if you want to create or join a different one.'**
  String get alreadyOneFamily;

  /// No description provided for @joinOnlyNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Joining with a code is only for someone who does not belong to a family yet.'**
  String get joinOnlyNoFamily;

  /// No description provided for @thisIsMe.
  ///
  /// In en, this message translates to:
  /// **'This is me'**
  String get thisIsMe;

  /// No description provided for @unbindProfile.
  ///
  /// In en, this message translates to:
  /// **'Unbind my profile'**
  String get unbindProfile;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @addFather.
  ///
  /// In en, this message translates to:
  /// **'Add father'**
  String get addFather;

  /// No description provided for @addMother.
  ///
  /// In en, this message translates to:
  /// **'Add mother'**
  String get addMother;

  /// No description provided for @addFatherOf.
  ///
  /// In en, this message translates to:
  /// **'Add father of {name}'**
  String addFatherOf(String name);

  /// No description provided for @addMotherOf.
  ///
  /// In en, this message translates to:
  /// **'Add mother of {name}'**
  String addMotherOf(String name);

  /// No description provided for @profileBoundTo.
  ///
  /// In en, this message translates to:
  /// **'Your profile: {name}'**
  String profileBoundTo(String name);

  /// No description provided for @importIntoMyFamily.
  ///
  /// In en, this message translates to:
  /// **'Imported people are added to your one family.'**
  String get importIntoMyFamily;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload profile photo'**
  String get uploadPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @usePhotoUrl.
  ///
  /// In en, this message translates to:
  /// **'Use photo URL'**
  String get usePhotoUrl;

  /// No description provided for @cropPhoto.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get cropPhoto;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use photo'**
  String get usePhoto;

  /// No description provided for @dragToPosition.
  ///
  /// In en, this message translates to:
  /// **'Drag to position, use slider to zoom'**
  String get dragToPosition;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo could not be uploaded. It was saved on this device.'**
  String get photoUploadFailed;

  /// No description provided for @parentsChildren.
  ///
  /// In en, this message translates to:
  /// **'Parents to children'**
  String get parentsChildren;

  /// No description provided for @spouseLink.
  ///
  /// In en, this message translates to:
  /// **'Spouse link'**
  String get spouseLink;

  /// No description provided for @generationLabel.
  ///
  /// In en, this message translates to:
  /// **'Gen {number}'**
  String generationLabel(int number);

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @familyMap.
  ///
  /// In en, this message translates to:
  /// **'Family map'**
  String get familyMap;

  /// No description provided for @whereRelativesLive.
  ///
  /// In en, this message translates to:
  /// **'Where relatives live'**
  String get whereRelativesLive;

  /// No description provided for @livingCity.
  ///
  /// In en, this message translates to:
  /// **'Living city'**
  String get livingCity;

  /// No description provided for @livingCountry.
  ///
  /// In en, this message translates to:
  /// **'Living country'**
  String get livingCountry;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on family map'**
  String get showOnMap;

  /// No description provided for @showOnMapHint.
  ///
  /// In en, this message translates to:
  /// **'City only, never exact address. Off unless you turn it on.'**
  String get showOnMapHint;

  /// No description provided for @mapPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Pins sit on the city centre. Exact homes are never stored or shown.'**
  String get mapPrivacyNote;

  /// No description provided for @noMapLocations.
  ///
  /// In en, this message translates to:
  /// **'No relatives on the map yet. Add a living city and turn on “Show on family map”.'**
  String get noMapLocations;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @recentMembers.
  ///
  /// In en, this message translates to:
  /// **'Family members'**
  String get recentMembers;

  /// No description provided for @viewMap.
  ///
  /// In en, this message translates to:
  /// **'View map'**
  String get viewMap;

  /// No description provided for @citiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 city} other{{count} cities}}'**
  String citiesCount(int count);

  /// No description provided for @countriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 country} other{{count} countries}}'**
  String countriesCount(int count);

  /// No description provided for @relativesHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 relative} other{{count} relatives}}'**
  String relativesHere(int count);

  /// No description provided for @hiddenFromMap.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 living relative not shown (privacy or no city yet)} other{{count} living relatives not shown (privacy or no city yet)}}'**
  String hiddenFromMap(int count);

  /// No description provided for @profileCompleteness.
  ///
  /// In en, this message translates to:
  /// **'Profile completeness'**
  String get profileCompleteness;

  /// No description provided for @livingIn.
  ///
  /// In en, this message translates to:
  /// **'Living in {place}'**
  String livingIn(String place);

  /// No description provided for @openTree.
  ///
  /// In en, this message translates to:
  /// **'Open tree'**
  String get openTree;

  /// No description provided for @noRemindersSoon.
  ///
  /// In en, this message translates to:
  /// **'No birthdays or anniversaries in the next 60 days.'**
  String get noRemindersSoon;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @photoAlbums.
  ///
  /// In en, this message translates to:
  /// **'Photo albums'**
  String get photoAlbums;

  /// No description provided for @albumsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One relative uploads, everyone can view and download'**
  String get albumsSubtitle;

  /// No description provided for @newAlbum.
  ///
  /// In en, this message translates to:
  /// **'New album'**
  String get newAlbum;

  /// No description provided for @albumTitle.
  ///
  /// In en, this message translates to:
  /// **'Album title'**
  String get albumTitle;

  /// No description provided for @albumDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get albumDescription;

  /// No description provided for @noAlbumsYet.
  ///
  /// In en, this message translates to:
  /// **'No albums yet. Create the first family album.'**
  String get noAlbumsYet;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String photosCount(int count);

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @uploadPhotos.
  ///
  /// In en, this message translates to:
  /// **'Upload photos'**
  String get uploadPhotos;

  /// No description provided for @captionOptional.
  ///
  /// In en, this message translates to:
  /// **'Caption (optional)'**
  String get captionOptional;

  /// No description provided for @downloadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadPhoto;

  /// No description provided for @deletePhoto.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get deletePhoto;

  /// No description provided for @deleteAlbum.
  ///
  /// In en, this message translates to:
  /// **'Delete album'**
  String get deleteAlbum;

  /// No description provided for @editAlbum.
  ///
  /// In en, this message translates to:
  /// **'Edit album'**
  String get editAlbum;

  /// No description provided for @albumVisibility.
  ///
  /// In en, this message translates to:
  /// **'Who can see this album'**
  String get albumVisibility;

  /// No description provided for @visibilityFamily.
  ///
  /// In en, this message translates to:
  /// **'Whole family'**
  String get visibilityFamily;

  /// No description provided for @visibilityEditors.
  ///
  /// In en, this message translates to:
  /// **'Editors only'**
  String get visibilityEditors;

  /// No description provided for @uploadedBy.
  ///
  /// In en, this message translates to:
  /// **'Uploaded by {name}'**
  String uploadedBy(String name);

  /// No description provided for @photoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo ready to save/share'**
  String get photoSaved;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @birthdayIn.
  ///
  /// In en, this message translates to:
  /// **'Birthday in {days} days'**
  String birthdayIn(int days);

  /// No description provided for @birthdayToday.
  ///
  /// In en, this message translates to:
  /// **'Birthday today'**
  String get birthdayToday;

  /// No description provided for @anniversaryIn.
  ///
  /// In en, this message translates to:
  /// **'Anniversary in {days} days'**
  String anniversaryIn(int days);

  /// No description provided for @anniversaryToday.
  ///
  /// In en, this message translates to:
  /// **'Anniversary today'**
  String get anniversaryToday;

  /// No description provided for @remembranceIn.
  ///
  /// In en, this message translates to:
  /// **'Remembrance in {days} days'**
  String remembranceIn(int days);

  /// No description provided for @remembranceToday.
  ///
  /// In en, this message translates to:
  /// **'Remembrance today'**
  String get remembranceToday;

  /// No description provided for @yearsTogether.
  ///
  /// In en, this message translates to:
  /// **'{years} years together'**
  String yearsTogether(int years);

  /// No description provided for @newMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the family'**
  String newMemberJoined(String name);

  /// No description provided for @linkRequestReceived.
  ///
  /// In en, this message translates to:
  /// **'Relative link request from {name}'**
  String linkRequestReceived(String name);

  /// No description provided for @albumPhotoAdded.
  ///
  /// In en, this message translates to:
  /// **'New photo in {album}'**
  String albumPhotoAdded(String album);

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @notifyBirthdays.
  ///
  /// In en, this message translates to:
  /// **'Birthday reminders'**
  String get notifyBirthdays;

  /// No description provided for @notifyAnniversaries.
  ///
  /// In en, this message translates to:
  /// **'Anniversary reminders'**
  String get notifyAnniversaries;

  /// No description provided for @notifyRemembrances.
  ///
  /// In en, this message translates to:
  /// **'Remembrance reminders'**
  String get notifyRemembrances;

  /// No description provided for @notifyFamilyActivity.
  ///
  /// In en, this message translates to:
  /// **'Family activity'**
  String get notifyFamilyActivity;

  /// No description provided for @remindDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me {days} days before'**
  String remindDaysBefore(int days);

  /// No description provided for @syncStatus.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncStatus;

  /// No description provided for @syncLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get syncLocalOnly;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count} changes waiting to sync'**
  String syncPending(int count);

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes synced'**
  String get syncSynced;

  /// No description provided for @syncError.
  ///
  /// In en, this message translates to:
  /// **'Sync failed — will retry'**
  String get syncError;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String lastSynced(String time);

  /// No description provided for @offlineSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved offline, will sync when online'**
  String get offlineSaved;

  /// No description provided for @conflictsResolved.
  ///
  /// In en, this message translates to:
  /// **'{count} conflicts resolved (newest change kept)'**
  String conflictsResolved(int count);

  /// No description provided for @familyEvents.
  ///
  /// In en, this message translates to:
  /// **'Family events'**
  String get familyEvents;

  /// No description provided for @eventsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an event and collect everyone\'s photos and videos in its own album.'**
  String get eventsSubtitle;

  /// No description provided for @createEvent.
  ///
  /// In en, this message translates to:
  /// **'Create event'**
  String get createEvent;

  /// No description provided for @editFamilyEvent.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get editFamilyEvent;

  /// No description provided for @deleteFamilyEvent.
  ///
  /// In en, this message translates to:
  /// **'Delete event'**
  String get deleteFamilyEvent;

  /// No description provided for @eventType.
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get eventType;

  /// No description provided for @eventDate.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get eventDate;

  /// No description provided for @eventPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get eventPlace;

  /// No description provided for @eventDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventDescription;

  /// No description provided for @eventHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get eventHost;

  /// No description provided for @inviteWholeFamily.
  ///
  /// In en, this message translates to:
  /// **'Invite whole family'**
  String get inviteWholeFamily;

  /// No description provided for @invitedMembers.
  ///
  /// In en, this message translates to:
  /// **'Invited members'**
  String get invitedMembers;

  /// No description provided for @rsvp.
  ///
  /// In en, this message translates to:
  /// **'RSVP'**
  String get rsvp;

  /// No description provided for @going.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get going;

  /// No description provided for @maybeGoing.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get maybeGoing;

  /// No description provided for @cantGo.
  ///
  /// In en, this message translates to:
  /// **'Can\'t go'**
  String get cantGo;

  /// No description provided for @noEventsYet.
  ///
  /// In en, this message translates to:
  /// **'No events yet. Create the first family event.'**
  String get noEventsYet;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcomingEvents;

  /// No description provided for @pastEvents.
  ///
  /// In en, this message translates to:
  /// **'Past events'**
  String get pastEvents;

  /// No description provided for @calendarView.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarView;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @eventAlbum.
  ///
  /// In en, this message translates to:
  /// **'Event album'**
  String get eventAlbum;

  /// No description provided for @addMedia.
  ///
  /// In en, this message translates to:
  /// **'Add media'**
  String get addMedia;

  /// No description provided for @uploadMedia.
  ///
  /// In en, this message translates to:
  /// **'Upload photos & videos'**
  String get uploadMedia;

  /// No description provided for @mediaCount.
  ///
  /// In en, this message translates to:
  /// **'{count} photos & videos'**
  String mediaCount(int count);

  /// No description provided for @downloadMedia.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadMedia;

  /// No description provided for @deleteMedia.
  ///
  /// In en, this message translates to:
  /// **'Delete media'**
  String get deleteMedia;

  /// No description provided for @wedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get wedding;

  /// No description provided for @birthdayParty.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthdayParty;

  /// No description provided for @gathering.
  ///
  /// In en, this message translates to:
  /// **'Gathering'**
  String get gathering;

  /// No description provided for @reunion.
  ///
  /// In en, this message translates to:
  /// **'Reunion'**
  String get reunion;

  /// No description provided for @religiousEvent.
  ///
  /// In en, this message translates to:
  /// **'Religious'**
  String get religiousEvent;

  /// No description provided for @otherEvent.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherEvent;

  /// No description provided for @guestsGoing.
  ///
  /// In en, this message translates to:
  /// **'{count} going'**
  String guestsGoing(int count);

  /// No description provided for @eventReminder.
  ///
  /// In en, this message translates to:
  /// **'{event} is coming up'**
  String eventReminder(String event);

  /// No description provided for @eventCreatedNote.
  ///
  /// In en, this message translates to:
  /// **'New family event: {event}'**
  String eventCreatedNote(String event);

  /// No description provided for @eventMediaAdded.
  ///
  /// In en, this message translates to:
  /// **'New photos/videos in {event}'**
  String eventMediaAdded(String event);

  /// No description provided for @notifyEvents.
  ///
  /// In en, this message translates to:
  /// **'Event reminders'**
  String get notifyEvents;

  /// No description provided for @watchVideo.
  ///
  /// In en, this message translates to:
  /// **'Watch video'**
  String get watchVideo;

  /// No description provided for @noMediaYet.
  ///
  /// In en, this message translates to:
  /// **'No photos or videos yet. Add the first ones.'**
  String get noMediaYet;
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
