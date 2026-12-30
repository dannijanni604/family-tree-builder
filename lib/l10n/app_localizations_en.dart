// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Family Tree Builder';

  @override
  String get myFamilies => 'My Families';

  @override
  String get newFamily => 'New Family';

  @override
  String get familyName => 'Family name';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get rename => 'Rename';

  @override
  String get members => 'Members';

  @override
  String get generations => 'Generations';

  @override
  String get tree => 'Tree';

  @override
  String get statistics => 'Statistics';

  @override
  String get searchMembers => 'Search members';

  @override
  String get addMember => 'Add Member';

  @override
  String get editMember => 'Edit Member';

  @override
  String get name => 'Name';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get birthDate => 'Birth date';

  @override
  String get deathDate => 'Death date';

  @override
  String get notes => 'Notes';

  @override
  String get father => 'Father';

  @override
  String get mother => 'Mother';

  @override
  String get spouse => 'Spouse';

  @override
  String get children => 'Children';

  @override
  String get siblings => 'Siblings';

  @override
  String get parents => 'Parents';

  @override
  String get none => 'None';

  @override
  String get notSet => 'Not set';

  @override
  String get clear => 'Clear';

  @override
  String get language => 'Language';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get apiBaseUrl => 'API base URL';

  @override
  String get apiHint => 'Leave empty for offline local mode';

  @override
  String get offlineMode => 'Offline local mode';

  @override
  String get syncPush => 'Push to server';

  @override
  String get syncPull => 'Pull from server';

  @override
  String get syncSuccess => 'Sync completed';

  @override
  String get syncFailed => 'Sync failed. Check the URL and connection.';

  @override
  String get exportJson => 'Export JSON';

  @override
  String get importJson => 'Import JSON';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get pasteJsonHere => 'Paste JSON here';

  @override
  String get import => 'Import';

  @override
  String get invalidJson => 'Invalid JSON';

  @override
  String get deleteFamilyTitle => 'Delete family?';

  @override
  String get deleteMemberTitle => 'Delete member?';

  @override
  String deleteConfirm(String name) {
    return '\"$name\" will be permanently deleted.';
  }

  @override
  String get noFamilies => 'No families yet. Create your first family.';

  @override
  String get noMembers => 'No members yet. Add the first member.';

  @override
  String get noResults => 'No matching members';

  @override
  String get demoFamily => 'Demo Family';

  @override
  String get totalMembers => 'Total members';

  @override
  String get totalGenerations => 'Total generations';

  @override
  String get living => 'Living';

  @override
  String get deceased => 'Deceased';

  @override
  String get born => 'Born';

  @override
  String get died => 'Died';

  @override
  String ageYears(int age) {
    return '$age years old';
  }

  @override
  String get unknown => 'Unknown';

  @override
  String memberCount(int count) {
    return '$count members';
  }

  @override
  String generationCount(int count) {
    return '$count generations';
  }

  @override
  String get close => 'Close';

  @override
  String get details => 'Details';

  @override
  String get oldestMember => 'Oldest member';

  @override
  String get youngestMember => 'Youngest member';

  @override
  String get importSuccess => 'Import completed';

  @override
  String get required => 'This field is required';

  @override
  String get apiEmail => 'API email (optional)';

  @override
  String get apiPassword => 'API password (optional)';

  @override
  String get panZoomHint =>
      'Drag to pan, pinch or scroll to zoom. Tap a person for details.';

  @override
  String get connectFamily => 'Connect Family';

  @override
  String get familyCode => 'Family code';

  @override
  String get yourFamilyCode => 'Your family code';

  @override
  String get generateCode => 'Generate code';

  @override
  String get regenerateCode => 'New code';

  @override
  String get shareCodeHint =>
      'Share this code with relatives. They enter it to join this family and bind their profile.';

  @override
  String get joinFamily => 'Join a family';

  @override
  String get enterFamilyCode => 'Enter family code';

  @override
  String get yourName => 'Your name';

  @override
  String get join => 'Join';

  @override
  String joinedFamily(String name) {
    return 'Joined $name';
  }

  @override
  String get codeNotFound =>
      'No family found with this code on this device. Check the code, or set up the server in Settings to join online.';

  @override
  String get privacy => 'Privacy';

  @override
  String get discoverable => 'Discoverable for relative matching';

  @override
  String get discoverableHint =>
      'Other families can get a suggestion when you share a common ancestor. Living people stay hidden.';

  @override
  String get hideLiving => 'Hide living people';

  @override
  String get hideLivingHint =>
      'Living members are hidden from matching and viewers.';

  @override
  String get recommendations => 'Possible relatives';

  @override
  String get noRecommendations =>
      'No possible relatives found yet. Import or add another family branch, or turn on discoverable.';

  @override
  String get commonAncestor => 'Common ancestor';

  @override
  String get possibleSamePerson => 'Possible same person';

  @override
  String matchScore(int score) {
    return '$score% match';
  }

  @override
  String generationsUp(int count) {
    return '$count generations above you';
  }

  @override
  String get acceptLink => 'Link profiles';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get linked => 'Profiles linked';

  @override
  String get relationshipFinder => 'Relationship finder';

  @override
  String get selectPerson => 'Select person';

  @override
  String relationshipResult(String result) {
    return 'Relationship: $result';
  }

  @override
  String get relSelf => 'same person';

  @override
  String get relSpouse => 'spouse';

  @override
  String get relSibling => 'siblings';

  @override
  String relAncestor(int count) {
    return 'ancestor ($count generations up)';
  }

  @override
  String relDescendant(int count) {
    return 'descendant ($count generations down)';
  }

  @override
  String relCousin(int degree, int removed) {
    return 'cousin (degree $degree, removed $removed)';
  }

  @override
  String get relUnrelated => 'no known relation';

  @override
  String get selectFamily => 'Select family';

  @override
  String get onlineRecommendations => 'Online recommendations';

  @override
  String get linkRequests => 'Link requests';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get requestSent => 'Link request sent';

  @override
  String get noRequests => 'No link requests';

  @override
  String get boundProfile => 'Your profile is bound to this family';

  @override
  String get gedcomHint =>
      'GEDCOM works with Ancestry, MyHeritage and FamilySearch.';

  @override
  String get timeline => 'Timeline';

  @override
  String get insights => 'Insights';

  @override
  String get reminders => 'Upcoming reminders';

  @override
  String get birthday => 'Birthday';

  @override
  String get anniversary => 'Anniversary';

  @override
  String get remembrance => 'Remembrance';

  @override
  String daysAway(int count) {
    return 'In $count days';
  }

  @override
  String turningYears(int years) {
    return 'Turning $years';
  }

  @override
  String yearsSince(int years) {
    return '$years years';
  }

  @override
  String get places => 'Places';

  @override
  String get openMap => 'Open map';

  @override
  String get photos => 'Photos';

  @override
  String get photoUrl => 'Photo URL';

  @override
  String get addPhoto => 'Add photo URL';

  @override
  String get lifeEvents => 'Life events';

  @override
  String get addEvent => 'Add event';

  @override
  String get eventTitle => 'Event title';

  @override
  String get memories => 'Memories & stories';

  @override
  String get addMemory => 'Add memory';

  @override
  String get memoryTitle => 'Memory title';

  @override
  String get story => 'Story';

  @override
  String get birthPlace => 'Birth place';

  @override
  String get deathPlace => 'Death place';

  @override
  String get occupation => 'Occupation';

  @override
  String get marriageDate => 'Marriage date';

  @override
  String get place => 'Place';

  @override
  String get date => 'Date';

  @override
  String get duplicates => 'Possible duplicates';

  @override
  String get merge => 'Merge';

  @override
  String mergeConfirm(String drop, String keep) {
    return 'Merge $drop into $keep? Photos, events and family links move over.';
  }

  @override
  String get noDuplicates => 'No duplicates found. Your tree looks clean.';

  @override
  String get exportGedcom => 'Export GEDCOM';

  @override
  String get importGedcom => 'Import GEDCOM';

  @override
  String get pasteGedcom => 'Paste GEDCOM text here';

  @override
  String get printablePoster => 'Printable poster (SVG)';

  @override
  String get printablePdf => 'Printable PDF (base64)';

  @override
  String get averageLifespan => 'Average lifespan';

  @override
  String get longestLived => 'Longest lived';

  @override
  String get mostChildren => 'Most children';

  @override
  String get completeness => 'Profile completeness';

  @override
  String get filterAll => 'All';

  @override
  String get filterLiving => 'Living';

  @override
  String get filterDeceased => 'Deceased';

  @override
  String get filterPhoto => 'With photo';

  @override
  String get filterMemories => 'With memories';

  @override
  String get filterRoots => 'Roots';

  @override
  String get onboardingTitle => 'Welcome to your family story';

  @override
  String get onboardingBody =>
      'Add people, photos, places and memories. Share your family code so distant relatives can join and bind their profile.';

  @override
  String get gotIt => 'Got it';

  @override
  String get exploreDemo => 'Explore the demo family';

  @override
  String get noReminders => 'No birthdays or anniversaries coming up soon.';

  @override
  String get noTimeline => 'Add dates to see your family timeline.';

  @override
  String get noPlaces => 'Add birth places and event places to see them here.';

  @override
  String bornIn(String place) {
    return 'Born in $place';
  }

  @override
  String memberPhoto(String name) {
    return 'Photo of $name';
  }
}
