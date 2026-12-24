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
  String get appearance => 'Design';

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
  String get equalTemperament12 => 'Gleichstufige Stimmung';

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
    return '$divisions-EDO';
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
      'Vorzeichen: ein Kreuz mehr oder ein b weniger';

  @override
  String get keySignatureFlat =>
      'Vorzeichen: ein b mehr oder ein Kreuz weniger';

  @override
  String get staffClef => 'Notenschlüssel';

  @override
  String get staffTargetShort => 'Ziel';

  @override
  String get staffCurrentShort => 'Aktuell';

  @override
  String get staffDeviationShort => 'Abweichung';

  @override
  String get staffClefGrand => 'Klavier (Violin- und Bassschlüssel)';

  @override
  String get staffClefTreble => 'Violinschlüssel';

  @override
  String get staffClefTenor => 'Tenorschlüssel (Oktav-Violinschlüssel)';

  @override
  String get staffClefBass => 'Bassschlüssel';

  @override
  String get chromaticAsStaff => 'Chromatisches Stimmgerät als Notensystem';

  @override
  String get chromaticAsStaffSummary =>
      'Zielton im Notensystem statt als Notenliste anzeigen';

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
    return 'Audioaufnahme wird mit den aktuellen Einstellungen nicht unterstützt (Fehler $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Kein Zugriff auf das Mikrofon. Möglicherweise wird es von einer anderen App verwendet.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Aufnahme vom Mikrofon fehlgeschlagen (Fehler $error). Möglicherweise wird es von einer anderen App verwendet.';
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
  String get centStr => 'Cent';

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
  String get advancedAcousticDsp => 'Erweiterte Akustik-DSP';

  @override
  String get pitchAlgorithm => 'Tonhöhen-Erkennungsalgorithmus';

  @override
  String get pitchAlgorithmSummary =>
      'Kernalgorithmus zur Frequenzverfolgung wählen (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autokorrelation + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Basisalgorithmus aus Zeitbereichs-Autokorrelation und FFT-Phasenvocoder.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Phasenvocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Nutzt 3-Bin-komplexe FFT-Interpolation zur Vermeidung von Phasensprüngen bei hohen Tönen.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      'Normierte Quadratdifferenzfunktion (NSDF) mit Erst-Peak-Auswahl gegen Oktavfehler.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Bidirektionaler Obertonabgleich mit Inharmonizitätskorrektur; stark bei fehlendem Grundton.';

  @override
  String get pitchAlgoPyin => 'pYIN (Probabilistische Kontinuitätsverfolgung)';

  @override
  String get pitchAlgoPyinDescription =>
      'Probabilistische Mehrkandidaten-Tonhöhenverfolgung mit zeitlicher Kontinuitätsglättung.';

  @override
  String get octaveJumpGate => 'Anschlag-Oktavsprung-Gate';

  @override
  String get octaveJumpGateSummary =>
      'Unterdrückt kurzzeitige Oktavsprünge durch Anschlag- oder Bogengeräusche.';

  @override
  String get medianFilter => 'Anti-Jitter-Medianfilter';

  @override
  String get medianFilterSummary =>
      'Wendet vor dem gleitenden Mittel ein 3-Tap-Medianfilter gegen einzelne Ausreißer an.';

  @override
  String get acousticWeighting => 'Akustische Bewertung';

  @override
  String get acousticWeightingSummary =>
      'A-Bewertung entsprechend dem menschlichen Gehör dämpft 50/60-Hz-Brummen und Raumgeräusche.';

  @override
  String get acousticWeightingNone => 'Linear (Keine Bewertung)';

  @override
  String get acousticWeightingNoneDescription =>
      'Linearer Frequenzgang ohne Filterung.';

  @override
  String get acousticWeightingA =>
      'A-Bewertung (Gehörrichtig, filtert Brummen)';

  @override
  String get acousticWeightingADescription =>
      'IEC-61672-A-Kurve; dämpft tieffrequentes Brummen und Klimageräusche stark (Empfohlen).';

  @override
  String get acousticWeightingC => 'C-Bewertung (Hoher Pegel)';

  @override
  String get acousticWeightingCDescription =>
      'Standard-C-Bewertungskurve für hohe Schalldruckpegel.';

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
  String get pitchSearchFloor => 'Suchuntergrenze';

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
  String get searchInstruments => 'Instrumente suchen...';

  @override
  String get customInstruments => 'Eigene Instrumente';

  @override
  String get predefinedInstruments => 'Vordefinierte Instrumente';

  @override
  String get newInstrument => 'Neues Instrument';

  @override
  String get deleteInstrument => 'Instrument löschen';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Möchten Sie „$name“ wirklich löschen?';
  }

  @override
  String get instrumentNameEmpty => 'Instrumentenname darf nicht leer sein';

  @override
  String get addString => 'Saite hinzufügen';

  @override
  String get deleteString => 'Saite löschen';

  @override
  String get selectIcon => 'Symbol wählen';

  @override
  String get duplicate => 'Duplizieren';

  @override
  String get guitarDropD => '6-saitige Gitarre (Drop D)';

  @override
  String get guitarDadgad => '6-saitige Gitarre (DADGAD)';

  @override
  String get guitarOpenD => '6-saitige Gitarre (Open D)';

  @override
  String get guitarOpenG => '6-saitige Gitarre (Open G)';

  @override
  String get banjo => '5-saitiges Banjo';

  @override
  String get mandolin => 'Mandoline';

  @override
  String get viola => 'Bratsche (Viola)';

  @override
  String get uiSection => 'Oberfläche & Darstellung';

  @override
  String get waveformStrokeWidth => 'Linienstärke der Wellenform';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Strichstärke der Tonhöhenkurve: $width px';
  }

  @override
  String get aboutApp => 'Über';

  @override
  String get aboutAppSummary =>
      'Version, Quellcode, Lizenz und Hinweise zu Drittanbietern';

  @override
  String get appDescription =>
      'Hochpräziser plattformübergreifender chromatischer Tuner mit modernen Akustik-DSP-Algorithmen und historischen Stimmungen.';

  @override
  String get version => 'Version';

  @override
  String get sourceCode => 'Quellcode-Repository';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Lizenz';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Drittanbieter-Lizenzen';

  @override
  String get thirdPartyLicensesSummary =>
      'Open-Source-Softwarelizenzen und Urheberrechtshinweise';

  @override
  String get viewDetails => 'Details anzeigen';

  @override
  String get notationSettings => 'Notationssystem';

  @override
  String get notationSettingsSummary =>
      'Notennamen-Konventionen und Oktavdarstellung';

  @override
  String get octaveNotation => 'Oktavnotation';

  @override
  String get notationStandard => 'Standard (Regional)';

  @override
  String get notationStandardDesc =>
      'Regionale Notennamen (C, D, E, F, G, A, B/H je nach Sprache)';

  @override
  String get notationInternationalDesc =>
      'Internationale lateinische Notennamen mit B (nie H)';

  @override
  String get notationSolfegeDesc =>
      'Feste Solmisation (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Klassische südindische Swara-Notation (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Klassische nordindische Swara-Notation mit Komal- und Tivra-Varianten';

  @override
  String get notationByzantineDesc =>
      'Traditionelle östliche liturgische Neumen (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Traditionelle vietnamesische Ngũ-cung-Namen (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Wissenschaftlich (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Wissenschaftliche Tonhöhennotation mit ganzzahligem Oktavindex';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Klassische Helmholtz-Notation mit Strichen und Subindizes';

  @override
  String get mpmParams => 'MPM-Algorithmusparameter';

  @override
  String get mpmCutoffClarity => 'Schwellen-Klarheit';

  @override
  String get mpmCutoffClaritySummary =>
      'Normierte Quadratdifferenz-Schwelle für Periodizitätserkennung';

  @override
  String get mpmPeakThresholdRatio => 'Peak-Schwellenverhältnis';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Anteil des Maximums zur Akzeptanz von Subharmonik-Peaks';

  @override
  String get twmParams => 'TWM-Algorithmusparameter';

  @override
  String get twmMaxHarmonics => 'Max. ausgewertete Obertöne';

  @override
  String get twmMaxHarmonicsSummary =>
      'Anzahl der Obertonspitzen für den Grundtonvergleich';

  @override
  String get twmInharmonicity => 'Saiten-Inharmonizität (B)';

  @override
  String get twmInharmonicitySummary =>
      'Dispersionskoeffizient steifer Saiten für Klaviere und Cembali';

  @override
  String get twmMaxMismatchError => 'Max. Fehlanpassungsschwelle';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Rückweisungsschwelle für unpassende Spektralmuster';

  @override
  String get staffDisplaySettings => 'Notensystem-Anzeigeoptionen';

  @override
  String get showStaffTargetNote => 'Zielton im Notensystem anzeigen';

  @override
  String get showStaffTargetNoteSummary =>
      'Referenz-Zieltonkopf im klassischen Notensystem darstellen';

  @override
  String get showStaffCurrentNote => 'Aktuelle Tonhöhe im Notensystem anzeigen';

  @override
  String get showStaffCurrentNoteSummary =>
      'Gemessene Live-Tonhöhe im Notensystem darstellen';

  @override
  String get information => 'Informationen';

  @override
  String get importAndAnalyzeAudio => 'Audio importieren & analysieren';

  @override
  String get importAudioTitle => 'Audio zur Analyse importieren';

  @override
  String get selectAudioSourcePrompt =>
      'Audioquelle für die Offline-Analyse wählen:';

  @override
  String get chooseAudioFileTitle => 'Audiodatei vom Gerät wählen...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Audio wird dekodiert und analysiert...';

  @override
  String get audioDecodingNoticeTitle => 'Hinweis zur Audiodekodierung';

  @override
  String failedToLoadAudio(String error) {
    return 'Audio konnte nicht geladen werden: $error\n\nUnterstützte Formate: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV-Schnappschuss gespeichert: $target ($bytes Bytes)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Noch kein aufgenommenes Audio zum Exportieren vorhanden';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Speichern des WAV-Schnappschusses fehlgeschlagen: $error';
  }

  @override
  String get audioPitchAnalysis => 'Audio-Tonhöhenanalyse';

  @override
  String get reanalyzeAudio => 'Audio neu analysieren';

  @override
  String get analyze => 'Analysieren';

  @override
  String get changeAlgorithmWeighting => 'Algorithmus / Bewertung ändern';

  @override
  String get openAnotherAudioFile => 'Andere Audiodatei öffnen';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Neuanalyse fehlgeschlagen: $error';
  }

  @override
  String get playAction => 'Wiedergeben';

  @override
  String get pauseAction => 'Pause';

  @override
  String get muteAction => 'Stummschalten';

  @override
  String get unmuteAction => 'Stummschaltung aufheben';

  @override
  String framesCount(int count) {
    return '$count Frames';
  }

  @override
  String samplesCount(int count) {
    return '$count Samples';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Tonleiter: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Hochpräzises Akustik-Stimmgerät';

  @override
  String get scaleIntervals => 'Tonleiter-Intervalle';

  @override
  String get noteColumn => 'Ton';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Verhältnis';

  @override
  String get centsOffsetColumn => 'Cent-Abweichung';

  @override
  String get scaleDegreeIntervalsCents => 'Stufenintervalle (Cent)';

  @override
  String get harmonicFrequencyRatios => 'Harmonische Frequenzverhältnisse';

  @override
  String get commaLegend =>
      'PC = Pythagoreisches Komma (531441/524288), SC = Syntonisches Komma (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Grundton: $root';
  }

  @override
  String get fifthColumn => 'Quinte';

  @override
  String get modificationColumn => 'Modifikation';

  @override
  String get offsetColumn => 'Abweichung';

  @override
  String fifthIndex(int index) {
    return 'Quinte $index';
  }

  @override
  String get closingGap => 'Schließungslücke';

  @override
  String get closingFifthFC => 'F – C (Schluss)';

  @override
  String get importScl => '.scl importieren';

  @override
  String get exportScl => '.scl exportieren';

  @override
  String get exportSclTitle => 'Scala (.scl) exportieren';

  @override
  String get newCustomTemperament => 'Neue eigene Stimmung';

  @override
  String get invalidSclFile => 'Ungültige Scala-Datei (.scl).';

  @override
  String failedToImportScl(String error) {
    return '.scl-Import fehlgeschlagen: $error';
  }

  @override
  String failedToExportScl(String error) {
    return '.scl-Export fehlgeschlagen: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Eigene Stimmung „$name“ löschen?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count Stufen pro Oktave';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Muss > $cents ¢ sein';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Name von Ton #$index bearbeiten';
  }

  @override
  String get noteNameLabel => 'Notenname';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Anzahl der Skalenstufen pro Oktave eingeben ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Bitte eine Zahl eingeben';

  @override
  String get invalidInteger => 'Ungültige Ganzzahl';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Muss zwischen $min und $max liegen';
  }

  @override
  String get invalidStretchTuningFile => 'Ungültige Streckstimmungs-Datei.';

  @override
  String importedStretchName(int index) {
    return 'Importierte Streckung $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Import der Streckstimmungen fehlgeschlagen: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Export der Streckstimmungen fehlgeschlagen: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Eigene Streckstimmungen exportieren';

  @override
  String get importStretchTunings => 'Streckstimmungen importieren';

  @override
  String get frequencyRequired => 'Frequenz erforderlich';

  @override
  String get mustBePositiveNumber => 'Muss eine positive Zahl sein';

  @override
  String get mustBeMax50000Hz => 'Muss <= 50000 Hz sein';

  @override
  String get frequencyAlreadyExists => 'Frequenz existiert bereits';

  @override
  String get stretchRequired => 'Streckung erforderlich';

  @override
  String get mustBeValidNumber => 'Muss eine gültige Zahl sein';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Muss zwischen -1200 und +1200 ¢ liegen';

  @override
  String octaveNumber(int octave) {
    return 'Oktave $octave';
  }

  @override
  String get standardPresets => 'Standard-Vorgaben';

  @override
  String get preset440Concert => '440 Hz (Konzertstimmung)';

  @override
  String get preset442Symphony => '442 Hz (Sinfonieorchester)';

  @override
  String get preset415Baroque => '415 Hz (Barock)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Ungültiges Zahlenformat';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frequenz muss größer als null sein';

  @override
  String get invalidInstrumentFile => 'Ungültige Instrumentendatei.';

  @override
  String failedToImportInstruments(String error) {
    return 'Instrumentenimport fehlgeschlagen: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Instrumentenexport fehlgeschlagen: $error';
  }

  @override
  String get exportCustomInstruments => 'Eigene Instrumente exportieren';

  @override
  String get importInstruments => 'Instrumente importieren';

  @override
  String get allSemitonesChromatic => 'Alle Halbtöne (Chromatisch)';

  @override
  String get customInstrumentDefaultName => 'Eigenes Instrument';

  @override
  String stringsPreviewCount(int count) {
    return 'Saitenvorschau ($count Saiten)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Tonhöhe für Saite $index: $note';
  }

  @override
  String get accidentalLabel => 'Vorzeichen: ';

  @override
  String get naturalAccidental => 'Auflösung (♮)';

  @override
  String get sharpAccidental => 'Kreuz (♯)';

  @override
  String get flatAccidental => 'Be (♭)';

  @override
  String get octaveLabel => 'Oktave: ';

  @override
  String get selectClef => 'Notenschlüssel wählen';

  @override
  String get microphoneSilentMuted =>
      'Mikrofoneingang stumm (Hardware-Stummschalter prüfen).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Mikrofonberechtigung dauerhaft verweigert. Öffnen Sie die Einstellungen.';

  @override
  String get temperamentEditorTitle => 'Stimmungs-Editor';

  @override
  String get numberOfNotesTitle => 'Anzahl der Töne';

  @override
  String get deleteLabel => 'Löschen';

  @override
  String get editLabel => 'Bearbeiten';

  @override
  String get oscilloscope => 'Oszilloskop';

  @override
  String get shareFile => 'Teilen';

  @override
  String failedToShare(String error) {
    return 'Teilen fehlgeschlagen: $error';
  }

  @override
  String get showQuickSettingsBar => 'Untere Leiste anzeigen';

  @override
  String get showQuickSettingsBarDesc =>
      'Kammerton, Stimmung, Vorzeichen und Spreizung unten als Schnellzugriff anzeigen';

  @override
  String get scientificSections => 'Bereiche des wissenschaftlichen Stimmers';

  @override
  String get scientificSectionsDesc =>
      'Panels im wissenschaftlichen Stimmer aktivieren oder neu anordnen';

  @override
  String get scientificSectionSpectrum => 'Frequenzspektrum (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autokorrelation / Oszilloskop';

  @override
  String get scientificSectionPitchHistory => 'Tonhöhenverlauf';

  @override
  String get scientificSectionNoteStaff => 'Notensystem';

  @override
  String get microphoneAccessTitle => 'Mikrofonzugriff';

  @override
  String get insufficientAudioForPitch =>
      'Nicht genügend Audiosamples für die Tonhöhenanalyse.';

  @override
  String get playbackUnavailable =>
      'Die Audiowiedergabe ist nicht verfügbar. Die Analyse kann weiterhin angezeigt werden.';

  @override
  String get scrollStringsToCenter => 'Saitenliste zentrieren';

  @override
  String get scrollToNextMatchingString =>
      'Zur nächsten passenden Saite scrollen';

  @override
  String get pitchHistoryNoteSpacing => 'Abstand im Tonhöhenverlauf';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Vertikalen Abstand zwischen den Noten im Tonhöhenverlauf anpassen';

  @override
  String get pitchHistoryExponentialScale =>
      'Wahre Tonhöhenskala (exponentiell)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Lineare Frequenzachse verwenden, sodass der Notenabstand exponentiell wächst';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Geschwindigkeit';

  @override
  String get metroBeatNote => 'Taktnote';

  @override
  String get metroSixteenth => 'Sechzehntel';

  @override
  String get metroEighth => 'Achtel';

  @override
  String get metroQuarter => 'Viertel';

  @override
  String get metroBeatsPerMinute => 'Schläge pro Minute';

  @override
  String get metroSound => 'Klang';

  @override
  String get metroNoteValue => 'Notenwert';

  @override
  String get metroRhythm => 'Rhythmus';

  @override
  String get metroSpeedIncrement => 'Geschwindigkeits-Schrittweite';

  @override
  String get metroSpeedLimits => 'Geschwindigkeitsgrenzen';

  @override
  String get metroMinimumSpeed => 'Geringste Geschwindigkeit';

  @override
  String get metroMaximumSpeed => 'Höchste Geschwindigkeit';

  @override
  String get metroSpeedChangingSensitivity => 'Empfindlichkeit';

  @override
  String get metroTapIn => 'Tap in';

  @override
  String get metroAlternate => 'Wechselspiel';

  @override
  String get metroBounce => 'Zusammenprallen';

  @override
  String get metroBlink => 'Aufblinken';

  @override
  String get metroTickVisualization => 'Klick-Visualisierungsstil';

  @override
  String get metroMinimize => 'Minimieren';

  @override
  String get metroMaximize => 'Maximieren';

  @override
  String get metroOff => 'Aus';

  @override
  String metroLineN(int count) {
    return 'Zeile $count';
  }

  @override
  String get metroAddNoteline => 'Zeile hinzufügen';

  @override
  String metroNSelected(int count) {
    return '$count ausgewählt';
  }

  @override
  String get metroReset => 'Zurücksetzen';

  @override
  String get metroVolume => 'Lautstärke';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Lautstärke, $percent %';
  }

  @override
  String get metroMoveLeft => 'Nach links verschieben';

  @override
  String get metroMoveRight => 'Nach rechts verschieben';

  @override
  String get metroMoveDown => 'Runterschieben';

  @override
  String get metroMoveUp => 'Hochschieben';

  @override
  String get metroBaseDrum => 'Bass';

  @override
  String get metroSnare => 'Snare';

  @override
  String get metroSticks => 'Sticks';

  @override
  String get metroWoodblock => 'Holzblock';

  @override
  String get metroClaves => 'Klangstäbe';

  @override
  String get metroHihat => 'Hihat';

  @override
  String get metroNoteRest => 'Pause';

  @override
  String get metroPlaybackError =>
      'Das Metronom kann nicht abgespielt werden. Bitte erneut versuchen.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schritte pro cm',
      one: '$count Schritt pro cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Zeile auswählen oder Auswahl aufheben';

  @override
  String get metroSaveError =>
      'Metronomeinstellungen konnten nicht gespeichert werden.';

  @override
  String get metroTuning => 'Stimmen';

  @override
  String get metroAddEffect => 'Effekt hinzufügen';

  @override
  String get metroRandomMute => 'Zufällig lautlos';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Zufällig lautlos, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Wahrscheinlichkeit, dass lautlos: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Noten immer lautlos';

  @override
  String get metroNoNotesMuted => 'Noten nie lautlos';

  @override
  String get metroStartAtNthCycle => 'Beginn bei Takt';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Beginn bei Takt: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Wert muss größer als null sein.';

  @override
  String get metroModifyBpm => 'Bpm-Änderung';

  @override
  String get metroChangeBy => 'Ändere um';

  @override
  String get metroEvery => 'Jeden';

  @override
  String get metroCycles => 'Takt';

  @override
  String get metroStopAt => 'Stopp bei';

  @override
  String get metroStopPlaybackAtLimit => 'Wiedergabe am Limit stoppen';

  @override
  String get metroPlaybackStopsAtLimit => 'Wiedergabe stoppt am Limit';

  @override
  String get metroLimitReached => 'Limit erreicht';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Stopp bei $limit Bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta Bpm alle $count Takte',
      one: '$delta Bpm jeden Takt',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Die Änderung ($delta Bpm) ist kein Vielfaches der Schrittweite ($step Bpm). Das Tempo wird gerundet.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Das Limit ($limit Bpm) liegt außerhalb des Bereichs ($minimum–$maximum Bpm) und kann nicht erreicht werden.';
  }

  @override
  String get metroStopPlayback => 'Wiedergabe beenden';

  @override
  String get metroCyclesUntilStop => 'Anzahl Takte bis Ende';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Anzahl Takte bis Ende: $count';
  }

  @override
  String get metroTapAutoStart => 'Autostart';

  @override
  String get metroPlayAfterTaps => 'Start nach Anzahl Taps';

  @override
  String metroTapCount(int count) {
    return 'Tap in ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start nach $count Taps',
      one: 'Start nach 1 Tap',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Weitertippen für Genauigkeit ($count)';
  }

  @override
  String get metroStopwatch => 'Stoppuhr';

  @override
  String get metroTakeTime => 'Zeit stoppen';

  @override
  String get metroCountBars => 'Takte zählen';

  @override
  String get metroCountBeats => 'Schläge zählen';

  @override
  String metroTimeInterval(String seconds) {
    return 'Zeitintervall: $seconds s';
  }

  @override
  String get metroSecondsWord => 'Sekunden';

  @override
  String get metroBars => 'Takte';

  @override
  String get metroBeats => 'Schläge';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Szene';

  @override
  String get metroScenes => 'Szenen';

  @override
  String get metroSceneName => 'Name';

  @override
  String get metroSaveScene => 'Szene speichern';

  @override
  String get metroSaveAs => 'Speichern als …';

  @override
  String get metroEditScene => 'Szene bearbeiten';

  @override
  String get metroCopyScene => 'Szene kopieren';

  @override
  String get metroNewScene => 'Neu';

  @override
  String get metroNoScenes => 'Derzeit keine gespeicherten Szenen.';

  @override
  String get metroCompactView => 'Kompakte Ansicht';

  @override
  String get metroDetailedView => 'Detaillierte Ansicht';

  @override
  String get metroFollowTheme => 'Hauptthema folgen';

  @override
  String get metroPreviousScene => 'Vorherige Szene';

  @override
  String get metroNextScene => 'Nächste Szene';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Szenen geladen.',
      one: '1 Szene geladen.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Einträge teilen';

  @override
  String get metroExportScenes => 'Einträge in Datei speichern';

  @override
  String get metroImportScenes => 'Lade Einträge aus Datei';

  @override
  String get metroNoScenesToSave => 'Keine zu speichernden Einträge.';

  @override
  String get metroNoScenesToShare => 'Keine Einträge zum Teilen.';

  @override
  String get metroSceneWriteFailed => 'Speichern der Einträge fehlgeschlagen';

  @override
  String get metroSounds => 'Sounds';

  @override
  String get metroPercussion => 'Schlagzeug';

  @override
  String get metroSineWaves => 'Sinuswellen';

  @override
  String get metroSoundEditor => 'Sound Editor';

  @override
  String get metroChooseSound => 'Sound auswählen';

  @override
  String get metroOpenFile => 'Datei öffnen';

  @override
  String get metroBuiltInSound => 'Vordefinierten Sound wählen';

  @override
  String get metroBankName => 'Soundbank Name';

  @override
  String get metroCopyNoun => 'Kopie';

  @override
  String get metroSine => 'Sinus';

  @override
  String get metroDuration => 'Dauer';

  @override
  String get metroSoundLoading => 'Lade …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Gekürzt auf $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return '$seconds s importiert.';
  }

  @override
  String get metroSoundFailed => 'Laden der Datei fehlgeschlagen.';

  @override
  String get metroVibrationDuration => 'Vibrationsdauer';

  @override
  String get metroAudition => 'Ton anhören';

  @override
  String get metroCreateBank => 'Klangbank erstellen';

  @override
  String get metroVisualization => 'Visualisierung';

  @override
  String get metroDelayVisualEffects => 'Verzögerung der visuellen Effekte';

  @override
  String get metroSpeedSelection => 'Tempoauswahl';

  @override
  String get metroVibration => 'Vibration';

  @override
  String get metroVibratingNotes => 'Vibrierende Noten';

  @override
  String get metroVibrationStrength => 'Vibrationsstärke';

  @override
  String get metroVibrationDelay => 'Vibrationsverzögerung';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Abtastrate';

  @override
  String get metroQueue => 'Audiopuffer';

  @override
  String get metroTranslations => 'Übersetzungen';

  @override
  String get metroAudioApi => 'Audio-API';
}
