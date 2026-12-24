// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Tuner';

  @override
  String percent(int count) {
    return '$count%';
  }

  @override
  String hertz(num value) {
    return '$value Hz';
  }

  @override
  String hertz1f(num value) {
    return '$value Hz';
  }

  @override
  String hertzStr(String value) {
    return '$value Hz';
  }

  @override
  String seconds(num value) {
    return '$value s';
  }

  @override
  String get windowingFunction => 'Función de ventana';

  @override
  String get windowHamming => 'Ventana de Hamming';

  @override
  String get windowHann => 'Ventana de Hanna';

  @override
  String get noWindow => 'Sin función de ventana';

  @override
  String get appearance => 'Tema';

  @override
  String get darkAppearance => 'Oscuro';

  @override
  String get lightAppearance => 'Claro';

  @override
  String get systemAppearance => 'Predeterminado del sistema';

  @override
  String get darkAppearanceShort => 'Oscuro';

  @override
  String get lightAppearanceShort => 'Claro';

  @override
  String get systemAppearanceShort => 'Automática';

  @override
  String get settings => 'Ajustes';

  @override
  String get overlap => 'Solapamiento de ventanas';

  @override
  String get windowSize => 'Tamaño de la ventana';

  @override
  String get minimumFrequency => 'Frecuencia mínima: ';

  @override
  String get pitchHistoryDuration => 'Duración del historial de tono';

  @override
  String get pitchHistoryNumFaultyValues => 'Salto a un nuevo tono';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Al acumular $count tonos similares',
      one: 'Respuesta directa al cambio de tono',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Media móvil';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media de los últimos $count tonos',
      one: 'Sin media',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Acerca de';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\nVersión: $version\nLicencia: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Restablecer todos los ajustes';

  @override
  String get resetSettingsPrompt =>
      '¿De verdad quieres restablecer todos los ajustes?';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get autocorrelation => 'Autocorrelación';

  @override
  String get pitchHistory => 'Historial de tono';

  @override
  String get spectrum => 'espectro';

  @override
  String cent(String cents) {
    return '$cents ¢';
  }

  @override
  String centNosign(String cents) {
    return '$cents ¢';
  }

  @override
  String cent1f(String cents) {
    return '$cents ¢';
  }

  @override
  String get keepScreenOn => 'Pantalla siempre encendida';

  @override
  String get displayOnLockScreen => 'Ver en pantalla de bloqueo';

  @override
  String get samples => 'ejemplos';

  @override
  String get scientificMode => 'Modo científico';

  @override
  String get toleranceInCents => 'Tolerancia';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Experto';

  @override
  String get basic => 'Básico';

  @override
  String get others => 'Otros';

  @override
  String get chromatic => 'Cromático';

  @override
  String get guitarEadgbe => 'Guitarra de 6 cuerdas';

  @override
  String get bassEadg => 'Bajo de 4 cuerdas';

  @override
  String get bassBeadg => 'Bajo de 5 cuerdas';

  @override
  String get ukuleleGcea => 'Ukelele';

  @override
  String get cNoteName => 'C';

  @override
  String get dNoteName => 'D';

  @override
  String get eNoteName => 'E';

  @override
  String get fNoteName => 'F';

  @override
  String get gNoteName => 'G';

  @override
  String get aNoteName => 'A';

  @override
  String get bNoteName => 'B';

  @override
  String get bflatNoteName => '-';

  @override
  String get cSolfege => 'Do';

  @override
  String get dSolfege => 'Re';

  @override
  String get eSolfege => 'Mi';

  @override
  String get fSolfege => 'Fa';

  @override
  String get gSolfege => 'Sol';

  @override
  String get aSolfege => 'La';

  @override
  String get bSolfege => 'Si';

  @override
  String get cNoteInternational => 'C';

  @override
  String get dNoteInternational => 'D';

  @override
  String get eNoteInternational => 'E';

  @override
  String get fNoteInternational => 'F';

  @override
  String get gNoteInternational => 'G';

  @override
  String get aNoteInternational => 'A';

  @override
  String get bNoteInternational => 'B';

  @override
  String get notation => 'Notación';

  @override
  String get notationRegional => 'Regional';

  @override
  String get notationRegionalDescription => 'Latina (Do-Re-Mi-…-Si) o Solfeo';

  @override
  String get notationSolfege => 'Solfeo';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'International';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Violín';

  @override
  String get abort => 'Abortar';

  @override
  String get instrumentName => 'Nombre del instrumento';

  @override
  String get addNote => 'Agregar nota';

  @override
  String get deleteNote => 'Borrar nota';

  @override
  String get latelyDetectedNotes => 'Tonos detectados recientemente';

  @override
  String get done => 'Hecho';

  @override
  String get editInstrument => 'Editar el instrumento';

  @override
  String get predefinedItems => 'Por defecto';

  @override
  String get customItem => 'Personalizado';

  @override
  String fileEmpty(String filename) {
    return 'El archivo está vacío: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Archivo erroneo: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos eliminados',
      one: '$count elemento eliminado',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get pickIcon => 'Elegir icono';

  @override
  String copyExtension(String name) {
    return '$name (copiar)';
  }

  @override
  String get failedToArchiveItems => 'Error al guardar los datos en el archivo';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardando $count elementos en \\\"$filename\\\".',
      one: 'Guardando $count elemento en \\\"$filename\\\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'No hay nada para guardar.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cargando $count instrumentos',
      one: 'Cargando $count instrumento',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cargando $count temperamentos',
      one: 'Cargando $count temperamento',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cargando $count afinaciónes con estiramiento',
      one: 'Cargando $count afinación con estiramiento',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Reemplazar la lista actual';

  @override
  String get prependCurrentList => 'Anteponer a la lista actual';

  @override
  String get appendCurrentList => 'Agregar a la lista actual';

  @override
  String get share => 'Compartir elementos';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartiendo $count elementos',
      one: 'Compartiendo $count elemento',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Cargar elementos desde un archivo';

  @override
  String get saveToDisk => 'Guardar elementos en un archivo';

  @override
  String get preferFlat => 'Prefiero ♭ a ♯';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Violonchelo';

  @override
  String get doubleBassEadg => 'Contrabajo';

  @override
  String get equalTemperament12 => 'Temperamento igual';

  @override
  String equalTemperamentX(int divisions) {
    return 'Temperamento igual $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas por octava',
      one: '$count nota por octava',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Afinación pitagórica';

  @override
  String get pythagoreanTuningAbbr => 'Pitagórico';

  @override
  String get pureTuning => 'Entonación correcta';

  @override
  String get pureTuningDesc => 'Escala asimétrica de 5 límites';

  @override
  String get pureTuningAbbr => 'Equilibrado';

  @override
  String get quarterCommaMeanTone => '¼ de coma nota media';

  @override
  String get quarterCommaMeanToneDesc => 'Tercera mayor pura';

  @override
  String get quarterCommaMeanToneAbbr => '¼ de coma nota media';

  @override
  String get thirdCommaMeanTone => '⅓ de coma nota media';

  @override
  String get thirdCommaMeanToneDesc => 'Terceras menores puras';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ coma medio';

  @override
  String get fifthCommaMeanTone => '⅕ coma media';

  @override
  String get fifthCommaMeanToneDesc => 'Semitonos diatónicos puros';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ coma media';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divisiones ¼ coma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'División ⅓ punto';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Otras divisiones ¼ coma';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Septenario';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Una coma sintónica';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc =>
      'Fraccionamiento de la coma sintónica en dos partes iguales';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'divisiones de ¼ de coma sintónica';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Para un pueblo, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Para un pueblo pequeño, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Para una gran ciudad, 1732';

  @override
  String get neidhardt3Abbr => 'Neidhardt 3';

  @override
  String get valotti => 'Vallotti';

  @override
  String get valottiAbbr => 'Vallotti';

  @override
  String get young2 => 'Young 2';

  @override
  String get young2Abbr => 'Young 2';

  @override
  String get referenceFrequency => 'Frecuencia de referencia';

  @override
  String get referenceNote => 'Nota de referencia';

  @override
  String get frequency => 'Frecuencia';

  @override
  String get temperament => 'Temperamento';

  @override
  String get rootNote => 'nota tónica';

  @override
  String get testTuning => 'Ajuste de prueba';

  @override
  String get details => 'Detalles';

  @override
  String pythagoreanComma(int num, int den) {
    return '$num/$den d';
  }

  @override
  String syntonicComma(int num, int den) {
    return '$num/$den d';
  }

  @override
  String schisma(int num, int den) {
    return '$num/$den d';
  }

  @override
  String get plusCorrection => ' + ';

  @override
  String get minusCorrection => ' - ';

  @override
  String get pythagoreanCommaDesc =>
      'pC: Coma Pitagórica, 531441⁄524288\nsC: Coma Sintónica, 81⁄80\nsch: Schisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Círculo de quintas';

  @override
  String get setDefault => 'Restablecer a valores predeterminados';

  @override
  String get acknowledged => 'Admitido';

  @override
  String get blackNightMode => 'Fondo negro en modo oscuro';

  @override
  String get systemColorAccents => 'Color del sistema';

  @override
  String get incorrectTemperament => '¡Temperamento incompatible!';

  @override
  String get keySignatureSharp => 'Armadura: un sostenido más o un bemol menos';

  @override
  String get keySignatureFlat => 'Armadura: un bemol más o un sostenido menos';

  @override
  String get staffClef => 'Clave';

  @override
  String get staffTargetShort => 'Objetivo';

  @override
  String get staffCurrentShort => 'Actual';

  @override
  String get staffDeviationShort => 'Desviación';

  @override
  String get staffClefGrand => 'Piano (sol y fa)';

  @override
  String get staffClefTreble => 'Clave de sol';

  @override
  String get staffClefTenor => 'Tenor (sol octavada)';

  @override
  String get staffClefBass => 'Clave de fa';

  @override
  String get chromaticAsStaff => 'Afinador cromático en pentagrama';

  @override
  String get chromaticAsStaffSummary =>
      'Mostrar la nota objetivo en el pentagrama en lugar de la lista';

  @override
  String get ok => 'Aceptar';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      '¡El nuevo temperamento requiere adaptar la nota de referencia!';

  @override
  String get commaSeparator => ',';

  @override
  String get capture => 'Captura';

  @override
  String captureDuration(int seconds) {
    return 'Duración de la captura: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Deshabilitar la captura';

  @override
  String get saCarnatic => 'Sa';

  @override
  String get ri1Carnatic => 'Ri₁';

  @override
  String get ri2Carnatic => 'Ri₂';

  @override
  String get ga1Carnatic => 'Ga₁';

  @override
  String get ga2Carnatic => 'Ga₂';

  @override
  String get ma1Carnatic => 'Ma₁';

  @override
  String get ma2Carnatic => 'Ma₂';

  @override
  String get paCarnatic => 'Pa';

  @override
  String get dha1Carnatic => 'Dha₁';

  @override
  String get dha2Carnatic => 'Dha₂';

  @override
  String get ni1Carnatic => 'Ni₁';

  @override
  String get ni2Carnatic => 'Ni₂';

  @override
  String get notationCarnatic => 'Carnática';

  @override
  String get notationCarnaticDescription => 'Sa-Ri₁-Ri₂-…-Ni₂';

  @override
  String get saHindustani => 'Sa';

  @override
  String get re1Hindustani => 'Re₁';

  @override
  String get re2Hindustani => 'Re₂';

  @override
  String get ga1Hindustani => 'Ga₁';

  @override
  String get ga2Hindustani => 'Ga₂';

  @override
  String get ma1Hindustani => 'Ma₁';

  @override
  String get ma2Hindustani => 'Ma₂';

  @override
  String get paHindustani => 'Pa';

  @override
  String get dha1Hindustani => 'Dha₁';

  @override
  String get dha2Hindustani => 'Dha₂';

  @override
  String get ni1Hindustani => 'Ni₁';

  @override
  String get ni2Hindustani => 'Ni₂';

  @override
  String get notationHindustani => 'Hindustaní';

  @override
  String get notationHindustaniDescription => 'Sa-Re₁-Re₂-…-Ni₂';

  @override
  String get niByzantine => 'Νη';

  @override
  String get paByzantine => 'Πα';

  @override
  String get vouByzantine => 'Βου';

  @override
  String get ghaByzantine => 'Γα';

  @override
  String get dhiByzantine => 'Δι';

  @override
  String get keByzantine => 'Κε';

  @override
  String get zoByzantine => 'Ζω';

  @override
  String get notationByzantine => 'Bizantina';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Mesotónico extendido ¼ coma';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Terceras mayores puras, 15 notas';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      'Mesotónico extendido de ¼ de coma';

  @override
  String get sensitivity => 'Sensibilidad';

  @override
  String get deleteItems => 'Borrar elementos';

  @override
  String get databaseEmptyShare => 'Sin elementos para compartir.';

  @override
  String get audioRecordPermissionRationale =>
      'Permitir acceso al micrófono para afinar.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'La grabación de audio no es compatible con la configuración actual (error $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'No se puede acceder al micrófono. Otra aplicación podría estar usándolo.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Error al grabar desde el micrófono (error $error). Otra aplicación podría estar usándolo.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Escribiendo archivo de audio: $filename';
  }

  @override
  String get failedWritingWaveFile => 'No se escribió el archivo WAV.';

  @override
  String get instruments => 'Instrumentos';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get delete => 'Borrar';

  @override
  String get temperaments => 'Temperamentos';

  @override
  String get save => 'Guardar';

  @override
  String get temperamentEditor => 'Editar los temperamentos';

  @override
  String get noteNumber => 'Número de notas';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Desplazamiento de octava';

  @override
  String get ratio => 'Proporción';

  @override
  String get temperamentName => 'Nombre del temperamento';

  @override
  String get temperamentAbbreviation => 'Abreviatura';

  @override
  String get temperamentDescription => 'Descripción';

  @override
  String get decreasingValueError => 'El valor debe ser mayor que el anterior.';

  @override
  String get missingNoteName => 'Falta el nombre de la nota.';

  @override
  String get missingValue => 'Falta el valor en cents o la proporción.';

  @override
  String get duplicateNoteName => 'Nombre de nota duplicada.';

  @override
  String get invalidValue => 'Valor no válido.';

  @override
  String maximumValueExceeded(int max) {
    return 'Se superó el valor máximo de $max.';
  }

  @override
  String get edoTemperaments => 'Temperamentos iguales';

  @override
  String get otherTemperaments => 'Otros temperamentos';

  @override
  String get customTemperaments => 'Temperamentos personalizados';

  @override
  String get searchTemperamentsHint =>
      'Buscar temperamentos (ej. 19-EDO, Puro)...';

  @override
  String get notationVietnamese => 'Vietnamita';

  @override
  String get notationVietnameseDescription => 'Hò-Xư-Y-…-Phan';

  @override
  String get cNoteVietnamese => 'Hò';

  @override
  String get dNoteVietnamese => 'Xư';

  @override
  String get eNoteVietnamese => 'Y';

  @override
  String get fNoteVietnamese => 'Xang';

  @override
  String get gNoteVietnamese => 'Xê';

  @override
  String get aNoteVietnamese => 'Công';

  @override
  String get bNoteVietnamese => 'Phan';

  @override
  String get useDefault => 'Usar predeterminado';

  @override
  String get detectFrequency => 'Detectar frecuencia';

  @override
  String get stretch => 'Estiramiento de octava';

  @override
  String get stretchTuning => 'Afinación con estiramiento de octavas';

  @override
  String get noStretchTuning => 'Sin afinación estirada';

  @override
  String get stretchTuningOff => 'Afinación estirada: desactivada.';

  @override
  String get railsback => 'Curva de Railsback';

  @override
  String get railsbackDescription => 'Datos de Railsback (media)';

  @override
  String get name => 'Nombre';

  @override
  String get description => 'Descripción';

  @override
  String get stretchTuningEditor => 'Editar afinación estirada';

  @override
  String get stretchTuningInfo => 'Información sobre afinación estirada';

  @override
  String get stretchedFrequency => 'Frecuencia estirada';

  @override
  String get inputIsNoNumber => 'Entrada no válida: no es un número.';

  @override
  String get valueMustBeLargerZero => 'El valor debe ser > 0.';

  @override
  String get centSymbol => '¢';

  @override
  String cent2f(String cents) {
    return '$cents ¢';
  }

  @override
  String hertz2f(num value) {
    return '$value Hz';
  }

  @override
  String stretchedFrequenciesMustBeStrictlyIncreasing(
    String prev,
    String current,
  ) {
    return 'Las frecuencias estiradas deben aumentar (anterior: $prev Hz,actual: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Científica';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Notación de Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numerada';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Representación de octavas';

  @override
  String get language => 'Idioma';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Del sistema';

  @override
  String get french => 'Français';

  @override
  String get hungarian => 'Magyar';

  @override
  String get polish => 'Polski';

  @override
  String get ukrainian => 'Українська';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get romanian => 'Română';

  @override
  String get advancedAcousticDsp => 'DSP acústico avanzado';

  @override
  String get pitchAlgorithm => 'Motor de detección de tono';

  @override
  String get pitchAlgorithmSummary =>
      'Seleccionar algoritmo principal de seguimiento de frecuencia (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorrelación + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algoritmo base que combina autocorrelación temporal y vocoder de fase FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Usa interpolación FFT compleja de 3 bins para evitar saltos de fase en notas agudas.';

  @override
  String get pitchAlgoMpm => 'MPM (Método de McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Función de diferencia cuadrática normalizada (NSDF) que evita errores de octava.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Emparejamiento armónico bidireccional con compensación de inarmonicidad.';

  @override
  String get pitchAlgoPyin => 'pYIN (Seguimiento probabilístico continuo)';

  @override
  String get pitchAlgoPyinDescription =>
      'Seguimiento probabilístico multicandidato con suavizado de continuidad temporal.';

  @override
  String get octaveJumpGate => 'Puerta anti-salto de octava';

  @override
  String get octaveJumpGateSummary =>
      'Suprime los saltos transitorios de octava en el ataque.';

  @override
  String get medianFilter => 'Filtro mediano anti-fluctuación';

  @override
  String get medianFilterSummary =>
      'Aplica un filtro mediano ponderado de 3 puntos antes de la media móvil.';

  @override
  String get acousticWeighting => 'Ponderación acústica';

  @override
  String get acousticWeightingSummary =>
      'Aplica ponderación A para atenuar zumbidos de 50/60 Hz y ruido ambiental.';

  @override
  String get acousticWeightingNone => 'Plana (Sin ponderación)';

  @override
  String get acousticWeightingNoneDescription =>
      'Respuesta de frecuencia lineal sin filtrado.';

  @override
  String get acousticWeightingA => 'Ponderación A (Oído humano)';

  @override
  String get acousticWeightingADescription =>
      'Curva IEC 61672 A; atenúa zumbidos de baja frecuencia y ruido ambiental (Recomendado).';

  @override
  String get acousticWeightingC => 'Ponderación C (Alto volumen)';

  @override
  String get acousticWeightingCDescription =>
      'Curva de ponderación C estándar para niveles altos de presión sonora.';

  @override
  String get instrumentTuner => 'Afinador de instrumentos';

  @override
  String get scientificTuner => 'Afinador científico';

  @override
  String get selectInstrument => 'Seleccionar instrumento';

  @override
  String get referencePitchDialogTitle => 'Frecuencia de referencia La4 (Hz)';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get retry => 'Reintentar';

  @override
  String get dismiss => 'Cerrar';

  @override
  String get resetTo440hz => 'Restablecer 440 Hz';

  @override
  String get exportWav => 'Exportar WAV';

  @override
  String recordingExported(String filename) {
    return 'Grabación exportada: $filename';
  }

  @override
  String get noRecordingData => 'No hay datos de grabación para exportar';

  @override
  String exportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String get restoreAutoDetection => 'Restaurar detección automática';

  @override
  String lockedString(String note) {
    return 'Cuerda bloqueada: $note';
  }

  @override
  String get italian => 'Italiano';

  @override
  String get russian => 'Русский';

  @override
  String get japanese => '日本語';

  @override
  String get portuguese => 'Português';

  @override
  String get czech => 'Čeština';

  @override
  String get swedish => 'Svenska';

  @override
  String get spanish => 'Español';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get keepScreenOnDesc =>
      'Evita que la pantalla se apague mientras afina';

  @override
  String get toleranceDesc => 'Umbral para el indicador verde de precisión';

  @override
  String get preferFlatDesc =>
      'Mostrar alteraciones como bemoles (♭) en lugar de sostenidos';

  @override
  String get chromaticAsStaffDesc =>
      'Mostrar pentagrama musical en modo cromático';

  @override
  String get sensitivityDesc =>
      'Umbral de ganancia de entrada para la detección';

  @override
  String get octaveJumpGateDesc =>
      'Elimina duplicaciones armónicas transitorias en el ataque';

  @override
  String get medianFilterDesc => 'Filtra picos anómalos de un solo fotograma';

  @override
  String get scientificModeDesc =>
      'Habilitar vistas de espectro FFT y autocorrelación';

  @override
  String get numMovingAverageDesc =>
      'Muestras para el búfer de suavizado de media móvil';

  @override
  String get windowSizeDesc => 'Longitud del búfer de análisis en muestras';

  @override
  String get pitchSearchFloor => 'Límite inferior de búsqueda';

  @override
  String get overlapDesc =>
      'Solapamiento consecutivo entre ventanas de análisis';

  @override
  String get pitchHistoryDurationDesc =>
      'Ventana temporal mostrada en el gráfico de historial';

  @override
  String get jumpToNewPitchDirect => 'Saltar directamente al nuevo tono';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Después de $count resultados concordantes';
  }

  @override
  String get audioCaptureDesc =>
      'Capacidad del búfer WAV (0 s desactiva la exportación)';

  @override
  String get audioCaptureDisabled => 'Desactivado';

  @override
  String get displayOnLockScreenDesc =>
      'Permite usar el afinador con la pantalla bloqueada';

  @override
  String get resetAllSettingsDesc =>
      'Restaurar parámetros predeterminados de fábrica';

  @override
  String get aboutTunerDesc => 'Versión y especificaciones técnicas';

  @override
  String get resetSettingsConfirmTitle => 'Restablecer ajustes';

  @override
  String get resetSettingsConfirmMessage =>
      '¿Seguro que deseas restaurar todos los ajustes a los valores predeterminados? Esto no se puede deshacer.';

  @override
  String get algorithmMpmDesc =>
      'Alta precisión y supresión robusta de saltos de octava.';

  @override
  String get algorithmTwmDesc =>
      'Emparejamiento espectral armónico para armónicos complejos.';

  @override
  String get algorithmClassicDesc =>
      'Autocorrelación FFT con ajuste parabólico de picos.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolación de phase vocoder compleja de 3 bins.';

  @override
  String get algorithmPyinDesc =>
      'Seguimiento probabilístico Viterbi entre tramas.';

  @override
  String get weightingNone => 'Ninguna (Plana)';

  @override
  String get weightingNoneDesc =>
      'Espectro de frecuencia lineal sin ponderación.';

  @override
  String get windowingTophatDesc =>
      'Sin atenuación de ventana (máxima resolución frecuencial).';

  @override
  String get windowingHammingDesc =>
      'Supresión moderada de lóbulos laterales (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Ventana cos² suave con fuerte atenuación lateral.';

  @override
  String get pureBlackOled => 'Negro puro (OLED)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get actions => 'Acciones';

  @override
  String get searchStretchTuningsHint => 'Buscar afinaciones estiradas...';

  @override
  String get deleteStretchTuning => 'Eliminar afinación estirada';

  @override
  String deleteStretchTuningConfirm(String name) {
    return '¿Seguro que deseas eliminar «$name»?';
  }

  @override
  String get newStretchTuning => 'Nueva afinación estirada';

  @override
  String get noStretchPointsDefined =>
      'No hay puntos definidos.\nToca + para añadir uno.';

  @override
  String get editStretchPoint => 'Editar punto';

  @override
  String get addStretchPoint => 'Añadir punto';

  @override
  String get frequencyHz => 'Frecuencia (Hz)';

  @override
  String get stretchCents => 'Estiramiento (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Debe ser > anterior';

  @override
  String get createNewStretchTuning => 'Crear afinación estirada';

  @override
  String get predefinedSection => 'PREDEFINIDOS';

  @override
  String get customSection => 'PERSONALIZADOS';

  @override
  String get searchInstruments => 'Buscar instrumentos...';

  @override
  String get customInstruments => 'Instrumentos personalizados';

  @override
  String get predefinedInstruments => 'Instrumentos predefinidos';

  @override
  String get newInstrument => 'Nuevo instrumento';

  @override
  String get deleteInstrument => 'Eliminar instrumento';

  @override
  String deleteInstrumentConfirm(String name) {
    return '¿Seguro que deseas eliminar «$name»?';
  }

  @override
  String get instrumentNameEmpty =>
      'El nombre del instrumento no puede estar vacío';

  @override
  String get addString => 'Añadir cuerda';

  @override
  String get deleteString => 'Eliminar cuerda';

  @override
  String get selectIcon => 'Elegir icono';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get guitarDropD => 'Guitarra de 6 cuerdas (Drop D)';

  @override
  String get guitarDadgad => 'Guitarra de 6 cuerdas (DADGAD)';

  @override
  String get guitarOpenD => 'Guitarra de 6 cuerdas (Open D)';

  @override
  String get guitarOpenG => 'Guitarra de 6 cuerdas (Open G)';

  @override
  String get banjo => 'Banjo de 5 cuerdas';

  @override
  String get mandolin => 'Mandolina';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'Interfaz y apariencia';

  @override
  String get waveformStrokeWidth => 'Grosor de línea de forma de onda';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Grosor del trazo de la trayectoria: $width px';
  }

  @override
  String get aboutApp => 'Acerca de';

  @override
  String get aboutAppSummary =>
      'Versión, repositorio, licencia y avisos de terceros';

  @override
  String get appDescription =>
      'Afinador cromático multiplataforma de alta precisión con algoritmos DSP acústicos y temperamentos históricos.';

  @override
  String get version => 'Versión';

  @override
  String get sourceCode => 'Repositorio de código fuente';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licencia';

  @override
  String get licenseGpl => 'Licencia Pública General de GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Licencia Pública General de GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Licencias de terceros';

  @override
  String get thirdPartyLicensesSummary =>
      'Licencias de software libre y avisos de copyright';

  @override
  String get viewDetails => 'Ver detalles';

  @override
  String get notationSettings => 'Sistema de notación';

  @override
  String get notationSettingsSummary =>
      'Convenciones de nombres de notas y estilos de octava';

  @override
  String get octaveNotation => 'Notación de octava';

  @override
  String get notationStandard => 'Estándar (Regional)';

  @override
  String get notationStandardDesc =>
      'Nombres regionales (C, D, E, F, G, A, B/H según idioma)';

  @override
  String get notationInternationalDesc =>
      'Nombres latinos internacionales con B (nunca H)';

  @override
  String get notationSolfegeDesc =>
      'Sílabas de Do fijo (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Notación Swara carnática clásica (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Notación Swara indostánica con variantes Komal y Tivra';

  @override
  String get notationByzantineDesc =>
      'Nombres litúrgicos bizantinos (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Nombres vietnamitas tradicionales ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Científica (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Notación científica acústica con índice de octava entero';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Notación clásica de Helmholtz con primas y subíndices';

  @override
  String get mpmParams => 'Parámetros del algoritmo MPM';

  @override
  String get mpmCutoffClarity => 'Claridad mínima';

  @override
  String get mpmCutoffClaritySummary =>
      'Umbral de diferencia cuadrática normalizada para periodicidad';

  @override
  String get mpmPeakThresholdRatio => 'Relación de umbral de pico';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Fracción del pico máximo para aceptar subarmónicos';

  @override
  String get twmParams => 'Parámetros del algoritmo TWM';

  @override
  String get twmMaxHarmonics => 'Armónicos máx. evaluados';

  @override
  String get twmMaxHarmonicsSummary =>
      'Número de picos armónicos comparados con la fundamental';

  @override
  String get twmInharmonicity => 'Inarmonicidad de cuerda (B)';

  @override
  String get twmInharmonicitySummary =>
      'Coeficiente de dispersión de cuerdas rígidas para pianos y clavecines';

  @override
  String get twmMaxMismatchError => 'Umbral máx. de error de desajuste';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Umbral de rechazo para patrones espectrales discordantes';

  @override
  String get staffDisplaySettings => 'Opciones de visualización del pentagrama';

  @override
  String get showStaffTargetNote => 'Mostrar nota objetivo en el pentagrama';

  @override
  String get showStaffTargetNoteSummary =>
      'Mostrar la nota de referencia en el pentagrama clásico';

  @override
  String get showStaffCurrentNote => 'Mostrar tono actual en el pentagrama';

  @override
  String get showStaffCurrentNoteSummary =>
      'Mostrar la afinación medida en tiempo real en el pentagrama';

  @override
  String get information => 'Información';

  @override
  String get importAndAnalyzeAudio => 'Importar y analizar audio';

  @override
  String get importAudioTitle => 'Importar audio para análisis';

  @override
  String get selectAudioSourcePrompt =>
      'Selecciona una fuente de audio para analizar sin conexión:';

  @override
  String get chooseAudioFileTitle =>
      'Elegir archivo de audio del dispositivo...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Decodificando y analizando audio...';

  @override
  String get audioDecodingNoticeTitle => 'Aviso de decodificación de audio';

  @override
  String failedToLoadAudio(String error) {
    return 'Error al cargar el audio: $error\n\nFormatos compatibles: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Instantánea WAV guardada: $target ($bytes bytes)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Aún no hay audio capturado para exportar';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Error al guardar la instantánea WAV: $error';
  }

  @override
  String get audioPitchAnalysis => 'Análisis de tono de audio';

  @override
  String get reanalyzeAudio => 'Volver a analizar audio';

  @override
  String get analyze => 'Analizar';

  @override
  String get changeAlgorithmWeighting => 'Cambiar algoritmo / ponderación';

  @override
  String get openAnotherAudioFile => 'Abrir otro archivo de audio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Error al reanalizar el audio: $error';
  }

  @override
  String get playAction => 'Reproducir';

  @override
  String get pauseAction => 'Pausa';

  @override
  String get muteAction => 'Silenciar';

  @override
  String get unmuteAction => 'Activar sonido';

  @override
  String framesCount(int count) {
    return '$count tramas';
  }

  @override
  String samplesCount(int count) {
    return '$count muestras';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Escala: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner =>
      'Afinador acústico de alta precisión';

  @override
  String get scaleIntervals => 'Intervalos de la escala';

  @override
  String get noteColumn => 'Nota';

  @override
  String get centsColumn => 'Cents';

  @override
  String get ratioColumn => 'Razón';

  @override
  String get centsOffsetColumn => 'Desviación (cents)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervalos de grados (Cents)';

  @override
  String get harmonicFrequencyRatios => 'Razones de frecuencia armónicas';

  @override
  String get commaLegend =>
      'PC = Coma pitagórica (531441/524288), SC = Coma sintónica (81/80), S = Cisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Tónica: $root';
  }

  @override
  String get fifthColumn => 'Quinta';

  @override
  String get modificationColumn => 'Modificación';

  @override
  String get offsetColumn => 'Desviación';

  @override
  String fifthIndex(int index) {
    return 'Quinta $index';
  }

  @override
  String get closingGap => 'Brecha de cierre';

  @override
  String get closingFifthFC => 'F – C (cierre)';

  @override
  String get importScl => 'Importar .scl';

  @override
  String get exportScl => 'Exportar .scl';

  @override
  String get exportSclTitle => 'Exportar Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nuevo temperamento personalizado';

  @override
  String get invalidSclFile => 'Archivo Scala (.scl) no válido.';

  @override
  String failedToImportScl(String error) {
    return 'Error al importar .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Error al exportar .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return '¿Eliminar el temperamento personalizado «$name»?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count pasos por octava';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Debe ser > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Editar nombre de nota #$index';
  }

  @override
  String get noteNameLabel => 'Nombre de nota';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Introduce el número de pasos por octava ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Introduce un número';

  @override
  String get invalidInteger => 'Entero no válido';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Debe estar entre $min y $max';
  }

  @override
  String get invalidStretchTuningFile =>
      'Archivo de afinación estirada no válido.';

  @override
  String importedStretchName(int index) {
    return 'Estirada importada $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Error al importar afinaciones estiradas: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Error al exportar afinaciones estiradas: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exportar afinaciones estiradas personalizadas';

  @override
  String get importStretchTunings => 'Importar afinaciones estiradas';

  @override
  String get frequencyRequired => 'La frecuencia es obligatoria';

  @override
  String get mustBePositiveNumber => 'Debe ser un número positivo';

  @override
  String get mustBeMax50000Hz => 'Debe ser <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'La frecuencia ya existe';

  @override
  String get stretchRequired => 'El estiramiento es obligatorio';

  @override
  String get mustBeValidNumber => 'Debe ser un número válido';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Debe estar entre -1200 y +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Octava $octave';
  }

  @override
  String get standardPresets => 'Preajustes estándar';

  @override
  String get preset440Concert => '440 Hz (Concierto)';

  @override
  String get preset442Symphony => '442 Hz (Sinfónica)';

  @override
  String get preset415Baroque => '415 Hz (Barroco)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Formato numérico no válido';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'La frecuencia debe ser mayor que cero';

  @override
  String get invalidInstrumentFile => 'Archivo de instrumento no válido.';

  @override
  String failedToImportInstruments(String error) {
    return 'Error al importar instrumentos: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Error al exportar instrumentos: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportar instrumentos personalizados';

  @override
  String get importInstruments => 'Importar instrumentos';

  @override
  String get allSemitonesChromatic => 'Todos los semitonos (Cromático)';

  @override
  String get customInstrumentDefaultName => 'Instrumento personalizado';

  @override
  String stringsPreviewCount(int count) {
    return 'Vista previa de cuerdas ($count cuerdas)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Tono de cuerda $index: $note';
  }

  @override
  String get accidentalLabel => 'Alteración: ';

  @override
  String get naturalAccidental => 'Becuadro (♮)';

  @override
  String get sharpAccidental => 'Sostenido (♯)';

  @override
  String get flatAccidental => 'Bemol (♭)';

  @override
  String get octaveLabel => 'Octava: ';

  @override
  String get selectClef => 'Seleccionar clave';

  @override
  String get microphoneSilentMuted =>
      'Entrada de micrófono en silencio (revisa el interruptor de silencio).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Permiso de micrófono denegado permanentemente. Abre Ajustes para conceder acceso.';

  @override
  String get temperamentEditorTitle => 'Editor de temperamentos';

  @override
  String get numberOfNotesTitle => 'Número de notas';

  @override
  String get deleteLabel => 'Eliminar';

  @override
  String get editLabel => 'Editar';

  @override
  String get oscilloscope => 'Osciloscopio';

  @override
  String get shareFile => 'Compartir';

  @override
  String failedToShare(String error) {
    return 'Error al compartir: $error';
  }

  @override
  String get showQuickSettingsBar => 'Mostrar barra inferior';

  @override
  String get showQuickSettingsBarDesc =>
      'Mostrar accesos directos de tono de referencia, temperamento, alteraciones y afinación estirada abajo';

  @override
  String get scientificSections => 'Secciones del afinador científico';

  @override
  String get scientificSectionsDesc =>
      'Activar o reordenar los paneles del afinador científico';

  @override
  String get scientificSectionSpectrum => 'Espectro de frecuencias (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrelación / Osciloscopio';

  @override
  String get scientificSectionPitchHistory => 'Historial de tono';

  @override
  String get scientificSectionNoteStaff => 'Pentagrama';

  @override
  String get microphoneAccessTitle => 'Acceso al micrófono';

  @override
  String get insufficientAudioForPitch =>
      'No hay suficientes muestras de audio para analizar el tono.';

  @override
  String get playbackUnavailable =>
      'La reproducción no está disponible. Aún puedes consultar el análisis.';

  @override
  String get scrollStringsToCenter => 'Centrar las cuerdas';

  @override
  String get scrollToNextMatchingString =>
      'Ir a la siguiente cuerda coincidente';

  @override
  String get pitchHistoryNoteSpacing => 'Espaciado del gráfico de tono';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Ajustar el espaciado vertical entre notas en el gráfico de tono';

  @override
  String get pitchHistoryExponentialScale =>
      'Escala de tono real (exponencial)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Usar eje de frecuencia lineal para que el espaciado crezca exponencialmente';

  @override
  String get metroAppName => 'Metrónomo';

  @override
  String get metroSpeed => 'Velocidad';

  @override
  String get metroBeatNote => 'Nota de tiempo';

  @override
  String get metroSixteenth => 'Semicorchea';

  @override
  String get metroEighth => 'Corchea';

  @override
  String get metroQuarter => 'Negra';

  @override
  String get metroBeatsPerMinute => 'Latidos por minuto (Bpm)';

  @override
  String get metroSound => 'Sonido';

  @override
  String get metroNoteValue => 'Valor de la nota';

  @override
  String get metroRhythm => 'Ritmo';

  @override
  String get metroSpeedIncrement => 'Aumento de velocidad';

  @override
  String get metroSpeedLimits => 'Limites de velocidad';

  @override
  String get metroMinimumSpeed => 'Velocidad mínima';

  @override
  String get metroMaximumSpeed => 'Velocidad máxima';

  @override
  String get metroSpeedChangingSensitivity =>
      'Sensibilidad al cambio de velocidad';

  @override
  String get metroTapIn => 'Toque';

  @override
  String get metroAlternate => 'Suplente';

  @override
  String get metroBounce => 'Rebote';

  @override
  String get metroBlink => 'Parpadeo';

  @override
  String get metroTickVisualization => 'Visualización de ticks';

  @override
  String get metroMinimize => 'Minimizar';

  @override
  String get metroMaximize => 'Maximizar';

  @override
  String get metroOff => 'Off';

  @override
  String metroLineN(int count) {
    return 'Línea $count';
  }

  @override
  String get metroAddNoteline => 'Agregar nueva línea';

  @override
  String metroNSelected(int count) {
    return '$count seleccionado';
  }

  @override
  String get metroReset => 'Restablecer';

  @override
  String get metroVolume => 'Volumen';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Volumen, $percent %';
  }

  @override
  String get metroMoveLeft => 'Mover a la izquierda';

  @override
  String get metroMoveRight => 'Mover a la derecha';

  @override
  String get metroMoveDown => 'Mover abajo';

  @override
  String get metroMoveUp => 'Mover arriba';

  @override
  String get metroBaseDrum => 'Base';

  @override
  String get metroSnare => 'caja o tarola';

  @override
  String get metroSticks => 'Baquetas';

  @override
  String get metroWoodblock => 'Caja china';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Charlestón';

  @override
  String get metroNoteRest => 'Silencio';

  @override
  String get metroPlaybackError =>
      'No se pudo reproducir el metrónomo. Inténtalo de nuevo.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos por cm',
      one: '$count paso por cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Seleccionar la línea o quitar la selección';

  @override
  String get metroSaveError =>
      'No se pudieron guardar los ajustes del metrónomo.';

  @override
  String get metroTuning => 'Afinación';

  @override
  String get metroAddEffect => 'Agregar efecto';

  @override
  String get metroRandomMute => 'Mute aleatorio';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Mute aleatorio, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probabilidad de mute: $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notas siempre en mute';

  @override
  String get metroNoNotesMuted => 'Notas nunca en mute';

  @override
  String get metroStartAtNthCycle => 'Iniciar en ciclo';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Iniciar en ciclo: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Valor debe ser mayor que cero.';

  @override
  String get metroModifyBpm => 'Modificar bpm';

  @override
  String get metroChangeBy => 'Cambiar en';

  @override
  String get metroEvery => 'Cada';

  @override
  String get metroCycles => 'ciclos';

  @override
  String get metroStopAt => 'Detener en';

  @override
  String get metroStopPlaybackAtLimit =>
      'Detener la reproducción al llegar al límite';

  @override
  String get metroPlaybackStopsAtLimit =>
      'La reproducción se detendrá al llegar al límite';

  @override
  String get metroLimitReached => 'Límite alcanzado';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Detener en $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm cada $count ciclos',
      one: '$delta bpm cada ciclo',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'El cambio ($delta bpm) no es múltiplo del incremento configurado ($step bpm). Se redondeará el tempo.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'El límite ($limit bpm) está fuera del intervalo configurado ($minimum–$maximum bpm) y no se puede alcanzar.';
  }

  @override
  String get metroStopPlayback => 'Detener la reproducción';

  @override
  String get metroCyclesUntilStop => 'Ciclos hasta detener';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Ciclos hasta detener: $count';
  }

  @override
  String get metroTapAutoStart => 'Inicio automático';

  @override
  String get metroPlayAfterTaps => 'Número de toques para empezar';

  @override
  String metroTapCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count) toques',
      one: '(1) toque',
    );
    return '$_temp0';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reproducir tras $count toques',
      one: 'Reproducir tras 1 toque',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count) toques para mayor precisión',
      one: '(1) toque para mayor precisión',
    );
    return '$_temp0';
  }

  @override
  String get metroStopwatch => 'Cronómetro';

  @override
  String get metroTakeTime => 'Cronometrar';

  @override
  String get metroCountBars => 'Contar compases';

  @override
  String get metroCountBeats => 'Contar pulsos';

  @override
  String metroTimeInterval(String seconds) {
    return 'Intervalo de tiempo: $seconds s';
  }

  @override
  String get metroSecondsWord => 'segundos';

  @override
  String get metroBars => 'compases';

  @override
  String get metroBeats => 'pulsos';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Escena';

  @override
  String get metroScenes => 'Escenas';

  @override
  String get metroSceneName => 'Nombre de la escena';

  @override
  String get metroSaveScene => 'Guardar escena';

  @override
  String get metroSaveAs => 'Guardar como…';

  @override
  String get metroEditScene => 'Editar escena';

  @override
  String get metroCopyScene => 'Copiar escena';

  @override
  String get metroNewScene => 'Nueva';

  @override
  String get metroNoScenes => 'Actualmente no hay escenas guardadas.';

  @override
  String get metroCompactView => 'Vista compacta';

  @override
  String get metroDetailedView => 'Vista detallada';

  @override
  String get metroFollowTheme => 'Sigue el tema principal';

  @override
  String get metroPreviousScene => 'Escena anterior';

  @override
  String get metroNextScene => 'Escena siguiente';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se han cargado $count escenas.',
      one: 'Se ha cargado 1 escena.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Compartir elementos';

  @override
  String get metroExportScenes => 'Guardar elementos en un archivo';

  @override
  String get metroImportScenes => 'Cargar elementos desde un archivo';

  @override
  String get metroNoScenesToSave => 'No hay nada para guardar.';

  @override
  String get metroNoScenesToShare => 'Sin elementos para compartir.';

  @override
  String get metroSceneWriteFailed =>
      'Error al guardar los datos en el archivo';

  @override
  String get metroSounds => 'Sonidos';

  @override
  String get metroPercussion => 'Percusión';

  @override
  String get metroSineWaves => 'Ondas sinusoidales';

  @override
  String get metroSoundEditor => 'Editor de sonido';

  @override
  String get metroChooseSound => 'Elige un sonido';

  @override
  String get metroOpenFile => 'Abrir archivo';

  @override
  String get metroBuiltInSound => 'Seleccionar sonido incorporado';

  @override
  String get metroBankName => 'Nombre de la biblioteca de sonidos';

  @override
  String get metroCopyNoun => 'Copia';

  @override
  String get metroSine => 'Onda sinusoidal';

  @override
  String get metroDuration => 'Duración';

  @override
  String get metroSoundLoading => 'Cargando …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Reducido a $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importado $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Error al cargar el archivo.';

  @override
  String get metroVibrationDuration => 'Duración de la vibración';

  @override
  String get metroAudition => 'Escuchar sonido';

  @override
  String get metroCreateBank => 'Crear biblioteca de sonidos';

  @override
  String get metroVisualization => 'Visualización';

  @override
  String get metroDelayVisualEffects => 'Retardo de los efectos visuales';

  @override
  String get metroSpeedSelection => 'Selección de velocidad';

  @override
  String get metroVibration => 'Vibración';

  @override
  String get metroVibratingNotes => 'Vibrar con las notas';

  @override
  String get metroVibrationStrength => 'Intensidad de la vibración';

  @override
  String get metroVibrationDelay => 'Retardo de la vibración';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Frecuencia de muestreo';

  @override
  String get metroQueue => 'Cola de audio';

  @override
  String get metroTranslations => 'Traducciones';

  @override
  String get metroAudioApi => 'API de audio';
}
