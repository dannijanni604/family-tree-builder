// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Creador de árbol familiar';

  @override
  String get myFamilies => 'Mi familia';

  @override
  String get newFamily => 'Crear mi familia';

  @override
  String get familyName => 'Nombre de la familia';

  @override
  String get create => 'Crear';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get rename => 'Renombrar';

  @override
  String get members => 'Miembros';

  @override
  String get generations => 'Generaciones';

  @override
  String get tree => 'Árbol';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get searchMembers => 'Buscar miembros';

  @override
  String get addMember => 'Añadir miembro';

  @override
  String get editMember => 'Editar miembro';

  @override
  String get name => 'Nombre';

  @override
  String get gender => 'Género';

  @override
  String get male => 'Masculino';

  @override
  String get female => 'Femenino';

  @override
  String get other => 'Otro';

  @override
  String get birthDate => 'Fecha de nacimiento';

  @override
  String get deathDate => 'Fecha de fallecimiento';

  @override
  String get notes => 'Notas';

  @override
  String get father => 'Padre';

  @override
  String get mother => 'Madre';

  @override
  String get spouse => 'Cónyuge';

  @override
  String get children => 'Hijos';

  @override
  String get siblings => 'Hermanos';

  @override
  String get parents => 'Padres';

  @override
  String get none => 'Ninguno';

  @override
  String get notSet => 'Sin definir';

  @override
  String get clear => 'Borrar';

  @override
  String get language => 'Idioma';

  @override
  String get settings => 'Ajustes';

  @override
  String get theme => 'Tema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get system => 'Sistema';

  @override
  String get apiBaseUrl => 'URL base de la API';

  @override
  String get apiHint => 'Déjalo vacío para el modo local sin conexión';

  @override
  String get offlineMode => 'Modo local sin conexión';

  @override
  String get syncPush => 'Enviar al servidor';

  @override
  String get syncPull => 'Traer del servidor';

  @override
  String get syncSuccess => 'Sincronización completada';

  @override
  String get syncFailed =>
      'La sincronización falló. Revisa la URL y la conexión.';

  @override
  String get exportJson => 'Exportar JSON';

  @override
  String get importJson => 'Importar JSON';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado al portapapeles';

  @override
  String get pasteJsonHere => 'Pega el JSON aquí';

  @override
  String get import => 'Importar';

  @override
  String get invalidJson => 'JSON no válido';

  @override
  String get deleteFamilyTitle => '¿Eliminar familia?';

  @override
  String get deleteMemberTitle => '¿Eliminar miembro?';

  @override
  String deleteConfirm(String name) {
    return '\"$name\" se eliminará permanentemente.';
  }

  @override
  String get noFamilies =>
      'Aún no tienes familia. Crea tu única familia o únete con un código familiar.';

  @override
  String get noMembers => 'Aún no hay miembros. Añade el primero.';

  @override
  String get noResults => 'Sin miembros coincidentes';

  @override
  String get demoFamily => 'Familia de demostración';

  @override
  String get totalMembers => 'Miembros totales';

  @override
  String get totalGenerations => 'Generaciones totales';

  @override
  String get living => 'Vivos';

  @override
  String get deceased => 'Fallecidos';

  @override
  String get born => 'Nacimiento';

  @override
  String get died => 'Fallecimiento';

  @override
  String ageYears(int age) {
    return '$age años';
  }

  @override
  String get unknown => 'Desconocido';

  @override
  String memberCount(int count) {
    return '$count miembros';
  }

  @override
  String generationCount(int count) {
    return '$count generaciones';
  }

  @override
  String get close => 'Cerrar';

  @override
  String get details => 'Detalles';

  @override
  String get oldestMember => 'Miembro de mayor edad';

  @override
  String get youngestMember => 'Miembro más joven';

  @override
  String get importSuccess => 'Importación completada';

  @override
  String get required => 'Este campo es obligatorio';

  @override
  String get apiEmail => 'Correo de la API (opcional)';

  @override
  String get apiPassword => 'Contraseña de la API (opcional)';

  @override
  String get panZoomHint =>
      'Arrastra para moverte, pellizca para acercar. Toca una persona para ver detalles.';

  @override
  String get connectFamily => 'Conectar familia';

  @override
  String get familyCode => 'Código familiar';

  @override
  String get yourFamilyCode => 'Tu código familiar';

  @override
  String get generateCode => 'Generar código';

  @override
  String get regenerateCode => 'Código nuevo';

  @override
  String get shareCodeHint =>
      'Comparte este código con tus familiares. Lo introducen para unirse a esta familia y vincular su perfil.';

  @override
  String get joinFamily => 'Unirse a una familia';

  @override
  String get enterFamilyCode => 'Introduce el código familiar';

  @override
  String get yourName => 'Tu nombre';

  @override
  String get join => 'Unirse';

  @override
  String joinedFamily(String name) {
    return 'Te uniste a $name';
  }

  @override
  String get codeNotFound =>
      'No se encontró una familia con este código en este dispositivo. Revisa el código o configura el servidor en Ajustes para unirte en línea.';

  @override
  String get privacy => 'Privacidad';

  @override
  String get discoverable => 'Visible para encontrar parientes';

  @override
  String get discoverableHint =>
      'Otras familias pueden recibir una sugerencia si comparten un ancestro común. Las personas vivas permanecen ocultas.';

  @override
  String get hideLiving => 'Ocultar personas vivas';

  @override
  String get hideLivingHint =>
      'Los miembros vivos se ocultan de las coincidencias y los espectadores.';

  @override
  String get recommendations => 'Posibles parientes';

  @override
  String get noRecommendations =>
      'Aún no hay posibles parientes. Añade más antepasados o activa la visibilidad.';

  @override
  String get commonAncestor => 'Ancestro común';

  @override
  String get possibleSamePerson => 'Posible misma persona';

  @override
  String matchScore(int score) {
    return '$score% de coincidencia';
  }

  @override
  String generationsUp(int count) {
    return '$count generaciones sobre ti';
  }

  @override
  String get acceptLink => 'Vincular perfiles';

  @override
  String get dismiss => 'Descartar';

  @override
  String get linked => 'Perfiles vinculados';

  @override
  String get relationshipFinder => 'Calculadora de parentesco';

  @override
  String get selectPerson => 'Selecciona persona';

  @override
  String relationshipResult(String result) {
    return 'Parentesco: $result';
  }

  @override
  String get relSelf => 'misma persona';

  @override
  String get relSpouse => 'cónyuge';

  @override
  String get relSibling => 'hermanos';

  @override
  String relAncestor(int count) {
    return 'ancestro ($count generaciones arriba)';
  }

  @override
  String relDescendant(int count) {
    return 'descendiente ($count generaciones abajo)';
  }

  @override
  String relCousin(int degree, int removed) {
    return 'primo (grado $degree, diferencia $removed)';
  }

  @override
  String get relUnrelated => 'sin parentesco conocido';

  @override
  String get selectFamily => 'Selecciona familia';

  @override
  String get onlineRecommendations => 'Sugerencias en línea';

  @override
  String get linkRequests => 'Solicitudes de vinculación';

  @override
  String get accept => 'Aceptar';

  @override
  String get reject => 'Rechazar';

  @override
  String get requestSent => 'Solicitud enviada';

  @override
  String get noRequests => 'Sin solicitudes';

  @override
  String get boundProfile => 'Tu perfil está vinculado a esta familia';

  @override
  String get gedcomHint =>
      'GEDCOM funciona con Ancestry, MyHeritage y FamilySearch.';

  @override
  String get timeline => 'Cronología';

  @override
  String get insights => 'Datos';

  @override
  String get reminders => 'Recordatorios';

  @override
  String get birthday => 'Cumpleaños';

  @override
  String get anniversary => 'Aniversario';

  @override
  String get remembrance => 'Recuerdo';

  @override
  String daysAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return 'en $_temp0';
  }

  @override
  String turningYears(int years) {
    return 'Cumple $years años';
  }

  @override
  String yearsSince(int years) {
    return '$years años';
  }

  @override
  String get places => 'Lugares';

  @override
  String get openMap => 'Abrir mapa';

  @override
  String get photos => 'Fotos';

  @override
  String get photoUrl => 'URL de foto';

  @override
  String get addPhoto => 'Añadir URL de foto';

  @override
  String get lifeEvents => 'Eventos de vida';

  @override
  String get addEvent => 'Añadir evento';

  @override
  String get eventTitle => 'Título del evento';

  @override
  String get memories => 'Recuerdos e historias';

  @override
  String get addMemory => 'Añadir recuerdo';

  @override
  String get memoryTitle => 'Título del recuerdo';

  @override
  String get story => 'Historia';

  @override
  String get birthPlace => 'Lugar de nacimiento';

  @override
  String get deathPlace => 'Lugar de fallecimiento';

  @override
  String get occupation => 'Ocupación';

  @override
  String get marriageDate => 'Fecha de matrimonio';

  @override
  String get place => 'Lugar';

  @override
  String get date => 'Fecha';

  @override
  String get duplicates => 'Posibles duplicados';

  @override
  String get merge => 'Fusionar';

  @override
  String mergeConfirm(String drop, String keep) {
    return '¿Fusionar $drop en $keep? Se moverán fotos, eventos y vínculos.';
  }

  @override
  String get noDuplicates => 'Sin duplicados. Tu árbol está limpio.';

  @override
  String get exportGedcom => 'Exportar GEDCOM';

  @override
  String get importGedcom => 'Importar GEDCOM';

  @override
  String get pasteGedcom => 'Pega el texto GEDCOM';

  @override
  String get printablePoster => 'Póster imprimible (SVG)';

  @override
  String get printablePdf => 'PDF imprimible (base64)';

  @override
  String get averageLifespan => 'Esperanza de vida media';

  @override
  String get longestLived => 'Más longevo';

  @override
  String get mostChildren => 'Más hijos';

  @override
  String get completeness => 'Perfiles completos';

  @override
  String get filterAll => 'Todos';

  @override
  String get filterLiving => 'Vivos';

  @override
  String get filterDeceased => 'Fallecidos';

  @override
  String get filterPhoto => 'Con foto';

  @override
  String get filterMemories => 'Con recuerdos';

  @override
  String get filterRoots => 'Raíces';

  @override
  String get onboardingTitle => 'Bienvenido a tu historia familiar';

  @override
  String get onboardingBody =>
      'Una persona tiene una sola familia. Añade personas, fotos, lugares y recuerdos, incluidos tu bisabuelo y tu bisabuela. Comparte tu código para que los familiares lejanos se unan y vinculen su perfil.';

  @override
  String get gotIt => 'Entendido';

  @override
  String get exploreDemo => 'Explora la familia de ejemplo';

  @override
  String get noReminders => 'Sin cumpleaños próximos.';

  @override
  String get noTimeline => 'Añade fechas para ver la cronología.';

  @override
  String get noPlaces => 'Añade lugares para verlos aquí.';

  @override
  String bornIn(String place) {
    return 'Nació en $place';
  }

  @override
  String memberPhoto(String name) {
    return 'Foto de $name';
  }

  @override
  String get oneFamilyTitle => 'Una persona, una familia';

  @override
  String get oneFamilyBody =>
      'Ya perteneces a esta familia, así que no puedes crear otra ni unirte a otra. Añade más personas aquí: padres, abuelos, bisabuelo y bisabuela, y cada generación anterior.';

  @override
  String get leaveFamily => 'Salir de la familia';

  @override
  String get leaveFamilyTitle => '¿Salir de esta familia?';

  @override
  String leaveFamilyBody(String name) {
    return 'Tu perfil se desvinculará de \"$name\" y este dispositivo dejará de mostrarla. Solo entonces podrás crear una familia diferente o unirte a ella.';
  }

  @override
  String get leave => 'Salir';

  @override
  String get alreadyOneFamily =>
      'Ya perteneces a una familia. Sal de ella primero si quieres crear una diferente o unirte a otra.';

  @override
  String get joinOnlyNoFamily =>
      'Unirse con un código es solo para quien aún no pertenece a una familia.';

  @override
  String get thisIsMe => 'Soy yo';

  @override
  String get unbindProfile => 'Desvincular mi perfil';

  @override
  String get myProfile => 'Mi perfil';

  @override
  String get addFather => 'Añadir padre';

  @override
  String get addMother => 'Añadir madre';

  @override
  String addFatherOf(String name) {
    return 'Añadir padre de $name';
  }

  @override
  String addMotherOf(String name) {
    return 'Añadir madre de $name';
  }

  @override
  String profileBoundTo(String name) {
    return 'Tu perfil: $name';
  }

  @override
  String get importIntoMyFamily =>
      'Las personas importadas se añaden a tu única familia.';

  @override
  String get uploadPhoto => 'Subir foto de perfil';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String get usePhotoUrl => 'Usar URL de foto';

  @override
  String get cropPhoto => 'Recortar foto';

  @override
  String get usePhoto => 'Usar foto';

  @override
  String get dragToPosition =>
      'Arrastra para ubicar y usa el control para ampliar';

  @override
  String get profilePhoto => 'Foto de perfil';

  @override
  String get photoUploadFailed =>
      'No se pudo subir la foto. Se guardó en este dispositivo.';

  @override
  String get parentsChildren => 'De padres a hijos';

  @override
  String get spouseLink => 'Enlace de cónyuges';

  @override
  String generationLabel(int number) {
    return 'Gen $number';
  }

  @override
  String get dashboard => 'Panel';

  @override
  String get familyMap => 'Mapa familiar';

  @override
  String get whereRelativesLive => 'Dónde viven los familiares';

  @override
  String get livingCity => 'Ciudad de residencia';

  @override
  String get livingCountry => 'País de residencia';

  @override
  String get showOnMap => 'Mostrar en el mapa familiar';

  @override
  String get showOnMapHint =>
      'Solo la ciudad, nunca la dirección exacta. Desactivado hasta que lo actives.';

  @override
  String get mapPrivacyNote =>
      'Los marcadores están en el centro de la ciudad. Nunca se guardan ni muestran hogares exactos.';

  @override
  String get noMapLocations =>
      'Aún no hay familiares en el mapa. Añade una ciudad de residencia y activa «Mostrar en el mapa familiar».';

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get recentMembers => 'Miembros de la familia';

  @override
  String get viewMap => 'Ver mapa';

  @override
  String citiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ciudades',
      one: '1 ciudad',
    );
    return '$_temp0';
  }

  @override
  String countriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count países',
      one: '1 país',
    );
    return '$_temp0';
  }

  @override
  String relativesHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count familiares',
      one: '1 familiar',
    );
    return '$_temp0';
  }

  @override
  String hiddenFromMap(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count familiares vivos no mostrados (privacidad o sin ciudad)',
      one: '1 familiar vivo no mostrado (privacidad o sin ciudad)',
    );
    return '$_temp0';
  }

  @override
  String get profileCompleteness => 'Perfiles completos';

  @override
  String livingIn(String place) {
    return 'Vive en $place';
  }

  @override
  String get openTree => 'Abrir árbol';

  @override
  String get noRemindersSoon =>
      'Sin cumpleaños ni aniversarios en los próximos 60 días.';

  @override
  String get today => 'Hoy';

  @override
  String get photoAlbums => 'Álbumes de fotos';

  @override
  String get albumsSubtitle => 'Un familiar sube, todos pueden ver y descargar';

  @override
  String get newAlbum => 'Nuevo álbum';

  @override
  String get albumTitle => 'Título del álbum';

  @override
  String get albumDescription => 'Descripción (opcional)';

  @override
  String get noAlbumsYet =>
      'Aún no hay álbumes. Crea el primer álbum familiar.';

  @override
  String photosCount(int count) {
    return '$count fotos';
  }

  @override
  String get addPhotos => 'Añadir fotos';

  @override
  String get uploadPhotos => 'Subir fotos';

  @override
  String get captionOptional => 'Pie de foto (opcional)';

  @override
  String get downloadPhoto => 'Descargar';

  @override
  String get deletePhoto => 'Eliminar foto';

  @override
  String get deleteAlbum => 'Eliminar álbum';

  @override
  String get editAlbum => 'Editar álbum';

  @override
  String get albumVisibility => 'Quién puede ver este álbum';

  @override
  String get visibilityFamily => 'Toda la familia';

  @override
  String get visibilityEditors => 'Solo editores';

  @override
  String uploadedBy(String name) {
    return 'Subido por $name';
  }

  @override
  String get photoSaved => 'Foto lista para guardar/compartir';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get noNotifications => 'Aún no hay notificaciones';

  @override
  String get markAllRead => 'Marcar todo leído';

  @override
  String birthdayIn(int days) {
    return 'Cumpleaños en $days días';
  }

  @override
  String get birthdayToday => 'Cumpleaños hoy';

  @override
  String anniversaryIn(int days) {
    return 'Aniversario en $days días';
  }

  @override
  String get anniversaryToday => 'Aniversario hoy';

  @override
  String remembranceIn(int days) {
    return 'Conmemoración en $days días';
  }

  @override
  String get remembranceToday => 'Conmemoración hoy';

  @override
  String yearsTogether(int years) {
    return '$years años juntos';
  }

  @override
  String newMemberJoined(String name) {
    return '$name se unió a la familia';
  }

  @override
  String linkRequestReceived(String name) {
    return 'Solicitud de vínculo de $name';
  }

  @override
  String albumPhotoAdded(String album) {
    return 'Foto nueva en $album';
  }

  @override
  String get notificationSettings => 'Ajustes de notificaciones';

  @override
  String get notifyBirthdays => 'Recordatorios de cumpleaños';

  @override
  String get notifyAnniversaries => 'Recordatorios de aniversario';

  @override
  String get notifyRemembrances => 'Recordatorios de conmemoración';

  @override
  String get notifyFamilyActivity => 'Actividad familiar';

  @override
  String remindDaysBefore(int days) {
    return 'Recuérdame $days días antes';
  }

  @override
  String get syncStatus => 'Sincronización';

  @override
  String get syncLocalOnly => 'Guardado en este dispositivo';

  @override
  String syncPending(int count) {
    return '$count cambios esperando sincronización';
  }

  @override
  String get syncSyncing => 'Sincronizando…';

  @override
  String get syncSynced => 'Todo sincronizado';

  @override
  String get syncError => 'Sincronización fallida — se reintentará';

  @override
  String get syncNow => 'Sincronizar ahora';

  @override
  String lastSynced(String time) {
    return 'Última sincronización $time';
  }

  @override
  String get offlineSaved => 'Guardado sin conexión, se sincronizará en línea';

  @override
  String conflictsResolved(int count) {
    return '$count conflictos resueltos (se guardó el cambio más nuevo)';
  }

  @override
  String get familyEvents => 'Eventos familiares';

  @override
  String get eventsSubtitle =>
      'Crea un evento y reúne las fotos y videos de todos en su propio álbum.';

  @override
  String get createEvent => 'Crear evento';

  @override
  String get editFamilyEvent => 'Editar evento';

  @override
  String get deleteFamilyEvent => 'Eliminar evento';

  @override
  String get eventType => 'Tipo de evento';

  @override
  String get eventDate => 'Fecha y hora';

  @override
  String get eventPlace => 'Lugar';

  @override
  String get eventDescription => 'Descripción';

  @override
  String get eventHost => 'Anfitrión';

  @override
  String get inviteWholeFamily => 'Invitar a toda la familia';

  @override
  String get invitedMembers => 'Miembros invitados';

  @override
  String get rsvp => 'Confirmar asistencia';

  @override
  String get going => 'Voy';

  @override
  String get maybeGoing => 'Quizás';

  @override
  String get cantGo => 'No puedo ir';

  @override
  String get noEventsYet =>
      'Aún no hay eventos. Crea el primer evento familiar.';

  @override
  String get upcomingEvents => 'Próximos';

  @override
  String get pastEvents => 'Eventos pasados';

  @override
  String get calendarView => 'Calendario';

  @override
  String get listView => 'Lista';

  @override
  String get eventAlbum => 'Álbum del evento';

  @override
  String get addMedia => 'Añadir multimedia';

  @override
  String get uploadMedia => 'Subir fotos y videos';

  @override
  String mediaCount(int count) {
    return '$count fotos y videos';
  }

  @override
  String get downloadMedia => 'Descargar';

  @override
  String get deleteMedia => 'Eliminar multimedia';

  @override
  String get wedding => 'Boda';

  @override
  String get birthdayParty => 'Cumpleaños';

  @override
  String get gathering => 'Reunión';

  @override
  String get reunion => 'Reencuentro';

  @override
  String get religiousEvent => 'Religioso';

  @override
  String get otherEvent => 'Otro';

  @override
  String guestsGoing(int count) {
    return '$count van';
  }

  @override
  String eventReminder(String event) {
    return '$event se acerca';
  }

  @override
  String eventCreatedNote(String event) {
    return 'Nuevo evento familiar: $event';
  }

  @override
  String eventMediaAdded(String event) {
    return 'Nuevas fotos/videos en $event';
  }

  @override
  String get notifyEvents => 'Recordatorios de eventos';

  @override
  String get watchVideo => 'Ver video';

  @override
  String get noMediaYet => 'Aún no hay fotos ni videos. Añade las primeras.';
}
