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
  String get myFamilies => 'Mis familias';

  @override
  String get newFamily => 'Nueva familia';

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
  String get noFamilies => 'Aún no hay familias. Crea tu primera familia.';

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
      'Aún no hay posibles parientes. Añade otra rama familiar o activa la visibilidad.';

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
    return 'En $count días';
  }

  @override
  String turningYears(int years) {
    return 'Cumple $years';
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
      'Añade personas, fotos, lugares y recuerdos. Comparte tu código para que se unan familiares lejanos.';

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
}
