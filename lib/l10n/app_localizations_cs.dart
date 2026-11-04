// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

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
  String get windowingFunction => 'Funkce okna';

  @override
  String get windowHamming => 'Okno Hamming';

  @override
  String get windowHann => 'Okno Hann';

  @override
  String get noWindow => 'Bez funkce okna';

  @override
  String get appearance => 'Vzhled';

  @override
  String get darkAppearance => 'Tmavý vzhled';

  @override
  String get lightAppearance => 'Světlý vzhled';

  @override
  String get systemAppearance => 'Vzhled podle nastavení zařízení';

  @override
  String get darkAppearanceShort => 'Tmavý';

  @override
  String get lightAppearanceShort => 'Světlý';

  @override
  String get systemAppearanceShort => 'Auto';

  @override
  String get settings => 'Nastavení';

  @override
  String get overlap => 'Překryv okna';

  @override
  String get windowSize => 'Velikost okna';

  @override
  String get minimumFrequency => 'Minimální frekvence: ';

  @override
  String get pitchHistoryDuration => 'Doba historie výšky tónu';

  @override
  String get pitchHistoryNumFaultyValues => 'Přejít na novou výšku tónu';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za $count podobných hodnot',
      one: 'Okamžitě pokračovat na novou hodnotu',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Klouzavý průměr';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Průměr za posledních $count hodnot',
      one: 'Bez zprůměrování',
    );
    return '$_temp0';
  }

  @override
  String get about => 'O aplikaci';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\nVerze: $version\nLicense: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Obnovit výchozí nastavení';

  @override
  String get resetSettingsPrompt => 'Opravdu chcete obnovit výchozí nastavení?';

  @override
  String get yes => 'Ano';

  @override
  String get no => 'Ne';

  @override
  String get autocorrelation => 'Autokorelace';

  @override
  String get pitchHistory => 'historie výšky tónu';

  @override
  String get spectrum => 'spektrum';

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
  String get keepScreenOn => 'Nevypínat displej';

  @override
  String get displayOnLockScreen => 'Zobrazení na zamykací obrazovce';

  @override
  String get samples => 'vzor';

  @override
  String get scientificMode => 'Vědecký režim';

  @override
  String get toleranceInCents => 'Tolerance';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Expert';

  @override
  String get basic => 'Základ';

  @override
  String get others => 'Další';

  @override
  String get chromatic => 'Chromatická';

  @override
  String get guitarEadgbe => '6strunná kytara';

  @override
  String get bassEadg => '4strunná baskytara';

  @override
  String get bassBeadg => '5strunná baskytara';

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
  String get notation => 'Zápis';

  @override
  String get notationRegional => 'Výchozí';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Mezinárodní';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Housle';

  @override
  String get abort => 'Zrušit';

  @override
  String get instrumentName => 'Název nástroje';

  @override
  String get addNote => 'Přidat notu';

  @override
  String get deleteNote => 'Smazat notu';

  @override
  String get latelyDetectedNotes => 'Nedávno smazané noty';

  @override
  String get done => 'Hotovo';

  @override
  String get editInstrument => 'Upravit nástroj';

  @override
  String get predefinedItems => 'Výchozí';

  @override
  String get customItem => 'Vlastní';

  @override
  String fileEmpty(String filename) {
    return 'Soubor je prázdný: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Soubor je neplatný: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items deleted',
      one: '$count item deleted',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Zpět';

  @override
  String get pickIcon => 'Vybrat ikonu';

  @override
  String copyExtension(String name) {
    return '$name (kopie)';
  }

  @override
  String get failedToArchiveItems => 'Nepodařilo se uložit nástroj do souboru';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Writing $count items to \\\"$filename\\\".',
      one: 'Writing $count item to \\\"$filename\\\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty =>
      'Neexistují žádné nástroje, které by bylo možné uložit.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítá se $count nástrojů',
      one: 'Načítá se nástroj',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loading $count temperaments',
      one: 'Loading $count temperament',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loading $count stretch tunings',
      one: 'Loading $count stretch tuning',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Nahradit aktuální seznam';

  @override
  String get prependCurrentList => 'Přidat na začátek stávajícího seznamu';

  @override
  String get appendCurrentList => 'Přidat na konec stávajícího seznamu';

  @override
  String get share => 'Sdílet nástroje';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sdílí se $count nástrojů',
      one: 'Sdíení nástroje',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Načíst nástroje ze souboru';

  @override
  String get saveToDisk => 'Uložit nástroje do souboru';

  @override
  String get preferFlat => 'Dávat přednost \\u266D před \\u266F';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Violoncello';

  @override
  String get doubleBassEadg => 'Kontrabas';

  @override
  String get equalTemperament12 => 'Equal temperament';

  @override
  String equalTemperamentX(int divisions) {
    return 'Rovnoměrně temperované ladění $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not na oktávu',
      one: '$count nota na oktávu',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pythagorejské ladění';

  @override
  String get pythagoreanTuningAbbr => 'Pythagorejské';

  @override
  String get pureTuning => 'Čisté ladění';

  @override
  String get pureTuningDesc => '5-limitní ladění';

  @override
  String get pureTuningAbbr => 'didymické';

  @override
  String get quarterCommaMeanTone => '¼-koma středotón';

  @override
  String get quarterCommaMeanToneDesc => 'Čistá velká tercie';

  @override
  String get quarterCommaMeanToneAbbr => '¼-koma středotón';

  @override
  String get thirdCommaMeanTone => '⅓-koma středotón';

  @override
  String get thirdCommaMeanToneDesc => 'Čistá malá tercie';

  @override
  String get thirdCommaMeanToneAbbr => '⅓-koma středotón';

  @override
  String get fifthCommaMeanTone => '⅕-koma středotón';

  @override
  String get fifthCommaMeanToneDesc => 'Pure diatonic semitones';

  @override
  String get fifthCommaMeanToneAbbr => '⅕-koma středotón';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divize ¼-komma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Divize ⅓-komma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Další divize ¼-komma';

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
  String get kirnberger1Desc => 'Jedno syntonické koma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ syntonické koma';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ syntonické koma';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Pro jednu vesnici, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Pro malé město, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Pro velké město, 1732';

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
  String get referenceFrequency => 'Referenční frekvence';

  @override
  String get referenceNote => 'Referenční tón';

  @override
  String get frequency => 'Frekvence';

  @override
  String get temperament => 'Temperament';

  @override
  String get rootNote => 'Keynote';

  @override
  String get testTuning => 'Testovací ladění';

  @override
  String get details => 'Detaily';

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
      'pC: Pythagorejské koma, 531441⁄524288\nsC: Syntonic Comma, 81⁄80\nsch: Schisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Kvintový kruh';

  @override
  String get setDefault => 'Obnovit výchozí hodnotu';

  @override
  String get acknowledged => 'Potrvzeno';

  @override
  String get blackNightMode => 'Černé pozadí v tmavém režimu';

  @override
  String get systemColorAccents => 'Akcentní barva podle systému';

  @override
  String get incorrectTemperament => 'Nekompatibilní temperament';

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
      'Nový temperament vyžaduje nastavení referenční noty!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Nahrát';

  @override
  String captureDuration(int seconds) {
    return 'Doba nahrávání: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Žádné nahrávání';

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
  String get notationCarnatic => 'Carnatic';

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
  String get notationHindustani => 'Hindustani';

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
  String get notationByzantine => 'Byzantine';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Extended ¼ comma meantone';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Pure major 3rds, 15 notes';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Extended ¼ comma meantone';

  @override
  String get sensitivity => 'Sensitivity';

  @override
  String get deleteItems => 'Delete items';

  @override
  String get databaseEmptyShare => 'There are no items to share.';

  @override
  String get audioRecordPermissionRationale =>
      'Grant microphone access to start tuning.';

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
    return 'Writing wave file: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Did not write wave file.';

  @override
  String get instruments => 'Instruments';

  @override
  String get edit => 'Edit';

  @override
  String get copy => 'Copy';

  @override
  String get delete => 'Delete';

  @override
  String get temperaments => 'Temperaments';

  @override
  String get save => 'Save';

  @override
  String get temperamentEditor => 'Edit temperament';

  @override
  String get noteNumber => 'Number of notes';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Octave offset';

  @override
  String get ratio => 'ratio';

  @override
  String get temperamentName => 'Temperament name';

  @override
  String get temperamentAbbreviation => 'Abbreviation';

  @override
  String get temperamentDescription => 'Description';

  @override
  String get decreasingValueError =>
      'Value must be greater than the previous one.';

  @override
  String get missingNoteName => 'Missing note name.';

  @override
  String get missingValue => 'Missing cent or ratio value.';

  @override
  String get duplicateNoteName => 'Duplicate note name.';

  @override
  String get invalidValue => 'Invalid value.';

  @override
  String maximumValueExceeded(int max) {
    return 'Maximum value of $max exceeded.';
  }

  @override
  String get edoTemperaments => 'Equal temperaments';

  @override
  String get otherTemperaments => 'Other temperaments';

  @override
  String get customTemperaments => 'Custom temperaments';

  @override
  String get searchTemperamentsHint => 'Hledat ladění (např. 19-EDO, Čisté)...';

  @override
  String get notationVietnamese => 'Vietnamese';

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
  String get useDefault => 'Use default';

  @override
  String get detectFrequency => 'Detect frequency';

  @override
  String get stretch => 'Stretch';

  @override
  String get stretchTuning => 'Stretch tuning';

  @override
  String get noStretchTuning => 'No stretch tuning';

  @override
  String get stretchTuningOff => 'Stretch tuning is turned off.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback data (average)';

  @override
  String get name => 'Name';

  @override
  String get description => 'Description';

  @override
  String get stretchTuningEditor => 'Edit stretch tuning';

  @override
  String get stretchTuningInfo => 'Stretch tuning info';

  @override
  String get stretchedFrequency => 'Stretched frequency';

  @override
  String get inputIsNoNumber => 'Input is no valid number.';

  @override
  String get valueMustBeLargerZero => 'Value must be larger than zero.';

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
    return 'Stretched frequencies must be strictly increasing (previous value: $prev Hz, this value: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Scientific';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numbered';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Octave representation';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'System default';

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
  String get instrumentTuner => 'Ladička nástrojů';

  @override
  String get scientificTuner => 'Vědecká ladička';

  @override
  String get selectInstrument => 'Vybrat nástroj';

  @override
  String get referencePitchDialogTitle => 'Referenční výška tónu A4 (Hz)';

  @override
  String get unlock => 'Odemknout';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get dismiss => 'Zavřít';

  @override
  String get resetTo440hz => 'Obnovit 440 Hz';

  @override
  String get exportWav => 'Exportovat WAV';

  @override
  String recordingExported(String filename) {
    return 'Nahrávka exportována: $filename';
  }

  @override
  String get noRecordingData => 'Žádná data záznamu k exportu';

  @override
  String exportFailed(String error) {
    return 'Export se nezdařil: $error';
  }

  @override
  String get restoreAutoDetection => 'Obnovit automatickou detekci';

  @override
  String lockedString(String note) {
    return 'Uzamčená struna: $note';
  }

  @override
  String get italian => 'Italština';

  @override
  String get russian => 'Ruština';

  @override
  String get japanese => 'Japonština';

  @override
  String get portuguese => 'Portugalština';

  @override
  String get czech => 'Čeština';

  @override
  String get swedish => 'Švédština';

  @override
  String get spanish => 'Španělština';

  @override
  String get vietnamese => 'Vietnamština';

  @override
  String get keepScreenOnDesc => 'Zabraňuje vypnutí obrazovky během ladění';

  @override
  String get toleranceDesc =>
      'Prahová hodnota pro zelený indikátor přesnosti ladění';

  @override
  String get preferFlatDesc => 'Zobrazit posuvky jako béčka namísto křížků (♭)';

  @override
  String get chromaticAsStaffDesc =>
      'Zobrazit notovou osnovu v chromatickém režimu';

  @override
  String get sensitivityDesc =>
      'Prahová hodnota vstupní citlivosti pro detekci tónu';

  @override
  String get octaveJumpGateDesc =>
      'Eliminuje přechodové harmonické zdvojení při rozeznění';

  @override
  String get medianFilterDesc =>
      'Filtruje anomální jednosnímkové špičky výšky tónu';

  @override
  String get scientificModeDesc =>
      'Povolit zobrazení spektra FFT a korelační analýzy';

  @override
  String get numMovingAverageDesc =>
      'Vzorky klouzavého průměru pro vyhlazení odlehlých hodnot';

  @override
  String get windowSizeDesc => 'Délka vzorku analytické vyrovnávací paměti';

  @override
  String get overlapDesc => 'Překrytí po sobě jdoucích analytických oken';

  @override
  String get pitchHistoryDurationDesc =>
      'Časové okno zobrazené v historii výšky tónu';

  @override
  String get jumpToNewPitchDirect =>
      'Přejít přímo na novou zjištěnou výšku tónu';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Po $count podobných výsledcích výšky';
  }

  @override
  String get audioCaptureDesc =>
      'Kapacita vyrovnávací paměti exportu WAV (0s vypne tlačítko)';

  @override
  String get audioCaptureDisabled => 'Zakázáno';

  @override
  String get displayOnLockScreenDesc =>
      'Umožňuje ladičce běžet přes zamykací obrazovku';

  @override
  String get resetAllSettingsDesc => 'Obnovit výchozí tovární nastavení';

  @override
  String get aboutTunerDesc => 'Specifikace verze a architektury';

  @override
  String get resetSettingsConfirmTitle => 'Obnovit nastavení';

  @override
  String get resetSettingsConfirmMessage =>
      'Opravdu chcete obnovit všechna nastavení na tovární hodnoty? Tuto akci nelze vrátit zpět.';

  @override
  String get algorithmMpmDesc =>
      'Vysoká přesnost, robustní potlačení oktávových skoků pro struny.';

  @override
  String get algorithmTwmDesc =>
      'Harmonické spektrální přizpůsobení pro bohaté alikvotní tóny.';

  @override
  String get algorithmClassicDesc =>
      'Autokorelace založená na FFT s parabolickým proložením špiček.';

  @override
  String get algorithmJacobsenDesc =>
      'Vylepšená komplexní 3-binová fázová vokodérová interpolace.';

  @override
  String get algorithmPyinDesc =>
      'Sledování kandidátů Viterbiho cesty v časových rámcích.';

  @override
  String get weightingNone => 'Žádné (Lineární)';

  @override
  String get weightingNoneDesc =>
      'Nezatížené lineární zvukové frekvenční spektrum.';

  @override
  String get windowingTophatDesc =>
      'Bez okenního útlumu (nejvyšší frekvenční rozlišení).';

  @override
  String get windowingHammingDesc =>
      'Mírné potlačení postranních laloků (-42 dB útlum).';

  @override
  String get windowingHanningDesc =>
      'Hladké cos² okno se silným poklesem postranních laloků.';

  @override
  String get pureBlackOled => 'Čistá černá (OLED)';

  @override
  String get cancel => 'Zrušit';

  @override
  String get confirm => 'Potvrdit';

  @override
  String get actions => 'Akce';

  @override
  String get searchStretchTuningsHint => 'Hledat roztažená ladění...';

  @override
  String get deleteStretchTuning => 'Smazat roztažené ladění';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Opravdu chcete smazat \"$name\"?';
  }

  @override
  String get newStretchTuning => 'Nové roztažené ladění';

  @override
  String get noStretchPointsDefined =>
      'Nejsou definovány žádné body roztažení.\nKlepnutím na + přidejte bod.';

  @override
  String get editStretchPoint => 'Upravit bod roztažení';

  @override
  String get addStretchPoint => 'Přidat bod roztažení';

  @override
  String get frequencyHz => 'Frekvence (Hz)';

  @override
  String get stretchCents => 'Roztažení (Centy)';

  @override
  String get frequencyMustBeIncreasing => 'Musí být > předchozí';

  @override
  String get createNewStretchTuning => 'Vytvořit roztažené ladění';

  @override
  String get predefinedSection => 'VÝCHOZÍ';

  @override
  String get customSection => 'VLASTNÍ';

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
