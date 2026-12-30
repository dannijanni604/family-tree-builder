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
  String get myFamilies => 'My Family';

  @override
  String get newFamily => 'Create my family';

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
  String get noFamilies =>
      'You have no family yet. Create your one family, or join with a family code.';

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
      'No possible relatives found yet. Add more ancestors, or turn on discoverable.';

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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'in $_temp0';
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
      'One person has one family. Add people, photos, places and memories — including your great-grandfather and great-grandmother. Share your family code so distant relatives can join and bind their profile.';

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

  @override
  String get oneFamilyTitle => 'One person, one family';

  @override
  String get oneFamilyBody =>
      'You already belong to this family, so you cannot create or join another one. Add more people here instead — parents, grandparents, great-grandfather and great-grandmother, and every generation above them.';

  @override
  String get leaveFamily => 'Leave family';

  @override
  String get leaveFamilyTitle => 'Leave this family?';

  @override
  String leaveFamilyBody(String name) {
    return 'You will be unbound from \"$name\" and this device will no longer show it. Only then can you create or join a different family.';
  }

  @override
  String get leave => 'Leave';

  @override
  String get alreadyOneFamily =>
      'You already belong to a family. Leave it first if you want to create or join a different one.';

  @override
  String get joinOnlyNoFamily =>
      'Joining with a code is only for someone who does not belong to a family yet.';

  @override
  String get thisIsMe => 'This is me';

  @override
  String get unbindProfile => 'Unbind my profile';

  @override
  String get myProfile => 'My profile';

  @override
  String get addFather => 'Add father';

  @override
  String get addMother => 'Add mother';

  @override
  String addFatherOf(String name) {
    return 'Add father of $name';
  }

  @override
  String addMotherOf(String name) {
    return 'Add mother of $name';
  }

  @override
  String profileBoundTo(String name) {
    return 'Your profile: $name';
  }

  @override
  String get importIntoMyFamily =>
      'Imported people are added to your one family.';

  @override
  String get uploadPhoto => 'Upload profile photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get usePhotoUrl => 'Use photo URL';

  @override
  String get cropPhoto => 'Crop photo';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get dragToPosition => 'Drag to position, use slider to zoom';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get photoUploadFailed =>
      'Photo could not be uploaded. It was saved on this device.';

  @override
  String get parentsChildren => 'Parents to children';

  @override
  String get spouseLink => 'Spouse link';

  @override
  String generationLabel(int number) {
    return 'Gen $number';
  }

  @override
  String get dashboard => 'Dashboard';

  @override
  String get familyMap => 'Family map';

  @override
  String get whereRelativesLive => 'Where relatives live';

  @override
  String get livingCity => 'Living city';

  @override
  String get livingCountry => 'Living country';

  @override
  String get showOnMap => 'Show on family map';

  @override
  String get showOnMapHint =>
      'City only, never exact address. Off unless you turn it on.';

  @override
  String get mapPrivacyNote =>
      'Pins sit on the city centre. Exact homes are never stored or shown.';

  @override
  String get noMapLocations =>
      'No relatives on the map yet. Add a living city and turn on “Show on family map”.';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get recentMembers => 'Family members';

  @override
  String get viewMap => 'View map';

  @override
  String citiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cities',
      one: '1 city',
    );
    return '$_temp0';
  }

  @override
  String countriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count countries',
      one: '1 country',
    );
    return '$_temp0';
  }

  @override
  String relativesHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count relatives',
      one: '1 relative',
    );
    return '$_temp0';
  }

  @override
  String hiddenFromMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count living relatives not shown (privacy or no city yet)',
      one: '1 living relative not shown (privacy or no city yet)',
    );
    return '$_temp0';
  }

  @override
  String get profileCompleteness => 'Profile completeness';

  @override
  String livingIn(String place) {
    return 'Living in $place';
  }

  @override
  String get openTree => 'Open tree';

  @override
  String get noRemindersSoon =>
      'No birthdays or anniversaries in the next 60 days.';

  @override
  String get today => 'Today';

  @override
  String get photoAlbums => 'Photo albums';

  @override
  String get albumsSubtitle =>
      'One relative uploads, everyone can view and download';

  @override
  String get newAlbum => 'New album';

  @override
  String get albumTitle => 'Album title';

  @override
  String get albumDescription => 'Description (optional)';

  @override
  String get noAlbumsYet => 'No albums yet. Create the first family album.';

  @override
  String photosCount(int count) {
    return '$count photos';
  }

  @override
  String get addPhotos => 'Add photos';

  @override
  String get uploadPhotos => 'Upload photos';

  @override
  String get captionOptional => 'Caption (optional)';

  @override
  String get downloadPhoto => 'Download';

  @override
  String get deletePhoto => 'Delete photo';

  @override
  String get deleteAlbum => 'Delete album';

  @override
  String get editAlbum => 'Edit album';

  @override
  String get albumVisibility => 'Who can see this album';

  @override
  String get visibilityFamily => 'Whole family';

  @override
  String get visibilityEditors => 'Editors only';

  @override
  String uploadedBy(String name) {
    return 'Uploaded by $name';
  }

  @override
  String get photoSaved => 'Photo ready to save/share';

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String birthdayIn(int days) {
    return 'Birthday in $days days';
  }

  @override
  String get birthdayToday => 'Birthday today';

  @override
  String anniversaryIn(int days) {
    return 'Anniversary in $days days';
  }

  @override
  String get anniversaryToday => 'Anniversary today';

  @override
  String remembranceIn(int days) {
    return 'Remembrance in $days days';
  }

  @override
  String get remembranceToday => 'Remembrance today';

  @override
  String yearsTogether(int years) {
    return '$years years together';
  }

  @override
  String newMemberJoined(String name) {
    return '$name joined the family';
  }

  @override
  String linkRequestReceived(String name) {
    return 'Relative link request from $name';
  }

  @override
  String albumPhotoAdded(String album) {
    return 'New photo in $album';
  }

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get notifyBirthdays => 'Birthday reminders';

  @override
  String get notifyAnniversaries => 'Anniversary reminders';

  @override
  String get notifyRemembrances => 'Remembrance reminders';

  @override
  String get notifyFamilyActivity => 'Family activity';

  @override
  String remindDaysBefore(int days) {
    return 'Remind me $days days before';
  }

  @override
  String get syncStatus => 'Sync';

  @override
  String get syncLocalOnly => 'Saved on this device';

  @override
  String syncPending(int count) {
    return '$count changes waiting to sync';
  }

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncSynced => 'All changes synced';

  @override
  String get syncError => 'Sync failed — will retry';

  @override
  String get syncNow => 'Sync now';

  @override
  String lastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get offlineSaved => 'Saved offline, will sync when online';

  @override
  String conflictsResolved(int count) {
    return '$count conflicts resolved (newest change kept)';
  }

  @override
  String get familyEvents => 'Family events';

  @override
  String get eventsSubtitle =>
      'Create an event and collect everyone\'s photos and videos in its own album.';

  @override
  String get createEvent => 'Create event';

  @override
  String get editFamilyEvent => 'Edit event';

  @override
  String get deleteFamilyEvent => 'Delete event';

  @override
  String get eventType => 'Event type';

  @override
  String get eventDate => 'Date & time';

  @override
  String get eventPlace => 'Place';

  @override
  String get eventDescription => 'Description';

  @override
  String get eventHost => 'Host';

  @override
  String get inviteWholeFamily => 'Invite whole family';

  @override
  String get invitedMembers => 'Invited members';

  @override
  String get rsvp => 'RSVP';

  @override
  String get going => 'Going';

  @override
  String get maybeGoing => 'Maybe';

  @override
  String get cantGo => 'Can\'t go';

  @override
  String get noEventsYet => 'No events yet. Create the first family event.';

  @override
  String get upcomingEvents => 'Upcoming';

  @override
  String get pastEvents => 'Past events';

  @override
  String get calendarView => 'Calendar';

  @override
  String get listView => 'List';

  @override
  String get eventAlbum => 'Event album';

  @override
  String get addMedia => 'Add media';

  @override
  String get uploadMedia => 'Upload photos & videos';

  @override
  String mediaCount(int count) {
    return '$count photos & videos';
  }

  @override
  String get downloadMedia => 'Download';

  @override
  String get deleteMedia => 'Delete media';

  @override
  String get wedding => 'Wedding';

  @override
  String get birthdayParty => 'Birthday';

  @override
  String get gathering => 'Gathering';

  @override
  String get reunion => 'Reunion';

  @override
  String get religiousEvent => 'Religious';

  @override
  String get otherEvent => 'Other';

  @override
  String guestsGoing(int count) {
    return '$count going';
  }

  @override
  String eventReminder(String event) {
    return '$event is coming up';
  }

  @override
  String eventCreatedNote(String event) {
    return 'New family event: $event';
  }

  @override
  String eventMediaAdded(String event) {
    return 'New photos/videos in $event';
  }

  @override
  String get notifyEvents => 'Event reminders';

  @override
  String get watchVideo => 'Watch video';

  @override
  String get noMediaYet => 'No photos or videos yet. Add the first ones.';
}
