// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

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
  String get windowingFunction => 'Fensterfunktion';

  @override
  String get windowHamming => 'Hamming Fenster';

  @override
  String get windowHann => 'Hann Fenster';

  @override
  String get noWindow => 'Keine Fensterfunktion';

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get darkAppearance => 'Dunkles Erscheinungsbild';

  @override
  String get lightAppearance => 'Helles Erscheinungsbild';

  @override
  String get systemAppearance => 'Erscheinungsbild folgt Systemeinstellungen';

  @override
  String get darkAppearanceShort => 'Dunkel';

  @override
  String get lightAppearanceShort => 'Hell';

  @override
  String get systemAppearanceShort => 'Automatisch';

  @override
  String get settings => 'Einstellungen';

  @override
  String get overlap => 'Fensterüberlappung';

  @override
  String get windowSize => 'Fensterweite';

  @override
  String get minimumFrequency => 'Minimale Frequenz: ';

  @override
  String get pitchHistoryDuration => 'Dauer des Tonverlaufs';

  @override
  String get pitchHistoryNumFaultyValues => 'Zu neuem Ton springen';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nach $count ähnlichen Ton-Ergebnissen',
      one: 'Immer direkt zu neuem Ton springen',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Gleitender Mittelwert';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mittelung über $count Ton-Ergebnisse',
      one: 'Keine Mittelung',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Über';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\nVersion: $version\nLizenz: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Alle Einstellungen zurücksetzen';

  @override
  String get resetSettingsPrompt =>
      'Sollen wirklich alle Einstellungen zurückgesetzt werden?';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get autocorrelation => 'Autokorrelation';

  @override
  String get pitchHistory => 'Tonverlauf';

  @override
  String get spectrum => 'Spektrum';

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
  String get keepScreenOn => 'Bildschirm immer an';

  @override
  String get displayOnLockScreen => 'Anzeige auf dem Sperrbildschirm';

  @override
  String get samples => 'Samples';

  @override
  String get scientificMode => 'Wissenschaftlicher Modus';

  @override
  String get toleranceInCents => 'Toleranz';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Experten';

  @override
  String get basic => 'Allgemein';

  @override
  String get others => 'Andere';

  @override
  String get chromatic => 'Chromatisch';

  @override
  String get guitarEadgbe => '6-saitige Gitarre';

  @override
  String get bassEadg => '4-saitiger Bass';

  @override
  String get bassBeadg => '5-saitiger Bass';

  @override
  String get ukuleleGcea => 'Ukulele';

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
  String get bNoteName => 'H';

  @override
  String get bflatNoteName => 'B';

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
  String get notation => 'Schreibweise';

  @override
  String get notationRegional => 'Regional';

  @override
  String get notationRegionalDescription => 'C-D-E-…-H';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'International';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Geige';

  @override
  String get abort => 'Abbrechen';

  @override
  String get instrumentName => 'Instrumentname';

  @override
  String get addNote => 'Note hinzufügen';

  @override
  String get deleteNote => 'Note löschen';

  @override
  String get latelyDetectedNotes => 'Kürzlich erkannte Noten';

  @override
  String get done => 'Fertig';

  @override
  String get editInstrument => 'Instrument bearbeiten';

  @override
  String get predefinedItems => 'Voreingestellt';

  @override
  String get customItem => 'Benutzerdefiniert';

  @override
  String fileEmpty(String filename) {
    return 'Datei ist leer: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Datei ist ungültig: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge gelöscht',
      one: '$count Eintrag gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get pickIcon => 'Icon auswählen';

  @override
  String copyExtension(String name) {
    return '$name (Kopie)';
  }

  @override
  String get failedToArchiveItems => 'Speichern der Einträge fehlgeschlagen';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Schreibe $count Einträge nach \\\"$filename\\\".',
      one: 'Schreibe $count Eintrag nach \\\"$filename\\\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Keine zu speichernden Einträge.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lade $count Instrumente',
      one: 'Lade $count Instrument',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lade $count Stimmngen',
      one: 'Lade $count Stimmung',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lade $count Spreizungen',
      one: 'Lade $count Spreizung',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Aktuelle Liste ersetzen';

  @override
  String get prependCurrentList => 'Vor aktueller Liste einfügen';

  @override
  String get appendCurrentList => 'An aktuelle Liste anhängen';

  @override
  String get share => 'Einträge teilen';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teile $count Einträge',
      one: 'Teile $count Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Lade Einträge aus Datei';

  @override
  String get saveToDisk => 'Einträge in Datei speichern';

  @override
  String get preferFlat => 'Bevorzuge \\u266D vor \\u266F';

  @override
  String get violaCgda => 'Bratsche';

  @override
  String get celloCgda => 'Cello';

  @override
  String get doubleBassEadg => 'Kontrabass';

  @override
  String get equalTemperament12 => 'Equal temperament';

  @override
  String equalTemperamentX(int divisions) {
    return 'Gleichstufige Stimmung $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Noten pro Oktave',
      one: '$count Note pro Oktave',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pythagoreische Stimmung';

  @override
  String get pythagoreanTuningAbbr => 'Pythagoreisch';

  @override
  String get pureTuning => 'Reine Stimmung';

  @override
  String get pureTuningDesc => '5-Limit, Asymmetrische Skala';

  @override
  String get pureTuningAbbr => 'rein';

  @override
  String get quarterCommaMeanTone => '¼-Komma mitteltönige Stimmung';

  @override
  String get quarterCommaMeanToneDesc => 'Reine große Terzen';

  @override
  String get quarterCommaMeanToneAbbr => '¼-Komma mitteltönig';

  @override
  String get thirdCommaMeanTone => '⅓ Komma mitteltönige Stimmung';

  @override
  String get thirdCommaMeanToneDesc => 'Reine kleine Terzen';

  @override
  String get thirdCommaMeanToneAbbr => '⅓-Komma mitteltönig';

  @override
  String get fifthCommaMeanTone => '⅕-Komma mitteltönig';

  @override
  String get fifthCommaMeanToneDesc => 'Reine diatonische Halbtöne';

  @override
  String get fifthCommaMeanToneAbbr => '⅕-Komma mitteltönig';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => '¼-Komma Teilung';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => '⅓-Komma Teilung';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Alternative ¼-Komma Teilung';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Septenarius';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Ein syntonisches Komma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ syntonisches Komma Teilung';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ syntonisches Komma Teilung';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Für ein Dorf, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Für eine kleine Stadt, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Für eine große Stadt, 1732';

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
  String get referenceFrequency => 'Referenzfrequenz';

  @override
  String get referenceNote => 'Referenznote';

  @override
  String get frequency => 'Frequenz';

  @override
  String get temperament => 'Stimmung';

  @override
  String get rootNote => 'Grundton';

  @override
  String get testTuning => 'Teststimmung';

  @override
  String get details => 'Details';

  @override
  String pythagoreanComma(int num, int den) {
    return '$num/$den';
  }

  @override
  String syntonicComma(int num, int den) {
    return '$num/$den';
  }

  @override
  String schisma(int num, int den) {
    return '$num/$den';
  }

  @override
  String get plusCorrection => ' + ';

  @override
  String get minusCorrection => ' - ';

  @override
  String get pythagoreanCommaDesc =>
      'pK: Pythagoreisches Komma, 531441\\u2044524288\nsK: Syntonisches Komma, 81\\u204480\nsch: Schisma, 32805\\u204432768';

  @override
  String get circleOfFifths => 'Quintenzirkel';

  @override
  String get setDefault => 'Zurücksetzen';

  @override
  String get acknowledged => 'Verstanden';

  @override
  String get blackNightMode => 'Schwarzer Hintergrund im dunklen Modus';

  @override
  String get systemColorAccents => 'System-Akzentfarben verwenden';

  @override
  String get incorrectTemperament => 'Stimmung inkompatibel!';

  @override
  String get keySignatureSharp =>
      'Key signature: one more sharp or one less flat';

  @override
  String get keySignatureFlat =>
      'Key signature: one more flat or one less sharp';

  @override
  String get staffClef => 'Clef';

  @override
  String get staffClefGrand => 'Piano (treble and bass)';

  @override
  String get staffClefTreble => 'Treble';

  @override
  String get staffClefTenor => 'Tenor (octave treble)';

  @override
  String get staffClefBass => 'Bass';

  @override
  String get chromaticAsStaff => 'Chromatic tuner as note staff';

  @override
  String get chromaticAsStaffSummary =>
      'Show the target note on a staff instead of the list of all notes';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Neue Stimmung verlangt Anpassung der Referenznote!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Aufnehmen';

  @override
  String captureDuration(int seconds) {
    return 'Aufnahmedauer: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Keine Aufnahme';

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
  String get notationCarnatic => 'Karnatisch';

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
  String get notationHindustani => 'Hindustanisch';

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
  String get notationByzantine => 'Byzantinisch';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone =>
      'Erweiterte ¼-Komma mitteltönige Stimmung';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Reine große Terzen, 15 Noten';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      '¼-Komma mitteltönig, erweitert';

  @override
  String get sensitivity => 'Empfindlichkeit';

  @override
  String get deleteItems => 'Einträge löschen';

  @override
  String get databaseEmptyShare => 'Keine Einträge zum Teilen.';

  @override
  String get audioRecordPermissionRationale =>
      'Erlaube Verwendung des Mikrofons um zu stimmen.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Recording audio is not supported with the current settings (error $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Cannot access the microphone. Another app might be using it.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Recording from the microphone failed (error $error). Another app might be using it.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Schreibe wav-Datei: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Keine wav-Datei geschrieben.';

  @override
  String get instruments => 'Instrumente';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get copy => 'Kopieren';

  @override
  String get delete => 'Löschen';

  @override
  String get temperaments => 'Stimmungen';

  @override
  String get save => 'Speichern';

  @override
  String get temperamentEditor => 'Stimmung bearbeiten';

  @override
  String get noteNumber => 'Anzahl Noten';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Oktavenoffset';

  @override
  String get ratio => 'Verhältnis';

  @override
  String get temperamentName => 'Name der Stimmung';

  @override
  String get temperamentAbbreviation => 'Abkürzung';

  @override
  String get temperamentDescription => 'Beschreibung';

  @override
  String get decreasingValueError => 'Wert muss größer sein als der Vorherige.';

  @override
  String get missingNoteName => 'Fehlender Notenname.';

  @override
  String get missingValue => 'Fehlender Wert für Cent oder Verhältnis.';

  @override
  String get duplicateNoteName => 'Notenname wird bereits verwendet.';

  @override
  String get invalidValue => 'Ungültiger Wert.';

  @override
  String maximumValueExceeded(int max) {
    return 'Maximaler Wert von $max überschritten.';
  }

  @override
  String get edoTemperaments => 'Gleichstufige Stimmungen';

  @override
  String get otherTemperaments => 'Weitere Stimmungen';

  @override
  String get customTemperaments => 'Benutzerdefinierte Stimmungen';

  @override
  String get searchTemperamentsHint =>
      'Stimmungen suchen (z. B. 19-EDO, Reine Stimmung)...';

  @override
  String get notationVietnamese => 'Vietnamesisch';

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
  String get useDefault => 'Standard verwenden';

  @override
  String get detectFrequency => 'Frequenz erkennen';

  @override
  String get stretch => 'Spreizung';

  @override
  String get stretchTuning => 'Spreizung';

  @override
  String get noStretchTuning => 'Keine Spreizung';

  @override
  String get stretchTuningOff => 'Spreizung ist nicht aktiv.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback-Daten (gemittelt)';

  @override
  String get name => 'Name';

  @override
  String get description => 'Beschreibung';

  @override
  String get stretchTuningEditor => 'Spreizung bearbeiten';

  @override
  String get stretchTuningInfo => 'Spreizung Info';

  @override
  String get stretchedFrequency => 'Gespreizte Frequenz';

  @override
  String get inputIsNoNumber => 'Eingabe ist keine gültige Zahl.';

  @override
  String get valueMustBeLargerZero => 'Wert muss größer als null sein.';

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
    return 'Gespreizte Frequenzen müssen monoton anwachsen (voriger Wert: $prev Hz, dieser Wert: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Wissenschaftlich';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz nummeriert';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Oktavdarstellung';

  @override
  String get language => 'Sprache';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Systemstandard';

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
  String get advancedAcousticDsp => 'Advanced Acoustic DSP';

  @override
  String get pitchAlgorithm => 'Pitch Detection Engine';

  @override
  String get pitchAlgorithmSummary =>
      'Select core frequency tracking algorithm (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorrelation + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Baseline algorithm. Combines time-domain autocorrelation and FFT phase vocoder.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Phase Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Uses 3-bin complex FFT interpolation to prevent integer bin phase jumps on high notes.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      'Normalized Square Difference Function (NSDF) with first-peak selection to eliminate octave errors.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Bidirectional harmonic matching with inharmonicity compensation. Excels at missing fundamentals.';

  @override
  String get pitchAlgoPyin => 'pYIN (Probabilistic Continuity Tracking)';

  @override
  String get pitchAlgoPyinDescription =>
      'Probabilistic multi-candidate pitch tracking with temporal continuity smoothing.';

  @override
  String get octaveJumpGate => 'Attack Octave Jump Gate';

  @override
  String get octaveJumpGateSummary =>
      'Suppresses transient octave jumping (such as violin bow-scratch overtones causing pitch indicators to fly off-screen on attack).';

  @override
  String get medianFilter => 'Anti-Jitter Median Filter';

  @override
  String get medianFilterSummary =>
      'Applies a 3-tap weighted median filter before moving average to eliminate erratic single-sample jumps on high violin notes without adding latency.';

  @override
  String get acousticWeighting => 'Acoustic Weighting';

  @override
  String get acousticWeightingSummary =>
      'Applies A-weighting matching the human ear to heavily attenuate 50Hz/60Hz mains hum and HVAC room noise.';

  @override
  String get acousticWeightingNone => 'Flat (No weighting)';

  @override
  String get acousticWeightingNoneDescription =>
      'Linear frequency response with no filtering.';

  @override
  String get acousticWeightingA =>
      'A-Weighting (Human hearing, eliminates hum)';

  @override
  String get acousticWeightingADescription =>
      'IEC 61672 A-weighting curve; heavily attenuates low-frequency hum and HVAC noise (Recommended).';

  @override
  String get acousticWeightingC => 'C-Weighting (High volume)';

  @override
  String get acousticWeightingCDescription =>
      'Standard C-weighting curve for high sound pressure levels.';

  @override
  String get instrumentTuner => 'Instrumentenstimmer';

  @override
  String get scientificTuner => 'Wissenschaftlicher Stimmer';

  @override
  String get selectInstrument => 'Instrument auswählen';

  @override
  String get referencePitchDialogTitle => 'A4 Referenztonhöhe (Hz)';

  @override
  String get unlock => 'Entsperren';

  @override
  String get retry => 'Wiederholen';

  @override
  String get dismiss => 'Verwerfen';

  @override
  String get resetTo440hz => 'Auf 440 Hz zurücksetzen';

  @override
  String get exportWav => 'WAV exportieren';

  @override
  String recordingExported(String filename) {
    return 'Aufnahme exportiert: $filename';
  }

  @override
  String get noRecordingData => 'Keine Aufnahmedaten zum Exportieren vorhanden';

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get restoreAutoDetection => 'Automatische Erkennung wiederherstellen';

  @override
  String lockedString(String note) {
    return 'Gesperrte Saite: $note';
  }

  @override
  String get italian => 'Italienisch';

  @override
  String get russian => 'Russisch';

  @override
  String get japanese => 'Japanisch';

  @override
  String get portuguese => 'Portugiesisch';

  @override
  String get czech => 'Tschechisch';

  @override
  String get swedish => 'Schwedisch';

  @override
  String get spanish => 'Spanisch';

  @override
  String get vietnamese => 'Vietnamesisch';

  @override
  String get keepScreenOnDesc =>
      'Verhindert das Ausschalten des Bildschirms beim Stimmen';

  @override
  String get toleranceDesc => 'Schwelle für grüne Stimmgenauigkeitsanzeige';

  @override
  String get preferFlatDesc => 'Vorzeichen als Be statt Kreuz (♭) anzeigen';

  @override
  String get chromaticAsStaffDesc =>
      'Notensystem im chromatischen Instrumentenmodus anzeigen';

  @override
  String get sensitivityDesc =>
      'Eingangspegelschwelle für die Tonhöhenerkennung';

  @override
  String get octaveJumpGateDesc =>
      'Beseitigt vorübergehende harmonische Verdopplungsansprachen';

  @override
  String get medianFilterDesc =>
      'Filtert anomale Einzelframe-Tonhöhenspitzen heraus';

  @override
  String get scientificModeDesc =>
      'FFT-Spektrum- und Korrelationsanalyseansichten aktivieren';

  @override
  String get numMovingAverageDesc =>
      'Stützstellen für den Ausreißer-Glättungspuffer';

  @override
  String get windowSizeDesc => 'Länge des Analysepuffers in Abtastwerten';

  @override
  String get overlapDesc => 'Überlappung aufeinanderfolgender Analysefenster';

  @override
  String get pitchHistoryDurationDesc =>
      'Im Tonhöhenverlauf angezeigtes Zeitfenster';

  @override
  String get jumpToNewPitchDirect =>
      'Direkt zum neuen Tonhöhenergebnis springen';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Nach $count ähnlichen Tonhöhenergebnissen';
  }

  @override
  String get audioCaptureDesc =>
      'WAV-Exportpufferkapazität (0s deaktiviert Export-Schaltfläche)';

  @override
  String get audioCaptureDisabled => 'Deaktiviert';

  @override
  String get displayOnLockScreenDesc =>
      'Ermöglicht Stimmgerät-Anzeige über dem Sperrbildschirm';

  @override
  String get resetAllSettingsDesc =>
      'Werkseitige Standardparameter wiederherstellen';

  @override
  String get aboutTunerDesc => 'Versions- und Architekturspezifikationen';

  @override
  String get resetSettingsConfirmTitle => 'Einstellungen zurücksetzen';

  @override
  String get resetSettingsConfirmMessage =>
      'Möchten Sie wirklich alle Einstellungen auf die Werkseinstellungen zurücksetzen? Dies kann nicht rückgängig gemacht werden.';

  @override
  String get algorithmMpmDesc =>
      'Hochpräzise, robuste Oktavsprungunterdrückung für Saiten.';

  @override
  String get algorithmTwmDesc =>
      'Harmonischer Spektralabgleich für reiche/inharmonische Obertöne.';

  @override
  String get algorithmClassicDesc =>
      'FFT-basierte Autokorrelation mit parabolischer Spitzenanpassung.';

  @override
  String get algorithmJacobsenDesc =>
      'Erweiterte komplexe 3-Bin-Phase-Vocoder-Interpolation.';

  @override
  String get algorithmPyinDesc =>
      'Viterbi-Pfadkandidaten-Verfolgung über Zeitrahmen.';

  @override
  String get weightingNone => 'Keine (Linear)';

  @override
  String get weightingNoneDesc =>
      'Ungewichtetes lineares Audiofrequenzspektrum.';

  @override
  String get windowingTophatDesc =>
      'Keine Fensterdämpfung (höchste Frequenzauflösung).';

  @override
  String get windowingHammingDesc =>
      'Moderate Nebenkeulenunterdrückung (-42 dB Dämpfung).';

  @override
  String get windowingHanningDesc =>
      'Glattes cos²-Fenster mit starkem Nebenkeulenabfall.';

  @override
  String get pureBlackOled => 'Reines Schwarz (OLED)';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get actions => 'Aktionen';

  @override
  String get searchStretchTuningsHint => 'Spreizungen suchen...';

  @override
  String get deleteStretchTuning => 'Spreizung löschen';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Möchten Sie \"$name\" wirklich löschen?';
  }

  @override
  String get newStretchTuning => 'Neue Spreizung';

  @override
  String get noStretchPointsDefined =>
      'Keine Spreizungspunkte definiert.\nTippen Sie auf +, um einen hinzuzufügen.';

  @override
  String get editStretchPoint => 'Spreizungspunkt bearbeiten';

  @override
  String get addStretchPoint => 'Spreizungspunkt hinzufügen';

  @override
  String get frequencyHz => 'Frequenz (Hz)';

  @override
  String get stretchCents => 'Spreizung (Cent)';

  @override
  String get frequencyMustBeIncreasing => 'Muss > vorherige Frequenz sein';

  @override
  String get createNewStretchTuning => 'Neue Spreizung erstellen';

  @override
  String get predefinedSection => 'VORGEGEBEN';

  @override
  String get customSection => 'BENUTZERDEFINIERT';

  @override
  String get searchInstruments => 'Search instruments...';

  @override
  String get customInstruments => 'Custom Instruments';

  @override
  String get predefinedInstruments => 'Predefined Instruments';

  @override
  String get newInstrument => 'New Instrument';

  @override
  String get deleteInstrument => 'Delete Instrument';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get instrumentNameEmpty => 'Instrument name cannot be empty';

  @override
  String get addString => 'Add String';

  @override
  String get deleteString => 'Delete String';

  @override
  String get selectIcon => 'Select Icon';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get guitarDropD => '6-string guitar (Drop D)';

  @override
  String get guitarDadgad => '6-string guitar (DADGAD)';

  @override
  String get guitarOpenD => '6-string guitar (Open D)';

  @override
  String get guitarOpenG => '6-string guitar (Open G)';

  @override
  String get banjo => '5-string banjo';

  @override
  String get mandolin => 'Mandolin';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'UI & Appearance';

  @override
  String get waveformStrokeWidth => 'Waveform line thickness';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Stroke width of the pitch trajectory graph: $width px';
  }

  @override
  String get aboutApp => 'About';

  @override
  String get aboutAppSummary =>
      'Version, repository, license, and third-party notices';

  @override
  String get appDescription =>
      'High-precision cross-platform chromatic tuner with advanced acoustic DSP algorithms and historical temperaments.';

  @override
  String get version => 'Version';

  @override
  String get sourceCode => 'Source Code Repository';

  @override
  String get sourceCodeUrl => 'https://github.com/daniel-freiermuth/Tuner';

  @override
  String get license => 'License';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get thirdPartyLicenses => 'Third-Party Licenses';

  @override
  String get thirdPartyLicensesSummary =>
      'Open-source software licenses and copyright notices';

  @override
  String get viewDetails => 'View Details';

  @override
  String get notationSettings => 'Notation System';

  @override
  String get notationSettingsSummary =>
      'Note naming conventions and octave styles';

  @override
  String get octaveNotation => 'Octave notation';

  @override
  String get notationStandard => 'Standard (Regional)';

  @override
  String get notationStandardDesc =>
      'Regional pitch names (C, D, E, F, G, A, B/H depending on language)';

  @override
  String get notationInternationalDesc =>
      'Standard Latin pitch names with B (never H)';

  @override
  String get notationSolfegeDesc =>
      'Fixed-Do syllables (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Classical South Indian Swara notation (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Classical North Indian Swara notation with Komal and Tivra variants';

  @override
  String get notationByzantineDesc =>
      'Traditional Eastern liturgical neume names (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Traditional Vietnamese ngũ cung note names (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Scientific (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Acoustic scientific pitch notation with integer octave index';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Classical Helmholtz notation using sub-primes and primes';

  @override
  String get mpmParams => 'MPM Algorithm Parameters';

  @override
  String get mpmCutoffClarity => 'Cutoff Clarity';

  @override
  String get mpmCutoffClaritySummary =>
      'Normalized square difference threshold for periodicity detection';

  @override
  String get mpmPeakThresholdRatio => 'Peak Threshold Ratio';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Fraction of max peak used for sub-harmonic peak acceptance';

  @override
  String get twmParams => 'TWM Algorithm Parameters';

  @override
  String get twmMaxHarmonics => 'Max Evaluated Harmonics';

  @override
  String get twmMaxHarmonicsSummary =>
      'Number of harmonic peaks compared against the candidate fundamental';

  @override
  String get twmInharmonicity => 'String Inharmonicity (B)';

  @override
  String get twmInharmonicitySummary =>
      'Stiff string dispersion coefficient for acoustic pianos and harpsichords';

  @override
  String get twmMaxMismatchError => 'Max Mismatch Error Threshold';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Rejection threshold for mismatched spectral peak patterns';

  @override
  String get staffDisplaySettings => 'Staff Display Options';

  @override
  String get showStaffTargetNote => 'Show target note on staff';

  @override
  String get showStaffTargetNoteSummary =>
      'Display reference pitch note head on the classical staff';

  @override
  String get showStaffCurrentNote => 'Show current pitch on staff';

  @override
  String get showStaffCurrentNoteSummary =>
      'Display real-time measured singing/playing pitch on staff';
}
