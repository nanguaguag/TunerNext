// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appName => 'Acordor';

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
  String get windowingFunction => 'Funcție pentru fereastră';

  @override
  String get windowHamming => 'Fereastră Hamming';

  @override
  String get windowHann => 'Fereastră Hann';

  @override
  String get noWindow => 'Fără funcție de fereastră';

  @override
  String get appearance => 'Aspect';

  @override
  String get darkAppearance => 'Aspect întunecat';

  @override
  String get lightAppearance => 'Aspect luminos';

  @override
  String get systemAppearance => 'Aspectul urmează setările de sistem';

  @override
  String get darkAppearanceShort => 'Întunecat';

  @override
  String get lightAppearanceShort => 'Luminos';

  @override
  String get systemAppearanceShort => 'Automat';

  @override
  String get settings => 'Setări';

  @override
  String get overlap => 'Suprapunere fereastră';

  @override
  String get windowSize => 'Mărime fereastră';

  @override
  String get minimumFrequency => 'Frecvența minimă: ';

  @override
  String get pitchHistoryDuration => 'Durata istoricului de înălțime';

  @override
  String get pitchHistoryNumFaultyValues => 'Sari la o nouă înălțime';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'După $count de rezultate similare',
      one: 'Sari direct la noua înălțime',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Medie mobilă';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media ultimelor $count de rezultate',
      one: 'Fără calcularea mediei',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Despre';

  @override
  String aboutMessage(String version) {
    return 'Aplicație acordare\nVersiune: $version\nLicență: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Resetează toate setările';

  @override
  String get resetSettingsPrompt => 'Dorești să resetezi toate setările?';

  @override
  String get yes => 'Da';

  @override
  String get no => 'Nu';

  @override
  String get autocorrelation => 'autocorelare';

  @override
  String get pitchHistory => 'istoric înălțimi';

  @override
  String get spectrum => 'spectru';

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
  String get keepScreenOn => 'Ține ecranul aprins';

  @override
  String get displayOnLockScreen => 'Afișează pe ecranul de blocare';

  @override
  String get samples => 'eșantioane';

  @override
  String get scientificMode => 'Mod științific';

  @override
  String get toleranceInCents => 'Toleranță';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Expert';

  @override
  String get basic => 'De bază';

  @override
  String get others => 'Altele';

  @override
  String get chromatic => 'Cromatic';

  @override
  String get guitarEadgbe => 'Chitară cu 6 coarde';

  @override
  String get bassEadg => 'Chitară bas cu 4 coarde';

  @override
  String get bassBeadg => 'Chitară bas cu 5 coarde';

  @override
  String get ukuleleGcea => 'Ukulele';

  @override
  String get cNoteName => 'do';

  @override
  String get dNoteName => 're';

  @override
  String get eNoteName => 'mi';

  @override
  String get fNoteName => 'fa';

  @override
  String get gNoteName => 'sol';

  @override
  String get aNoteName => 'la';

  @override
  String get bNoteName => 'si';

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
  String get notation => 'Notație';

  @override
  String get notationRegional => 'Regională';

  @override
  String get notationRegionalDescription => 'do-re-mi-…-si';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Internațională';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Vioară';

  @override
  String get abort => 'Anulează';

  @override
  String get instrumentName => 'Nume instrument';

  @override
  String get addNote => 'Adaugă nota';

  @override
  String get deleteNote => 'Șterge nota';

  @override
  String get latelyDetectedNotes => 'Ultimele tonuri detectate';

  @override
  String get done => 'Realizat';

  @override
  String get editInstrument => 'Editează instrument';

  @override
  String get predefinedItems => 'Implicit';

  @override
  String get customItem => 'Personalizat';

  @override
  String fileEmpty(String filename) {
    return 'Fișierul este gol: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Fișierul este invalid: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de elemente șterse',
      one: '$count element șters',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Anulează';

  @override
  String get pickIcon => 'Alege pictogramă';

  @override
  String copyExtension(String name) {
    return '$name (copie)';
  }

  @override
  String get failedToArchiveItems => 'A eșuat scrierea elementelor în fișier';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se scriu $count de elemente în „$filename”.',
      one: 'Se scrie $count element în „$filename”.',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Nu exsită elemente ce pot fi salvate.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se încarcă $count de instrumente',
      one: 'Se încarcă $count instrument',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se încarcă $count de temperamente',
      one: 'Se încarcă $count temperament',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se încarcă $count de acordaje întinse',
      one: 'Se încarcă $count acordaj întins',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Înlocuiește lista curentă';

  @override
  String get prependCurrentList => 'Adaugă la începutul listei curente';

  @override
  String get appendCurrentList => 'Adaugă la sfârșitul listei curente';

  @override
  String get share => 'Partajează elementele';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se partajează $count de elemente',
      one: 'Se partajează $count element',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Încarcă elemente din fișier';

  @override
  String get saveToDisk => 'Salvează elementele în fișier';

  @override
  String get preferFlat => 'Preferă ♭ în loc de ♯';

  @override
  String get violaCgda => 'Violă';

  @override
  String get celloCgda => 'Violoncel';

  @override
  String get doubleBassEadg => 'Contrabas';

  @override
  String get equalTemperament12 => 'Equal temperament';

  @override
  String equalTemperamentX(int divisions) {
    return 'Temperament egal $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de note per octavă',
      one: '$count notă per octavă',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Acordaj pitagorean';

  @override
  String get pythagoreanTuningAbbr => 'Pitagorean';

  @override
  String get pureTuning => 'Acordaj just';

  @override
  String get pureTuningDesc => 'Limită de 5, gamă asimetrică';

  @override
  String get pureTuningAbbr => 'Just';

  @override
  String get quarterCommaMeanTone => 'Ton mediu de ¼ comă';

  @override
  String get quarterCommaMeanToneDesc => 'Terțe majore pure';

  @override
  String get quarterCommaMeanToneAbbr => 'Ton mediu de ¼ comă';

  @override
  String get thirdCommaMeanTone => 'Ton mediu de ⅓ comă';

  @override
  String get thirdCommaMeanToneDesc => 'Terțe minore pure';

  @override
  String get thirdCommaMeanToneAbbr => 'Ton mediu de ⅓ comă';

  @override
  String get fifthCommaMeanTone => 'Ton mediu de ⅕ comă';

  @override
  String get fifthCommaMeanToneDesc => 'Semitonuri diatonice pure';

  @override
  String get fifthCommaMeanToneAbbr => 'Ton mediu de ⅕ comă';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Diviziuni de ¼ comă';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Diviziuni de ⅓ comă';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Alte diviziuni de ¼ comă';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Septenariu';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'O comă sintonică';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'diviziuni de ½ comă sintonică';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'diviziuni de ¼ comă sintonică';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Pentru un sat, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Pentru un oraș mic, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Pentru un oraș mare, 1732';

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
  String get referenceFrequency => 'Frecvență de referință';

  @override
  String get referenceNote => 'Notă de referință';

  @override
  String get frequency => 'Frecvență';

  @override
  String get temperament => 'Temperament';

  @override
  String get rootNote => 'Notă de bază';

  @override
  String get testTuning => 'Acordaj de test';

  @override
  String get details => 'Detalii';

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
      'pC: comă pitagoreană, 531441⁄524288\nsC: comă sintonică 81⁄80\nsch: schismă, 32805⁄32768';

  @override
  String get circleOfFifths => 'Cadran tonal';

  @override
  String get setDefault => 'Resetează la implicit';

  @override
  String get acknowledged => 'Am înțeles';

  @override
  String get blackNightMode => 'Fundal negru în modul întunecat';

  @override
  String get systemColorAccents => 'Accente de culoare din sistem';

  @override
  String get incorrectTemperament => 'Temperament incompatibil!';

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
      'Noul temperament necesită adaptarea notei de referință!';

  @override
  String get commaSeparator => ',';

  @override
  String get capture => 'Capturare';

  @override
  String captureDuration(int seconds) {
    return 'Durată capturare: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Capturare dezactivată';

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
  String get notationCarnatic => 'Carnatică';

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
  String get notationHindustani => 'Hindustană';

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
  String get notationByzantine => 'Bizantină';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Ton mediu extins de ¼ comă';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Terțe majore pure, 15 note';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Ton mediu extins de ¼ comă';

  @override
  String get sensitivity => 'Sensibilitate';

  @override
  String get deleteItems => 'Șterge elementele';

  @override
  String get databaseEmptyShare => 'Nu există elemente de partajat.';

  @override
  String get audioRecordPermissionRationale =>
      'Permite accesul la microfon pentru a începe acordarea.';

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
    return 'Se scrie fișierul wave: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Nu s-a scris fișierul wave.';

  @override
  String get instruments => 'Instrumente';

  @override
  String get edit => 'Editează';

  @override
  String get copy => 'Copiază';

  @override
  String get delete => 'Șterge';

  @override
  String get temperaments => 'Temperamente';

  @override
  String get save => 'Salvează';

  @override
  String get temperamentEditor => 'Editează temperament';

  @override
  String get noteNumber => 'Numărul de note';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Decalaj octavă';

  @override
  String get ratio => 'raport';

  @override
  String get temperamentName => 'Nume temperament';

  @override
  String get temperamentAbbreviation => 'Abreviere';

  @override
  String get temperamentDescription => 'Descriere';

  @override
  String get decreasingValueError =>
      'Valoarea trebuie să fie mai mare decât anterioara.';

  @override
  String get missingNoteName => 'Nume notă lipsă.';

  @override
  String get missingValue => 'Valoare cenți sau raport lipsă.';

  @override
  String get duplicateNoteName => 'Nume notă duplicat.';

  @override
  String get invalidValue => 'Valoare invalidă.';

  @override
  String maximumValueExceeded(int max) {
    return 'S-a depășit valoarea maximă de $max.';
  }

  @override
  String get edoTemperaments => 'Temperamente egale';

  @override
  String get otherTemperaments => 'Alte temperamente';

  @override
  String get customTemperaments => 'Temperamente personalizate';

  @override
  String get searchTemperamentsHint =>
      'Caută temperamente (ex. 19-EDO, Pur)...';

  @override
  String get notationVietnamese => 'Vietnameză';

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
  String get useDefault => 'Folosește implicitul';

  @override
  String get detectFrequency => 'Detectează frecvența';

  @override
  String get stretch => 'Întinde';

  @override
  String get stretchTuning => 'Acordaj întins';

  @override
  String get noStretchTuning => 'Fără acordaj întins';

  @override
  String get stretchTuningOff => 'Acordajul întins este oprit.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Date Railsback (medie)';

  @override
  String get name => 'Nume';

  @override
  String get description => 'Descriere';

  @override
  String get stretchTuningEditor => 'Editează acordaj întins';

  @override
  String get stretchTuningInfo => 'Informații acordaj întins';

  @override
  String get stretchedFrequency => 'Frecvență întinsă';

  @override
  String get inputIsNoNumber => 'Numărul introdus nu este valid.';

  @override
  String get valueMustBeLargerZero =>
      'Valoarea trebuie să fie mai mare ca zero.';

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
    return 'Frecvențele întinse trebuie să fie strict crescătoare (valoarea anterioară: $prev Hz, această valoare: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Științifică';

  @override
  String get octaveNotationScientificDescription => '… do¹ do² do³ do⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… Do, Do do do\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numeric';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… Do₁ Do do do¹ …';

  @override
  String get octaveRepresentation => 'Reprezentarea octavei';

  @override
  String get language => 'Limbă';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Implicit sistem';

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
  String get instrumentTuner => 'Acordor instrumente';

  @override
  String get scientificTuner => 'Acordor științific';

  @override
  String get selectInstrument => 'Selectează instrumentul';

  @override
  String get referencePitchDialogTitle => 'Înălțime de referință A4 (Hz)';

  @override
  String get unlock => 'Deblocare';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get dismiss => 'Ignoră';

  @override
  String get resetTo440hz => 'Resetează la 440 Hz';

  @override
  String get exportWav => 'Exportă WAV';

  @override
  String recordingExported(String filename) {
    return 'Înregistrare exportată: $filename';
  }

  @override
  String get noRecordingData => 'Nu există date de înregistrare pentru export';

  @override
  String exportFailed(String error) {
    return 'Export eșuat: $error';
  }

  @override
  String get restoreAutoDetection => 'Restaurează detectarea automată';

  @override
  String lockedString(String note) {
    return 'Coardă blocată: $note';
  }

  @override
  String get italian => 'Italiană';

  @override
  String get russian => 'Rusă';

  @override
  String get japanese => 'Japoneză';

  @override
  String get portuguese => 'Portugheză';

  @override
  String get czech => 'Cehă';

  @override
  String get swedish => 'Suedeză';

  @override
  String get spanish => 'Spaniolă';

  @override
  String get vietnamese => 'Vietnameză';

  @override
  String get keepScreenOnDesc =>
      'Previne stingerea ecranului în timpul acordării';

  @override
  String get toleranceDesc =>
      'Prag de toleranță pentru indicatorul verde de acordaj';

  @override
  String get preferFlatDesc =>
      'Afișează alterațiile ca bemol în loc de diez (♭)';

  @override
  String get chromaticAsStaffDesc => 'Afișează portativul în modul cromatic';

  @override
  String get sensitivityDesc =>
      'Prag de sensibilitate la intrare pentru detecție';

  @override
  String get octaveJumpGateDesc =>
      'Elimină atacurile tranzitorii de dublare armonică';

  @override
  String get medianFilterDesc =>
      'Filtrează vârfurile anomale izolate de frecvență';

  @override
  String get scientificModeDesc =>
      'Activează spectrul FFT și analizele de corelație';

  @override
  String get numMovingAverageDesc =>
      'Puncte de medie mobilă pentru eliminarea valorilor aberante';

  @override
  String get windowSizeDesc => 'Dimensiunea eșantionului bufferului de analiză';

  @override
  String get overlapDesc => 'Suprapunerea cadrelor consecutive de analiză';

  @override
  String get pitchHistoryDurationDesc =>
      'Fereastra de timp afișată pe graficul istoricului';

  @override
  String get jumpToNewPitchDirect =>
      'Trecere directă la noua frecvență detectată';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'După $count frecvențe similare';
  }

  @override
  String get audioCaptureDesc =>
      'Capacitate buffer export WAV (0s dezactivează butonul)';

  @override
  String get audioCaptureDisabled => 'Dezactivat';

  @override
  String get displayOnLockScreenDesc =>
      'Permite acordorului să rămână activ pe ecranul blocat';

  @override
  String get resetAllSettingsDesc =>
      'Restabilește parametrii impliciți din fabrică';

  @override
  String get aboutTunerDesc => 'Specificații despre versiune și arhitectură';

  @override
  String get resetSettingsConfirmTitle => 'Resetare setări';

  @override
  String get resetSettingsConfirmMessage =>
      'Sigur doriți să resetați toate setările la valorile din fabrică? Această acțiune este ireversibilă.';

  @override
  String get algorithmMpmDesc =>
      'Precizie înaltă, suprimare robustă a salturilor de octavă.';

  @override
  String get algorithmTwmDesc =>
      'Potrivire spectrală armonică pentru armonice bogate/inarmonice.';

  @override
  String get algorithmClassicDesc =>
      'Autocorelație bazată pe FFT cu ajustare parabolică a vârfurilor.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolare avansată vocoder de fază cu 3 bin-uri complexe.';

  @override
  String get algorithmPyinDesc =>
      'Urmărire a candidaților prin algoritmul Viterbi în timp.';

  @override
  String get weightingNone => 'Fără (Liniar)';

  @override
  String get weightingNoneDesc => 'Spectru audio liniar neponderat.';

  @override
  String get windowingTophatDesc =>
      'Fără atenuare (rezoluție maximă în frecvență).';

  @override
  String get windowingHammingDesc =>
      'Atenuare moderată a lobilor laterali (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Fereastră cos² lină cu atenuare puternică a lobilor.';

  @override
  String get pureBlackOled => 'Negru Pur (OLED)';

  @override
  String get cancel => 'Anulare';

  @override
  String get confirm => 'Confirmare';

  @override
  String get actions => 'Acțiuni';

  @override
  String get searchStretchTuningsHint => 'Caută acordaje întinse...';

  @override
  String get deleteStretchTuning => 'Șterge acordajul întins';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Sigur doriți să ștergeți \"$name\"?';
  }

  @override
  String get newStretchTuning => 'Acordaj întins nou';

  @override
  String get noStretchPointsDefined =>
      'Niciun punct de întindere definit.\nApasă + pentru a adăuga.';

  @override
  String get editStretchPoint => 'Editează punctul de întindere';

  @override
  String get addStretchPoint => 'Adaugă punct de întindere';

  @override
  String get frequencyHz => 'Frecvență (Hz)';

  @override
  String get stretchCents => 'Întindere (Cenți)';

  @override
  String get frequencyMustBeIncreasing => 'Trebuie să fie > decât precedenta';

  @override
  String get createNewStretchTuning => 'Creează acordaj întins';

  @override
  String get predefinedSection => 'PREDEFINIT';

  @override
  String get customSection => 'PERSONALIZAT';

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
