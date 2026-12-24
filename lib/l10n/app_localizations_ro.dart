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
  String get appearance => 'Temă';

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
  String get equalTemperament12 => 'Temperament egal';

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
    return '$divisions-EDO';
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
  String get pureTuningAbbr => 'Pură';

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
      'Armură: un diez în plus sau un bemol în minus';

  @override
  String get keySignatureFlat =>
      'Armură: un bemol în plus sau un diez în minus';

  @override
  String get staffClef => 'Cheie';

  @override
  String get staffTargetShort => 'Țintă';

  @override
  String get staffCurrentShort => 'Actuală';

  @override
  String get staffDeviationShort => 'Abatere';

  @override
  String get staffClefGrand => 'Pian (sol și fa)';

  @override
  String get staffClefTreble => 'Cheia sol';

  @override
  String get staffClefTenor => 'Tenor (sol la octavă)';

  @override
  String get staffClefBass => 'Cheia fa';

  @override
  String get chromaticAsStaff => 'Acordor cromatic pe portativ';

  @override
  String get chromaticAsStaffSummary =>
      'Afișează nota țintă pe portativ în locul listei de note';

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
    return 'Înregistrarea audio nu este acceptată cu aceste setări (eroare $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Nu se poate accesa microfonul. Poate fi utilizat de altă aplicație.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Înregistrarea de la microfon a eșuat (eroare $error). Poate fi utilizată de altă aplicație.';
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
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numerotată';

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
  String get advancedAcousticDsp => 'DSP acustic avansat';

  @override
  String get pitchAlgorithm => 'Motor de detectare a înălțimii';

  @override
  String get pitchAlgorithmSummary =>
      'Selectează algoritmul principal (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorelare + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algoritm de bază ce combină autocorelarea temporală și vocoderul de fază FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpolare FFT complexă pe 3 benzi pentru a evita salturile de fază pe note acute.';

  @override
  String get pitchAlgoMpm => 'MPM (Metoda McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Funcție de diferență pătratică normalizată (NSDF) care previne erorile de octavă.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Potrivire armonică bidirecțională cu compensare a inarmonicității.';

  @override
  String get pitchAlgoPyin => 'pYIN (Urmărire probabilistică continuă)';

  @override
  String get pitchAlgoPyinDescription =>
      'Urmărire probabilistică multi-candidat cu netezire temporală.';

  @override
  String get octaveJumpGate => 'Filtru de salt de octavă la atac';

  @override
  String get octaveJumpGateSummary =>
      'Suprimă salturile tranzitorii de octavă la atacul sunetului.';

  @override
  String get medianFilter => 'Filtru median anti-jitter';

  @override
  String get medianFilterSummary =>
      'Aplică un filtru median ponderat cu 3 eșantioane înaintea mediei mobile.';

  @override
  String get acousticWeighting => 'Ponderare acustică';

  @override
  String get acousticWeightingSummary =>
      'Aplică curba A pentru a atenua brumul de 50/60 Hz și zgomotul ambiental.';

  @override
  String get acousticWeightingNone => 'Plană (Fără ponderare)';

  @override
  String get acousticWeightingNoneDescription =>
      'Răspuns în frecvență liniar fără filtrare.';

  @override
  String get acousticWeightingA => 'Ponderare A (Auz uman)';

  @override
  String get acousticWeightingADescription =>
      'Curba IEC 61672 A; atenuează puternic brumul grav (Recomandat).';

  @override
  String get acousticWeightingC => 'Ponderare C (Volum ridicat)';

  @override
  String get acousticWeightingCDescription =>
      'Curba standard C pentru niveluri ridicate de presiune acustică.';

  @override
  String get instrumentTuner => 'Acordor de instrumente';

  @override
  String get scientificTuner => 'Acordor științific';

  @override
  String get selectInstrument => 'Selectează instrumentul';

  @override
  String get referencePitchDialogTitle => 'Frecvență de referință La4 (Hz)';

  @override
  String get unlock => 'Deblochează';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get dismiss => 'Închide';

  @override
  String get resetTo440hz => 'Resetează 440 Hz';

  @override
  String get exportWav => 'Exportă WAV';

  @override
  String recordingExported(String filename) {
    return 'Înregistrare exportată: $filename';
  }

  @override
  String get noRecordingData => 'Nu există date de înregistrare de exportat';

  @override
  String exportFailed(String error) {
    return 'Export eșuat: $error';
  }

  @override
  String get restoreAutoDetection => 'Restabilește detectarea automată';

  @override
  String lockedString(String note) {
    return 'Coardă blocată: $note';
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
      'Împiedică oprirea ecranului în timpul acordării';

  @override
  String get toleranceDesc => 'Prag de precizie pentru indicatorul verde';

  @override
  String get preferFlatDesc =>
      'Afișează alterațiile ca bemoli (♭) în loc de diezi';

  @override
  String get chromaticAsStaffDesc =>
      'Afișează portativul muzical în modul cromatic';

  @override
  String get sensitivityDesc => 'Prag de câștig la intrare pentru detectare';

  @override
  String get octaveJumpGateDesc =>
      'Elimină dublările armonice tranzitorii la atac';

  @override
  String get medianFilterDesc =>
      'Filtrează vârfurile anomale dintr-un singur cadru';

  @override
  String get scientificModeDesc =>
      'Activează vederile de spectru FFT și autocorelare';

  @override
  String get numMovingAverageDesc =>
      'Număr de cadre pentru tamponul mediei mobile';

  @override
  String get windowSizeDesc => 'Lungimea ferestrei de analiză în eșantioane';

  @override
  String get pitchSearchFloor => 'Limita inferioară de căutare';

  @override
  String get overlapDesc => 'Suprapunerea ferestrelor de analiză consecutive';

  @override
  String get pitchHistoryDurationDesc =>
      'Fereastra temporală afișată în graficul de istoric';

  @override
  String get jumpToNewPitchDirect => 'Salt direct la noua înălțime';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'După $count rezultate similare';
  }

  @override
  String get audioCaptureDesc =>
      'Capacitatea tamponului WAV (0 s dezactivează exportul)';

  @override
  String get audioCaptureDisabled => 'Dezactivat';

  @override
  String get displayOnLockScreenDesc =>
      'Permite utilizarea acordorului pe ecranul blocat';

  @override
  String get resetAllSettingsDesc =>
      'Restabilește parametrii impliciți din fabrică';

  @override
  String get aboutTunerDesc => 'Versiune și specificații tehnice';

  @override
  String get resetSettingsConfirmTitle => 'Resetează setările';

  @override
  String get resetSettingsConfirmMessage =>
      'Sigur doriți să restabiliți toate setările implicite? Această acțiune este ireversibilă.';

  @override
  String get algorithmMpmDesc =>
      'Precizie ridicată și suprimare robustă a erorilor de octavă.';

  @override
  String get algorithmTwmDesc =>
      'Potrivire spectrală armonică pentru armonice complexe.';

  @override
  String get algorithmClassicDesc =>
      'Autocorelare FFT cu interpolare parabolică a vârfului.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolare complexă pe 3 benzi pentru vocoderul de fază.';

  @override
  String get algorithmPyinDesc =>
      'Urmărire probabilistică Viterbi între cadre.';

  @override
  String get weightingNone => 'Fără (Plană)';

  @override
  String get weightingNoneDesc => 'Spectru de frecvență liniar neponderat.';

  @override
  String get windowingTophatDesc =>
      'Fără fereastră de atenuare (rezoluție maximă).';

  @override
  String get windowingHammingDesc =>
      'Atenuare moderată a lobilor laterali (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Fereastră cos² lină cu atenuare laterală puternică.';

  @override
  String get pureBlackOled => 'Negru pur (OLED)';

  @override
  String get cancel => 'Anulează';

  @override
  String get confirm => 'Confirmă';

  @override
  String get actions => 'Acțiuni';

  @override
  String get searchStretchTuningsHint => 'Caută acordaje extinse...';

  @override
  String get deleteStretchTuning => 'Șterge acordajul extins';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Sigur doriți să ștergeți „$name”?';
  }

  @override
  String get newStretchTuning => 'Acordaj extins nou';

  @override
  String get noStretchPointsDefined =>
      'Niciun punct definit.\nAtingeți + pentru a adăuga.';

  @override
  String get editStretchPoint => 'Editează punctul';

  @override
  String get addStretchPoint => 'Adaugă punct';

  @override
  String get frequencyHz => 'Frecvență (Hz)';

  @override
  String get stretchCents => 'Extindere (Cenți)';

  @override
  String get frequencyMustBeIncreasing => 'Trebuie să fie > anterior';

  @override
  String get createNewStretchTuning => 'Creează acordaj extins';

  @override
  String get predefinedSection => 'PREDEFINITE';

  @override
  String get customSection => 'PERSONALIZATE';

  @override
  String get searchInstruments => 'Caută instrumente...';

  @override
  String get customInstruments => 'Instrumente personalizate';

  @override
  String get predefinedInstruments => 'Instrumente predefinite';

  @override
  String get newInstrument => 'Instrument nou';

  @override
  String get deleteInstrument => 'Șterge instrumentul';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Sigur doriți să ștergeți „$name”?';
  }

  @override
  String get instrumentNameEmpty => 'Numele instrumentului nu poate fi gol';

  @override
  String get addString => 'Adaugă coardă';

  @override
  String get deleteString => 'Șterge coardă';

  @override
  String get selectIcon => 'Selectează pictograma';

  @override
  String get duplicate => 'Duplică';

  @override
  String get guitarDropD => 'Chitară 6 corzi (Drop D)';

  @override
  String get guitarDadgad => 'Chitară 6 corzi (DADGAD)';

  @override
  String get guitarOpenD => 'Chitară 6 corzi (Open D)';

  @override
  String get guitarOpenG => 'Chitară 6 corzi (Open G)';

  @override
  String get banjo => 'Banjo 5 corzi';

  @override
  String get mandolin => 'Mandolină';

  @override
  String get viola => 'Violă';

  @override
  String get uiSection => 'Interfață și aspect';

  @override
  String get waveformStrokeWidth => 'Grosimea liniei undei';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Grosimea liniei graficului de înălțime: $width px';
  }

  @override
  String get aboutApp => 'Despre';

  @override
  String get aboutAppSummary =>
      'Versiune, cod sursă, licență și notificări terțe';

  @override
  String get appDescription =>
      'Acordor cromatic multiplatformă de înaltă precizie cu algoritmi DSP avansați și temperamente istorice.';

  @override
  String get version => 'Versiune';

  @override
  String get sourceCode => 'Depozit cod sursă';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licență';

  @override
  String get licenseGpl => 'Licență Publică Generală GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Licență Publică Generală GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Licențe terțe';

  @override
  String get thirdPartyLicensesSummary =>
      'Licențe open-source și notificări privind drepturile de autor';

  @override
  String get viewDetails => 'Vezi detalii';

  @override
  String get notationSettings => 'Sistem de notație';

  @override
  String get notationSettingsSummary =>
      'Convenții ale numelor de note și stiluri de octavă';

  @override
  String get octaveNotation => 'Notație octavă';

  @override
  String get notationStandard => 'Standard (Regională)';

  @override
  String get notationStandardDesc =>
      'Nume regionale (do-re-mi-fa-sol-la-si sau C-D-E-...)';

  @override
  String get notationInternationalDesc =>
      'Nume latine internaționale cu B (niciodată H)';

  @override
  String get notationSolfegeDesc => 'Silabe fixe (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Notație carnatică clasică Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Notație hindustană clasică Swara cu variante Komal și Tivra';

  @override
  String get notationByzantineDesc =>
      'Nume liturgice bizantine tradiționale (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Nume tradiționale vietnameze ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Științifică (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Notație științifică acustică cu indice întreg de octavă';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Notație clasică Helmholtz cu apostrofuri și indici';

  @override
  String get mpmParams => 'Parametri algoritm MPM';

  @override
  String get mpmCutoffClarity => 'Prag de claritate';

  @override
  String get mpmCutoffClaritySummary =>
      'Pragul diferenței pătratice normalizate pentru periodicitate';

  @override
  String get mpmPeakThresholdRatio => 'Raport prag de vârf';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Fracțiunea maximului pentru acceptarea vârfurilor subarmonice';

  @override
  String get twmParams => 'Parametri algoritm TWM';

  @override
  String get twmMaxHarmonics => 'Nr. max armonice evaluate';

  @override
  String get twmMaxHarmonicsSummary =>
      'Numărul de vârfuri armonice comparate cu fundamentala';

  @override
  String get twmInharmonicity => 'Inarmonicitatea corzii (B)';

  @override
  String get twmInharmonicitySummary =>
      'Coeficientul de dispersie al corzilor rigide pentru piane și clavecine';

  @override
  String get twmMaxMismatchError => 'Prag max. eroare de nepotrivire';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Pragul de respingere pentru modele spectrale nepotrivite';

  @override
  String get staffDisplaySettings => 'Opțiuni afișare portativ';

  @override
  String get showStaffTargetNote => 'Arată nota țintă pe portativ';

  @override
  String get showStaffTargetNoteSummary =>
      'Afișează nota de referință pe portativul clasic';

  @override
  String get showStaffCurrentNote => 'Arată înălțimea curentă pe portativ';

  @override
  String get showStaffCurrentNoteSummary =>
      'Afișează înălțimea măsurată în timp real pe portativ';

  @override
  String get information => 'Informații';

  @override
  String get importAndAnalyzeAudio => 'Importă și analizează audio';

  @override
  String get importAudioTitle => 'Importă audio pentru analiză';

  @override
  String get selectAudioSourcePrompt =>
      'Selectați o sursă audio pentru analiza offline:';

  @override
  String get chooseAudioFileTitle => 'Alegeți fișier audio de pe dispozitiv...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Decodare și analiză audio...';

  @override
  String get audioDecodingNoticeTitle => 'Notificare decodare audio';

  @override
  String failedToLoadAudio(String error) {
    return 'Încărcarea audio a eșuat: $error\n\nFormate acceptate: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Instantaneu WAV salvat: $target ($bytes octeți)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Nu există încă audio capturat pentru export';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Salvarea fișierului WAV a eșuat: $error';
  }

  @override
  String get audioPitchAnalysis => 'Analiza înălțimii audio';

  @override
  String get reanalyzeAudio => 'Reanalizează audio';

  @override
  String get analyze => 'Analizează';

  @override
  String get changeAlgorithmWeighting => 'Schimbă algoritmul / ponderarea';

  @override
  String get openAnotherAudioFile => 'Deschide alt fișier audio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Reanalizarea audio a eșuat: $error';
  }

  @override
  String get playAction => 'Redă';

  @override
  String get pauseAction => 'Pauză';

  @override
  String get muteAction => 'Dezactivează sunetul';

  @override
  String get unmuteAction => 'Activează sunetul';

  @override
  String framesCount(int count) {
    return '$count cadre';
  }

  @override
  String samplesCount(int count) {
    return '$count eșantioane';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Gamă: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Acordor acustic de înaltă precizie';

  @override
  String get scaleIntervals => 'Intervalele gamei';

  @override
  String get noteColumn => 'Notă';

  @override
  String get centsColumn => 'Cenți';

  @override
  String get ratioColumn => 'Raport';

  @override
  String get centsOffsetColumn => 'Deviație (cenți)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervale trepte gamă (Cenți)';

  @override
  String get harmonicFrequencyRatios => 'Raporturi armonice de frecvență';

  @override
  String get commaLegend =>
      'PC = Comă pitagoreică (531441/524288), SC = Comă sintonică (81/80), S = Schismă (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Tonică: $root';
  }

  @override
  String get fifthColumn => 'Cvintă';

  @override
  String get modificationColumn => 'Modificare';

  @override
  String get offsetColumn => 'Deviație';

  @override
  String fifthIndex(int index) {
    return 'Cvinta $index';
  }

  @override
  String get closingGap => 'Eroare de închidere';

  @override
  String get closingFifthFC => 'F – C (închidere)';

  @override
  String get importScl => 'Importă .scl';

  @override
  String get exportScl => 'Exportă .scl';

  @override
  String get exportSclTitle => 'Exportă Scala (.scl)';

  @override
  String get newCustomTemperament => 'Temperament personalizat nou';

  @override
  String get invalidSclFile => 'Fișier Scala (.scl) invalid.';

  @override
  String failedToImportScl(String error) {
    return 'Importul .scl a eșuat: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Exportul .scl a eșuat: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Ștergeți temperamentul personalizat „$name”?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count trepte pe octavă';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Trebuie să fie > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Editează numele notei #$index';
  }

  @override
  String get noteNameLabel => 'Nume notă';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Introduceți numărul de trepte pe octavă ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Introduceți un număr';

  @override
  String get invalidInteger => 'Întreg invalid';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Trebuie să fie între $min și $max';
  }

  @override
  String get invalidStretchTuningFile => 'Fișier de acordaj extins invalid.';

  @override
  String importedStretchName(int index) {
    return 'Acordaj extins importat $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Importul acordajelor extinse a eșuat: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Exportul acordajelor extinse a eșuat: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exportă acordajele extinse personalizate';

  @override
  String get importStretchTunings => 'Importă acordaje extinse';

  @override
  String get frequencyRequired => 'Frecvența este obligatorie';

  @override
  String get mustBePositiveNumber => 'Trebuie să fie un număr pozitiv';

  @override
  String get mustBeMax50000Hz => 'Trebuie să fie <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frecvența există deja';

  @override
  String get stretchRequired => 'Extinderea este obligatorie';

  @override
  String get mustBeValidNumber => 'Trebuie să fie un număr valid';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Trebuie să fie între -1200 și +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Octava $octave';
  }

  @override
  String get standardPresets => 'Presetări standard';

  @override
  String get preset440Concert => '440 Hz (Concert)';

  @override
  String get preset442Symphony => '442 Hz (Simfonic)';

  @override
  String get preset415Baroque => '415 Hz (Baroc)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Format numeric invalid';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frecvența trebuie să fie mai mare ca zero';

  @override
  String get invalidInstrumentFile => 'Fișier de instrument invalid.';

  @override
  String failedToImportInstruments(String error) {
    return 'Importul instrumentelor a eșuat: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Exportul instrumentelor a eșuat: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportă instrumentele personalizate';

  @override
  String get importInstruments => 'Importă instrumente';

  @override
  String get allSemitonesChromatic => 'Toate semitonurile (Cromatic)';

  @override
  String get customInstrumentDefaultName => 'Instrument personalizat';

  @override
  String stringsPreviewCount(int count) {
    return 'Previzualizare corzi ($count corzi)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Înălțimea corzii $index: $note';
  }

  @override
  String get accidentalLabel => 'Alterație: ';

  @override
  String get naturalAccidental => 'Becar (♮)';

  @override
  String get sharpAccidental => 'Diez (♯)';

  @override
  String get flatAccidental => 'Bemol (♭)';

  @override
  String get octaveLabel => 'Octavă: ';

  @override
  String get selectClef => 'Selectează cheia';

  @override
  String get microphoneSilentMuted =>
      'Intrarea microfonului este mută (verificați comutatorul hardware).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Permisiunea pentru microfon a fost refuzată permanent. Deschideți Setările.';

  @override
  String get temperamentEditorTitle => 'Editor temperament';

  @override
  String get numberOfNotesTitle => 'Număr de note';

  @override
  String get deleteLabel => 'Șterge';

  @override
  String get editLabel => 'Editează';

  @override
  String get oscilloscope => 'Osciloscop';

  @override
  String get shareFile => 'Partajează';

  @override
  String failedToShare(String error) {
    return 'Partajarea a eșuat: $error';
  }

  @override
  String get showQuickSettingsBar => 'Afișează bara de jos';

  @override
  String get showQuickSettingsBarDesc =>
      'Afișează jos scurtăturile pentru nota de referință, temperament, alterații și acordaj extins';

  @override
  String get scientificSections => 'Secțiuni acordor științific';

  @override
  String get scientificSectionsDesc =>
      'Activează sau reordonează panourile în acordorul științific';

  @override
  String get scientificSectionSpectrum => 'Spectru de frecvență (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Autocorelație / Osciloscop';

  @override
  String get scientificSectionPitchHistory => 'Istoric înălțime';

  @override
  String get scientificSectionNoteStaff => 'Portativ muzical';

  @override
  String get microphoneAccessTitle => 'Acces la microfon';

  @override
  String get insufficientAudioForPitch =>
      'Nu sunt suficiente eșantioane audio pentru analiza înălțimii.';

  @override
  String get playbackUnavailable =>
      'Redarea audio nu este disponibilă. Puteți consulta în continuare analiza.';

  @override
  String get scrollStringsToCenter => 'Centrează corzile';

  @override
  String get scrollToNextMatchingString =>
      'Treci la următoarea coardă potrivită';

  @override
  String get pitchHistoryNoteSpacing => 'Spațierea graficului de înălțime';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Ajustați spațierea verticală între note pe grafic';

  @override
  String get pitchHistoryExponentialScale =>
      'Scară reală de înălțime (exponențială)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Folosiți axa liniară a frecvenței cu spațiere exponențială';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Viteză';

  @override
  String get metroBeatNote => 'Notă bătaie';

  @override
  String get metroSixteenth => 'Șaisprezecime';

  @override
  String get metroEighth => 'Optime';

  @override
  String get metroQuarter => 'Pătrime';

  @override
  String get metroBeatsPerMinute => 'Bătăi pe minut';

  @override
  String get metroSound => 'Sunet';

  @override
  String get metroNoteValue => 'Valoare notă';

  @override
  String get metroRhythm => 'Ritm';

  @override
  String get metroSpeedIncrement => 'Incrementare de viteză';

  @override
  String get metroSpeedLimits => 'Limite de viteză';

  @override
  String get metroMinimumSpeed => 'Viteza minimă';

  @override
  String get metroMaximumSpeed => 'Viteza maximă';

  @override
  String get metroSpeedChangingSensitivity => 'Sensibilitate schimbare viteză';

  @override
  String get metroTapIn => 'Bate';

  @override
  String get metroAlternate => 'Alternare';

  @override
  String get metroBounce => 'Salt';

  @override
  String get metroBlink => 'Clipire';

  @override
  String get metroTickVisualization => 'Vizualizare bătaie';

  @override
  String get metroMinimize => 'Minimizează';

  @override
  String get metroMaximize => 'Maximizează';

  @override
  String get metroOff => 'Fără';

  @override
  String metroLineN(int count) {
    return 'Linia $count';
  }

  @override
  String get metroAddNoteline => 'Adaugă linie notă';

  @override
  String metroNSelected(int count) {
    return '$count selectate';
  }

  @override
  String get metroReset => 'Resetează';

  @override
  String get metroVolume => 'Volum';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Volum, $percent %';
  }

  @override
  String get metroMoveLeft => 'Mută la stânga';

  @override
  String get metroMoveRight => 'Mută la dreapta';

  @override
  String get metroMoveDown => 'Mută în jos';

  @override
  String get metroMoveUp => 'Mută în sus';

  @override
  String get metroBaseDrum => 'Tobă bas';

  @override
  String get metroSnare => 'Tobă mică';

  @override
  String get metroSticks => 'Bețe';

  @override
  String get metroWoodblock => 'Bloc de lemn';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Fus-cinel';

  @override
  String get metroNoteRest => 'Pauză';

  @override
  String get metroPlaybackError =>
      'Metronomul nu poate porni. Încearcă din nou.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de pași pe cm',
      few: '$count pași pe cm',
      one: '$count pas pe cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Selectează sau deselectează linia';

  @override
  String get metroSaveError => 'Nu s-au putut salva setările metronomului.';

  @override
  String get metroTuning => 'Acordare';

  @override
  String get metroAddEffect => 'Adaugă efect';

  @override
  String get metroRandomMute => 'Surzire note aleatorie';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Surzire note aleatorie, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probabilitatea de a fi surde: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notele sunt mereu surde';

  @override
  String get metroNoNotesMuted => 'Notele sunt mereu sonore';

  @override
  String get metroStartAtNthCycle => 'Începe la ciclul';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Începe la ciclul: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Valoarea trebuie să fie mai mare de zero.';

  @override
  String get metroModifyBpm => 'Schimbare bpm';

  @override
  String get metroChangeBy => 'Schimbă cu';

  @override
  String get metroEvery => 'La fiecare';

  @override
  String get metroCycles => 'cicluri';

  @override
  String get metroStopAt => 'Oprește la';

  @override
  String get metroStopPlaybackAtLimit => 'Oprește redarea la limită';

  @override
  String get metroPlaybackStopsAtLimit => 'Redarea se oprește la limită';

  @override
  String get metroLimitReached => 'Limită atinsă';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Oprește la $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm la fiecare $count de cicluri',
      few: '$delta bpm la fiecare $count cicluri',
      one: '$delta bpm la fiecare ciclu',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Schimbarea ($delta bpm) nu este un multiplu al pasului configurat ($step bpm). Tempoul va fi rotunjit.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Limita ($limit bpm) este în afara intervalului configurat ($minimum–$maximum bpm) și nu poate fi atinsă.';
  }

  @override
  String get metroStopPlayback => 'Oprește redarea';

  @override
  String get metroCyclesUntilStop => 'Cicluri până la oprire';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Cicluri până la oprire: $count';
  }

  @override
  String get metroTapAutoStart => 'Pornire automată';

  @override
  String get metroPlayAfterTaps => 'Redă după numărul de bătăi';

  @override
  String metroTapCount(int count) {
    return 'Bate ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Redă după $count de bătăi',
      few: 'Redă după $count bătăi',
      one: 'Redă după $count bătaie',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Bate pentru acuratețe ($count)';
  }

  @override
  String get metroStopwatch => 'Cronometru';

  @override
  String get metroTakeTime => 'Cronometrează';

  @override
  String get metroCountBars => 'Numără măsurile';

  @override
  String get metroCountBeats => 'Numără bătăile';

  @override
  String metroTimeInterval(String seconds) {
    return 'Interval de timp: $seconds s';
  }

  @override
  String get metroSecondsWord => 'secunde';

  @override
  String get metroBars => 'măsuri';

  @override
  String get metroBeats => 'bătăi';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scenă';

  @override
  String get metroScenes => 'Scene';

  @override
  String get metroSceneName => 'Nume scenă';

  @override
  String get metroSaveScene => 'Salvează scena';

  @override
  String get metroSaveAs => 'Salvează ca…';

  @override
  String get metroEditScene => 'Editează scena';

  @override
  String get metroCopyScene => 'Copiază scena';

  @override
  String get metroNewScene => 'Nouă';

  @override
  String get metroNoScenes => 'Momentan nu există scene salvate.';

  @override
  String get metroCompactView => 'Vizualizare compactă';

  @override
  String get metroDetailedView => 'Vizualizare detaliată';

  @override
  String get metroFollowTheme => 'Urmează tema principală';

  @override
  String get metroPreviousScene => 'Scena anterioară';

  @override
  String get metroNextScene => 'Scena următoare';

  @override
  String metroLoadScenes(int count) {
    return 'Scene încărcate: $count';
  }

  @override
  String get metroShareScenes => 'Partajează elementele';

  @override
  String get metroExportScenes => 'Salvează elementele în fișier';

  @override
  String get metroImportScenes => 'Încarcă elemente din fișier';

  @override
  String get metroNoScenesToSave => 'Nu există elemente de salvat.';

  @override
  String get metroNoScenesToShare => 'Nu există elemente de partajat.';

  @override
  String get metroSceneWriteFailed => 'A eșuat scrierea elementelor în fișier';

  @override
  String get metroSounds => 'Sunete';

  @override
  String get metroPercussion => 'Percuție';

  @override
  String get metroSineWaves => 'Sinusoide';

  @override
  String get metroSoundEditor => 'Editor sunet';

  @override
  String get metroChooseSound => 'Alege sunet';

  @override
  String get metroOpenFile => 'Deschide fișier';

  @override
  String get metroBuiltInSound => 'Alege sunetul încorporat';

  @override
  String get metroBankName => 'Nume banc de sunet';

  @override
  String get metroCopyNoun => 'Copiază';

  @override
  String get metroSine => 'Sinusoidă';

  @override
  String get metroDuration => 'Durată';

  @override
  String get metroSoundLoading => 'Se încarcă …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Scurtat la $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importat $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Încărcarea fișierului a eșuat.';

  @override
  String get metroVibrationDuration => 'Durata vibrației';

  @override
  String get metroAudition => 'Ascultă sunetul';

  @override
  String get metroCreateBank => 'Creează banc de sunet';

  @override
  String get metroVisualization => 'Vizualizare';

  @override
  String get metroDelayVisualEffects => 'Întârzierea efectelor vizuale';

  @override
  String get metroSpeedSelection => 'Alegerea tempoului';

  @override
  String get metroVibration => 'Vibrații';

  @override
  String get metroVibratingNotes => 'Vibrații la fiecare notă';

  @override
  String get metroVibrationStrength => 'Intensitatea vibrațiilor';

  @override
  String get metroVibrationDelay => 'Întârzierea vibrațiilor';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Rata de eșantionare';

  @override
  String get metroQueue => 'Memorie tampon audio';

  @override
  String get metroTranslations => 'Traduceri';

  @override
  String get metroAudioApi => 'API audio';
}
