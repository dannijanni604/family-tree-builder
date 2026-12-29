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
}
