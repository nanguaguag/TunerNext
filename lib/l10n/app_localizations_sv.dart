// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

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
  String get windowingFunction => 'Fönsterfunktion';

  @override
  String get windowHamming => 'Hammingfönster';

  @override
  String get windowHann => 'Hannfönster';

  @override
  String get noWindow => 'Ingen fönsterfunktion';

  @override
  String get appearance => 'Tema';

  @override
  String get darkAppearance => 'Mörkt utseende';

  @override
  String get lightAppearance => 'Ljust utseende';

  @override
  String get systemAppearance => 'Utseendet följer systeminställningarna';

  @override
  String get darkAppearanceShort => 'Mörkt';

  @override
  String get lightAppearanceShort => 'Ljust';

  @override
  String get systemAppearanceShort => 'Automatiskt';

  @override
  String get settings => 'Inställningar';

  @override
  String get overlap => 'Fönsteröverlappning';

  @override
  String get windowSize => 'Fönsterstorlek';

  @override
  String get minimumFrequency => 'Minsta frekvens: ';

  @override
  String get pitchHistoryDuration => 'Längd på tonhöjdshistorik';

  @override
  String get pitchHistoryNumFaultyValues => 'Hoppa till ny tonhöjd';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Efter $count liknande tonhöjdsresultat',
      one: 'Hoppa direkt till nytt tonhöjdsresultat',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Glidande medelvärde';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Medelvärde över $count tonhöjdsresultat',
      one: 'Ingen medelvärdesbildning',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Om';

  @override
  String aboutMessage(String version) {
    return 'Tuner-app\nVersion: $version\nLicens: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Återställ alla inställningar';

  @override
  String get resetSettingsPrompt =>
      'Vill du verkligen återställa alla inställningar?';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nej';

  @override
  String get autocorrelation => 'autokorrelation';

  @override
  String get pitchHistory => 'tonhöjdshistorik';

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
  String get keepScreenOn => 'Håll skärmen på';

  @override
  String get displayOnLockScreen => 'Visa på låsskärmen';

  @override
  String get samples => 'sampler';

  @override
  String get scientificMode => 'Vetenskapligt läge';

  @override
  String get toleranceInCents => 'Tolerans';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Expert';

  @override
  String get basic => 'Grundläggande';

  @override
  String get others => 'Övriga';

  @override
  String get chromatic => 'Kromatisk';

  @override
  String get guitarEadgbe => '6-strängad gitarr';

  @override
  String get bassEadg => '4-strängad bas';

  @override
  String get bassBeadg => '5-strängad bas';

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
  String get notation => 'Notering';

  @override
  String get notationRegional => 'Regional';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Internationell';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Fiol';

  @override
  String get abort => 'Avbryt';

  @override
  String get instrumentName => 'Instrumentnamn';

  @override
  String get addNote => 'Lägg till ton';

  @override
  String get deleteNote => 'Ta bort ton';

  @override
  String get latelyDetectedNotes => 'Senast identifierade toner';

  @override
  String get done => 'Klar';

  @override
  String get editInstrument => 'Redigera instrument';

  @override
  String get predefinedItems => 'Standard';

  @override
  String get customItem => 'Anpassat';

  @override
  String fileEmpty(String filename) {
    return 'Filen är tom: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Filen är ogiltig: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objekt togs bort',
      one: '$count objekt togs bort',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Ångra';

  @override
  String get pickIcon => 'Välj ikon';

  @override
  String copyExtension(String name) {
    return '$name (kopia)';
  }

  @override
  String get failedToArchiveItems => 'Kunde inte skriva objekt till fil';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skriver $count objekt till \\\"$filename\\\".',
      one: 'Skriver $count objekt till \\\"$filename\\\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Det finns inga objekt som kan sparas.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Läser in $count instrument',
      one: 'Läser in $count instrument',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Läser in $count tempereringar',
      one: 'Läser in $count temperering',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Läser in $count sträckta stämningar',
      one: 'Läser in $count sträckt stämning',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Ersätt aktuell lista';

  @override
  String get prependCurrentList => 'Lägg före aktuell lista';

  @override
  String get appendCurrentList => 'Lägg till efter aktuell lista';

  @override
  String get share => 'Dela objekt';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delar $count objekt',
      one: 'Delar $count objekt',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Läs in objekt från fil';

  @override
  String get saveToDisk => 'Spara objekt till fil';

  @override
  String get preferFlat => 'Föredra ♭ framför ♯';

  @override
  String get violaCgda => 'Altfiol';

  @override
  String get celloCgda => 'Cello';

  @override
  String get doubleBassEadg => 'Kontrabas';

  @override
  String get equalTemperament12 => 'Liksvävande temperatur';

  @override
  String equalTemperamentX(int divisions) {
    return 'Liksvävande temperatur $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count toner per oktav',
      one: '$count ton per oktav',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Pythagoreisk stämning';

  @override
  String get pythagoreanTuningAbbr => 'Pythagoreisk';

  @override
  String get pureTuning => 'Ren stämning';

  @override
  String get pureTuningDesc => '5-gräns, asymmetrisk skala';

  @override
  String get pureTuningAbbr => 'Ren';

  @override
  String get quarterCommaMeanTone => '¼-komma medelton';

  @override
  String get quarterCommaMeanToneDesc => 'Rena stora terser';

  @override
  String get quarterCommaMeanToneAbbr => '¼-komma medelton';

  @override
  String get thirdCommaMeanTone => '⅓-komma medelton';

  @override
  String get thirdCommaMeanToneDesc => 'Rena små terser';

  @override
  String get thirdCommaMeanToneAbbr => '⅓-komma medelton';

  @override
  String get fifthCommaMeanTone => '⅕-komma medelton';

  @override
  String get fifthCommaMeanToneDesc => 'Rena diatoniska halvtoner';

  @override
  String get fifthCommaMeanToneAbbr => '⅕-komma medelton';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => '¼-kommadelningssystem';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => '⅓-kommadelningssystem';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Andra ¼-kommadelningssystem';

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
  String get kirnberger1Desc => 'En syntonisk komma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ syntoniska kommadelningar';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ syntoniska kommadelningar';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'För en by, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'För en liten stad, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'För en stor stad, 1732';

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
  String get referenceFrequency => 'Referensfrekvens';

  @override
  String get referenceNote => 'Referenston';

  @override
  String get frequency => 'Frekvens';

  @override
  String get temperament => 'Temperering';

  @override
  String get rootNote => 'Grundton';

  @override
  String get testTuning => 'Testa stämning';

  @override
  String get details => 'Detaljer';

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
      'pC: Pythagoreisk komma, 531441⁄524288\nsC: Syntonisk komma, 81⁄80\nsch: Schisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Kvintcirkeln';

  @override
  String get setDefault => 'Återställ till standard';

  @override
  String get acknowledged => 'Bekräftat';

  @override
  String get blackNightMode => 'Svart bakgrund i mörkt läge';

  @override
  String get systemColorAccents => 'Färgaccenter från systemet';

  @override
  String get incorrectTemperament => 'Inkompatibel temperering!';

  @override
  String get keySignatureSharp =>
      'Fasta förtecken: ett korsförtecken mer eller ett b-förtecken mindre';

  @override
  String get keySignatureFlat =>
      'Fasta förtecken: ett b-förtecken mer eller ett korsförtecken mindre';

  @override
  String get staffClef => 'Klav';

  @override
  String get staffTargetShort => 'Mål';

  @override
  String get staffCurrentShort => 'Aktuell';

  @override
  String get staffDeviationShort => 'Avvikelse';

  @override
  String get staffClefGrand => 'Piano (g- och f-klav)';

  @override
  String get staffClefTreble => 'G-klav';

  @override
  String get staffClefTenor => 'Tenorklav (oktav-g-klav)';

  @override
  String get staffClefBass => 'F-klav';

  @override
  String get chromaticAsStaff => 'Kromatisk stämapparat med notsystem';

  @override
  String get chromaticAsStaffSummary =>
      'Visa måltonen på ett notsystem i stället för listan';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Ny temperering kräver anpassning av referenstonen!';

  @override
  String get commaSeparator => ',';

  @override
  String get capture => 'Spela in';

  @override
  String captureDuration(int seconds) {
    return 'Inspelningstid: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Inaktivera inspelning';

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
  String get notationCarnatic => 'Karnatisk';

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
  String get notationHindustani => 'Hindustansk';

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
  String get notationByzantine => 'Bysantinsk';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Utökad ¼-komma medelton';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Rena stora terser, 15 toner';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Utökad ¼-komma medelton';

  @override
  String get sensitivity => 'Känslighet';

  @override
  String get deleteItems => 'Ta bort objekt';

  @override
  String get databaseEmptyShare => 'Det finns inga objekt att dela.';

  @override
  String get audioRecordPermissionRationale =>
      'Ge mikrofonåtkomst för att börja stämma.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Ljudinspelning stöds inte med aktuella inställningar (fel $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Kan inte komma åt mikrofonen. En annan app kan använda den.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Inspelning från mikrofonen misslyckades (fel $error). En annan app kan använda den.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Skriver vågfil: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Skrev inte vågfil.';

  @override
  String get instruments => 'Instrument';

  @override
  String get edit => 'Redigera';

  @override
  String get copy => 'Kopiera';

  @override
  String get delete => 'Ta bort';

  @override
  String get temperaments => 'Tempereringar';

  @override
  String get save => 'Spara';

  @override
  String get temperamentEditor => 'Redigera temperering';

  @override
  String get noteNumber => 'Antal toner';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Oktavförskjutning';

  @override
  String get ratio => 'förhållande';

  @override
  String get temperamentName => 'Tempereringsnamn';

  @override
  String get temperamentAbbreviation => 'Förkortning';

  @override
  String get temperamentDescription => 'Beskrivning';

  @override
  String get decreasingValueError => 'Värdet måste vara större än föregående.';

  @override
  String get missingNoteName => 'Tonens namn saknas.';

  @override
  String get missingValue => 'Cent- eller förhållandevärde saknas.';

  @override
  String get duplicateNoteName => 'Dubblett av tonnamn.';

  @override
  String get invalidValue => 'Ogiltigt värde.';

  @override
  String maximumValueExceeded(int max) {
    return 'Maximivärdet $max överskreds.';
  }

  @override
  String get edoTemperaments => 'Liksvävande temperaturer';

  @override
  String get otherTemperaments => 'Övriga temperaturer';

  @override
  String get customTemperaments => 'Egna temperaturer';

  @override
  String get searchTemperamentsHint =>
      'Sök temperaturer (t.ex. 19-EDO, Ren)...';

  @override
  String get notationVietnamese => 'Vietnamesisk';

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
  String get useDefault => 'Använd standard';

  @override
  String get detectFrequency => 'Identifiera frekvens';

  @override
  String get stretch => 'Sträckning';

  @override
  String get stretchTuning => 'Sträckt stämning';

  @override
  String get noStretchTuning => 'Ingen sträckt stämning';

  @override
  String get stretchTuningOff => 'Sträckt stämning är avstängd.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback-data (medelvärde)';

  @override
  String get name => 'Namn';

  @override
  String get description => 'Beskrivning';

  @override
  String get stretchTuningEditor => 'Redigera sträckt stämning';

  @override
  String get stretchTuningInfo => 'Information om sträckt stämning';

  @override
  String get stretchedFrequency => 'Sträckt frekvens';

  @override
  String get inputIsNoNumber => 'Indata är inte ett giltigt tal.';

  @override
  String get valueMustBeLargerZero => 'Värdet måste vara större än noll.';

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
    return 'Sträckta frekvenser måste vara strikt ökande (föregående värde: $prev Hz, detta värde: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Vetenskaplig';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numrerad';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Oktavrepresentation';

  @override
  String get language => 'Språk';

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
  String get advancedAcousticDsp => 'Avancerad akustisk DSP';

  @override
  String get pitchAlgorithm => 'Tonhöjdsalgoritm';

  @override
  String get pitchAlgorithmSummary =>
      'Välj kärnalgoritm för frekvensspårning (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autokorrelation + Vokoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Basalgoritm som kombinerar tidsautokorrelation och FFT-fasvokoder.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Fasvokoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      '3-bins komplex FFT-interpolering för att undvika fashopp på höga toner.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      'Normaliserad kvadratdifferensfunktion (NSDF) med förstatoppsval mot oktavfel.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Dubbelriktad övertonsmatchning med inharmonicitetskompensation.';

  @override
  String get pitchAlgoPyin => 'pYIN (Probabilistisk kontinuerlig spårning)';

  @override
  String get pitchAlgoPyinDescription =>
      'Probabilistisk flerkandidatspårning med tidsutjämning.';

  @override
  String get octaveJumpGate => 'Oktavhoppsspärr vid ansats';

  @override
  String get octaveJumpGateSummary =>
      'Undertrycker tillfälliga oktavhopp vid ansatsen.';

  @override
  String get medianFilter => 'Anti-jitter-medianfilter';

  @override
  String get medianFilterSummary =>
      'Tillämpar ett 3-punkters medianfilter före glidande medelvärde.';

  @override
  String get acousticWeighting => 'Akustisk vägning';

  @override
  String get acousticWeightingSummary =>
      'A-vägning dämpar 50/60 Hz nätbrum och omgivande buller.';

  @override
  String get acousticWeightingNone => 'Rak (Ingen vägning)';

  @override
  String get acousticWeightingNoneDescription =>
      'Linjärt frekvenssvar utan filtrering.';

  @override
  String get acousticWeightingA => 'A-vägning (Mänsklig hörsel)';

  @override
  String get acousticWeightingADescription =>
      'IEC 61672 A-kurva; dämpar lågfrekvent brum kraftigt (Rekommenderas).';

  @override
  String get acousticWeightingC => 'C-vägning (Hög ljudnivå)';

  @override
  String get acousticWeightingCDescription =>
      'Standard C-kurva för höga ljudtrycksnivåer.';

  @override
  String get instrumentTuner => 'Instrumentstämning';

  @override
  String get scientificTuner => 'Vetenskaplig stämning';

  @override
  String get selectInstrument => 'Välj instrument';

  @override
  String get referencePitchDialogTitle => 'Referensfrekvens A4 (Hz)';

  @override
  String get unlock => 'Lås upp';

  @override
  String get retry => 'Försök igen';

  @override
  String get dismiss => 'Stäng';

  @override
  String get resetTo440hz => 'Återställ 440 Hz';

  @override
  String get exportWav => 'Exportera WAV';

  @override
  String recordingExported(String filename) {
    return 'Inspelning exporterad: $filename';
  }

  @override
  String get noRecordingData => 'Inga inspelningsdata att exportera';

  @override
  String exportFailed(String error) {
    return 'Export misslyckades: $error';
  }

  @override
  String get restoreAutoDetection => 'Återställ automatisk detektering';

  @override
  String lockedString(String note) {
    return 'Låst sträng: $note';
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
  String get keepScreenOnDesc => 'Förhindrar att skärmen släcks under stämning';

  @override
  String get toleranceDesc => 'Gränsvärde för grön noggrannhetsindikator';

  @override
  String get preferFlatDesc =>
      'Visa förtecken som sänkningar (♭) i stället för höjningar';

  @override
  String get chromaticAsStaffDesc =>
      'Visa notsystem i kromatiskt instrumentläge';

  @override
  String get sensitivityDesc =>
      'Ingångsförstärkningströskel för tonhöjdsdetektering';

  @override
  String get octaveJumpGateDesc =>
      'Eliminerar tillfälliga övertonsdubbleringar vid ansats';

  @override
  String get medianFilterDesc => 'Filtrerar enstaka avvikande bildrutespetsar';

  @override
  String get scientificModeDesc =>
      'Aktivera vyer för FFT-spektrum och autokorrelation';

  @override
  String get numMovingAverageDesc => 'Antal prover i utjämningsbufferten';

  @override
  String get windowSizeDesc => 'Analysbuffertens längd i samplingar';

  @override
  String get pitchSearchFloor => 'Nedre sökgräns';

  @override
  String get overlapDesc =>
      'Överlappning mellan på varandra följande analysfönster';

  @override
  String get pitchHistoryDurationDesc =>
      'Tidsfönster i tonhöjdshistorikdiagrammet';

  @override
  String get jumpToNewPitchDirect => 'Hoppa direkt till ny tonhöjd';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Efter $count liknande resultat';
  }

  @override
  String get audioCaptureDesc =>
      'Buffertkapacitet för WAV-export (0 s inaktiverar)';

  @override
  String get audioCaptureDisabled => 'Inaktiverad';

  @override
  String get displayOnLockScreenDesc =>
      'Låter stämapparaten vara aktiv på låsskärmen';

  @override
  String get resetAllSettingsDesc => 'Återställ fabriksinställningar';

  @override
  String get aboutTunerDesc => 'Version och tekniska specifikationer';

  @override
  String get resetSettingsConfirmTitle => 'Återställ inställningar';

  @override
  String get resetSettingsConfirmMessage =>
      'Vill du återställa alla inställningar till standardvärdena? Detta kan inte ångras.';

  @override
  String get algorithmMpmDesc =>
      'Hög precision och robust undertryckning av oktavfel.';

  @override
  String get algorithmTwmDesc =>
      'Harmonisk spektralmatchning för rika övertoner.';

  @override
  String get algorithmClassicDesc =>
      'FFT-baserad autokorrelation med parabolisk toppanpassning.';

  @override
  String get algorithmJacobsenDesc =>
      'Förbättrad komplex 3-bins fasvokoderinterpolering.';

  @override
  String get algorithmPyinDesc =>
      'Viterbi-spårning av sannolikhetsväg över tidsramar.';

  @override
  String get weightingNone => 'Ingen (Rak)';

  @override
  String get weightingNoneDesc => 'Ovägt linjärt ljudfrekvensspektrum.';

  @override
  String get windowingTophatDesc =>
      'Ingen fönsterdämpning (högsta frekvensupplösning).';

  @override
  String get windowingHammingDesc => 'Måttlig sidolobsdämpning (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Mjukt cos²-fönster med stark sidolobsdämpning.';

  @override
  String get pureBlackOled => 'Heltsvart (OLED)';

  @override
  String get cancel => 'Avbryt';

  @override
  String get confirm => 'Bekräfta';

  @override
  String get actions => 'Åtgärder';

  @override
  String get searchStretchTuningsHint => 'Sök sträckta stämningar...';

  @override
  String get deleteStretchTuning => 'Ta bort sträckt stämning';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Vill du ta bort ”$name”?';
  }

  @override
  String get newStretchTuning => 'Ny sträckt stämning';

  @override
  String get noStretchPointsDefined =>
      'Inga punkter definierade.\nTryck på + för att lägga till.';

  @override
  String get editStretchPoint => 'Redigera punkt';

  @override
  String get addStretchPoint => 'Lägg till punkt';

  @override
  String get frequencyHz => 'Frekvens (Hz)';

  @override
  String get stretchCents => 'Sträckning (Cent)';

  @override
  String get frequencyMustBeIncreasing => 'Måste vara > föregående';

  @override
  String get createNewStretchTuning => 'Skapa sträckt stämning';

  @override
  String get predefinedSection => 'FÖRDEFINIERADE';

  @override
  String get customSection => 'EGNA';

  @override
  String get searchInstruments => 'Sök instrument...';

  @override
  String get customInstruments => 'Egna instrument';

  @override
  String get predefinedInstruments => 'Fördefinierade instrument';

  @override
  String get newInstrument => 'Nytt instrument';

  @override
  String get deleteInstrument => 'Ta bort instrument';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Vill du ta bort ”$name”?';
  }

  @override
  String get instrumentNameEmpty => 'Instrumentets namn får inte vara tomt';

  @override
  String get addString => 'Lägg till sträng';

  @override
  String get deleteString => 'Ta bort sträng';

  @override
  String get selectIcon => 'Välj ikon';

  @override
  String get duplicate => 'Duplicera';

  @override
  String get guitarDropD => '6-strängad gitarr (Drop D)';

  @override
  String get guitarDadgad => '6-strängad gitarr (DADGAD)';

  @override
  String get guitarOpenD => '6-strängad gitarr (Open D)';

  @override
  String get guitarOpenG => '6-strängad gitarr (Open G)';

  @override
  String get banjo => '5-strängad banjo';

  @override
  String get mandolin => 'Mandolin';

  @override
  String get viola => 'Altfiol';

  @override
  String get uiSection => 'Gränssnitt & utseende';

  @override
  String get waveformStrokeWidth => 'Vågformens linjebredd';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Linjebredd för tonhöjdskurvan: $width px';
  }

  @override
  String get aboutApp => 'Om';

  @override
  String get aboutAppSummary =>
      'Version, källkod, licens och tredjepartsnotiser';

  @override
  String get appDescription =>
      'Högprecisions plattformsoberoende kromatisk stämapparat med avancerade DSP-algoritmer och historiska temperaturer.';

  @override
  String get version => 'Version';

  @override
  String get sourceCode => 'Källkodsförråd';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licens';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Tredjepartslicenser';

  @override
  String get thirdPartyLicensesSummary =>
      'Licenser för öppen källkod och upphovsrätt';

  @override
  String get viewDetails => 'Visa detaljer';

  @override
  String get notationSettings => 'Notationssystem';

  @override
  String get notationSettingsSummary =>
      'Konventioner för tonnamn och oktavstilar';

  @override
  String get octaveNotation => 'Oktavnotation';

  @override
  String get notationStandard => 'Standard (Regional)';

  @override
  String get notationStandardDesc =>
      'Regionala tonnamn (C, D, E, F, G, A, B/H beroende på språk)';

  @override
  String get notationInternationalDesc =>
      'Internationella latinska namn med B (aldrig H)';

  @override
  String get notationSolfegeDesc =>
      'Fast Do-solmisation (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Klassisk sydindisk Swara-notation (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Klassisk nordindisk Swara-notation med Komal och Tivra';

  @override
  String get notationByzantineDesc =>
      'Traditionella bysantinska liturgiska namn (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Traditionella vietnamesiska ngũ cung-tonnamn (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Vetenskaplig (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Akustisk vetenskaplig notation med heltalsindex';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Klassisk Helmholtz-notation med primtecken och index';

  @override
  String get mpmParams => 'MPM-algoritmparametrar';

  @override
  String get mpmCutoffClarity => 'Klarhetströskel';

  @override
  String get mpmCutoffClaritySummary =>
      'Tröskel för normaliserad kvadratdifferens vid periodicitet';

  @override
  String get mpmPeakThresholdRatio => 'Topptröskelförhållande';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Andel av maxtoppen för att godkänna subharmoniska toppar';

  @override
  String get twmParams => 'TWM-algoritmparametrar';

  @override
  String get twmMaxHarmonics => 'Max utvärderade övertoner';

  @override
  String get twmMaxHarmonicsSummary =>
      'Antal övertonstoppar som jämförs med grundtonskandidaten';

  @override
  String get twmInharmonicity => 'Stränginharmonicitet (B)';

  @override
  String get twmInharmonicitySummary =>
      'Dispersionskoefficient för stela strängar i pianon och cembalon';

  @override
  String get twmMaxMismatchError => 'Max felmarginal för missanpassning';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Avvisningsgräns för omatchade spektralmönster';

  @override
  String get staffDisplaySettings => 'Visningsalternativ för notsystem';

  @override
  String get showStaffTargetNote => 'Visa målton på notsystemet';

  @override
  String get showStaffTargetNoteSummary =>
      'Visa referensnoten i det klassiska notsystemet';

  @override
  String get showStaffCurrentNote => 'Visa aktuell tonhöjd på notsystemet';

  @override
  String get showStaffCurrentNoteSummary =>
      'Visa uppmätt live-tonhöjd på notsystemet';

  @override
  String get information => 'Information';

  @override
  String get importAndAnalyzeAudio => 'Importera & analysera ljud';

  @override
  String get importAudioTitle => 'Importera ljud för analys';

  @override
  String get selectAudioSourcePrompt => 'Välj en ljudkälla för offlineanalys:';

  @override
  String get chooseAudioFileTitle => 'Välj ljudfil från enheten...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Avkodar och analyserar ljud...';

  @override
  String get audioDecodingNoticeTitle => 'Meddelande om ljudavkodning';

  @override
  String failedToLoadAudio(String error) {
    return 'Kunde inte läsa in ljud: $error\n\nFormat som stöds: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV-ögonblicksbild sparad: $target ($bytes byte)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Inget inspelat ljud tillgängligt att exportera ännu';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Kunde inte spara WAV-fil: $error';
  }

  @override
  String get audioPitchAnalysis => 'Ljudtonhöjdsanalys';

  @override
  String get reanalyzeAudio => 'Analysera om ljud';

  @override
  String get analyze => 'Analysera';

  @override
  String get changeAlgorithmWeighting => 'Ändra algoritm / vägning';

  @override
  String get openAnotherAudioFile => 'Öppna en annan ljudfil';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Kunde inte analysera om ljudet: $error';
  }

  @override
  String get playAction => 'Spela';

  @override
  String get pauseAction => 'Pausa';

  @override
  String get muteAction => 'Tysta';

  @override
  String get unmuteAction => 'Slå på ljud';

  @override
  String framesCount(int count) {
    return '$count bildrutor';
  }

  @override
  String samplesCount(int count) {
    return '$count samplingar';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Skala: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Högprecisions akustisk stämapparat';

  @override
  String get scaleIntervals => 'Skalintervall';

  @override
  String get noteColumn => 'Ton';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Förhållande';

  @override
  String get centsOffsetColumn => 'Cent-avvikelse';

  @override
  String get scaleDegreeIntervalsCents => 'Skalstegsintervall (Cent)';

  @override
  String get harmonicFrequencyRatios => 'Harmoniska frekvensförhållanden';

  @override
  String get commaLegend =>
      'PC = Pythagoreiskt komma (531441/524288), SC = Syntoniskt komma (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Grundton: $root';
  }

  @override
  String get fifthColumn => 'Kvint';

  @override
  String get modificationColumn => 'Modifiering';

  @override
  String get offsetColumn => 'Avvikelse';

  @override
  String fifthIndex(int index) {
    return 'Kvint $index';
  }

  @override
  String get closingGap => 'Slutningsavvikelse';

  @override
  String get closingFifthFC => 'F – C (slut)';

  @override
  String get importScl => 'Importera .scl';

  @override
  String get exportScl => 'Exportera .scl';

  @override
  String get exportSclTitle => 'Exportera Scala (.scl)';

  @override
  String get newCustomTemperament => 'Ny egen temperatur';

  @override
  String get invalidSclFile => 'Ogiltig Scala-fil (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Kunde inte importera .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Kunde inte exportera .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Ta bort egen temperatur ”$name”?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count steg per oktav';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Måste vara > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Redigera tonnamn #$index';
  }

  @override
  String get noteNameLabel => 'Tonnamn';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Ange antal skalsteg per oktav ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Ange ett tal';

  @override
  String get invalidInteger => 'Ogiltigt heltal';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Måste vara mellan $min och $max';
  }

  @override
  String get invalidStretchTuningFile => 'Ogiltig fil för sträckt stämning.';

  @override
  String importedStretchName(int index) {
    return 'Importerad sträckning $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Import av sträckta stämningar misslyckades: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Export av sträckta stämningar misslyckades: $error';
  }

  @override
  String get exportCustomStretchTunings => 'Exportera egna sträckta stämningar';

  @override
  String get importStretchTunings => 'Importera sträckta stämningar';

  @override
  String get frequencyRequired => 'Frekvens krävs';

  @override
  String get mustBePositiveNumber => 'Måste vara ett positivt tal';

  @override
  String get mustBeMax50000Hz => 'Måste vara <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frekvensen finns redan';

  @override
  String get stretchRequired => 'Sträckning krävs';

  @override
  String get mustBeValidNumber => 'Måste vara ett giltigt tal';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Måste vara mellan -1200 och +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Oktav $octave';
  }

  @override
  String get standardPresets => 'Standardförval';

  @override
  String get preset440Concert => '440 Hz (Konsert)';

  @override
  String get preset442Symphony => '442 Hz (Symfoni)';

  @override
  String get preset415Baroque => '415 Hz (Barock)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Ogiltigt talformat';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frekvensen måste vara större än noll';

  @override
  String get invalidInstrumentFile => 'Ogiltig instrumentfil.';

  @override
  String failedToImportInstruments(String error) {
    return 'Import av instrument misslyckades: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Export av instrument misslyckades: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportera egna instrument';

  @override
  String get importInstruments => 'Importera instrument';

  @override
  String get allSemitonesChromatic => 'Alla halvtoner (Kromatisk)';

  @override
  String get customInstrumentDefaultName => 'Eget instrument';

  @override
  String stringsPreviewCount(int count) {
    return 'Strängförhandsvisning ($count strängar)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Tonhöjd för sträng $index: $note';
  }

  @override
  String get accidentalLabel => 'Förtecken: ';

  @override
  String get naturalAccidental => 'Återställning (♮)';

  @override
  String get sharpAccidental => 'Kors (♯)';

  @override
  String get flatAccidental => 'Be (♭)';

  @override
  String get octaveLabel => 'Oktav: ';

  @override
  String get selectClef => 'Välj klav';

  @override
  String get microphoneSilentMuted =>
      'Mikrofoningången är tyst (kontrollera tystningsknappen).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Mikrofonbehörighet nekades permanent. Öppna Inställningar.';

  @override
  String get temperamentEditorTitle => 'Tempereringsredigerare';

  @override
  String get numberOfNotesTitle => 'Antal toner';

  @override
  String get deleteLabel => 'Ta bort';

  @override
  String get editLabel => 'Redigera';

  @override
  String get oscilloscope => 'Oscilloskop';

  @override
  String get shareFile => 'Dela';

  @override
  String failedToShare(String error) {
    return 'Det gick inte att dela: $error';
  }

  @override
  String get showQuickSettingsBar => 'Visa nedre fält';

  @override
  String get showQuickSettingsBarDesc =>
      'Visa genvägar för referenston, temperering, förtecken och sträckt stämning längst ned';

  @override
  String get scientificSections => 'Sektioner i vetenskaplig stämmare';

  @override
  String get scientificSectionsDesc =>
      'Aktivera eller ändra ordning på paneler i vetenskaplig stämmare';

  @override
  String get scientificSectionSpectrum => 'Frekvensspektrum (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autokorrelation / Oscilloskop';

  @override
  String get scientificSectionPitchHistory => 'Tonhöjdshistorik';

  @override
  String get scientificSectionNoteStaff => 'Notsystem';

  @override
  String get microphoneAccessTitle => 'Mikrofonåtkomst';

  @override
  String get insufficientAudioForPitch =>
      'För få ljudsamplar för tonhöjdsanalys.';

  @override
  String get playbackUnavailable =>
      'Ljuduppspelning är inte tillgänglig. Du kan fortfarande granska analysen.';

  @override
  String get scrollStringsToCenter => 'Centrera strängarna';

  @override
  String get scrollToNextMatchingString => 'Gå till nästa matchande sträng';

  @override
  String get pitchHistoryNoteSpacing => 'Avstånd i tonhöjdsdiagram';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Justera vertikalt avstånd mellan toner i tonhöjdsdiagrammet';

  @override
  String get pitchHistoryExponentialScale =>
      'Verklig tonhöjdsskala (exponentiell)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Använd linjär frekvensaxel så att tonavståndet växer exponentiellt';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Taktenhet';

  @override
  String get metroSixteenth => 'Sextondelsnot';

  @override
  String get metroEighth => 'Åttondelsnot';

  @override
  String get metroQuarter => 'Fjärdedelsnot';

  @override
  String get metroBeatsPerMinute => 'Slag per minut';

  @override
  String get metroSound => 'Ljud';

  @override
  String get metroNoteValue => 'Notvärde';

  @override
  String get metroRhythm => 'Rytm';

  @override
  String get metroSpeedIncrement => 'Temposteg';

  @override
  String get metroSpeedLimits => 'Tempogränser';

  @override
  String get metroMinimumSpeed => 'Lägsta tempo';

  @override
  String get metroMaximumSpeed => 'Högsta tempo';

  @override
  String get metroSpeedChangingSensitivity => 'Känslighet för tempoändring';

  @override
  String get metroTapIn => 'Slå takten';

  @override
  String get metroAlternate => 'Växla';

  @override
  String get metroBounce => 'Studsa';

  @override
  String get metroBlink => 'Blinka';

  @override
  String get metroTickVisualization => 'Visa taktslag';

  @override
  String get metroMinimize => 'Minimera';

  @override
  String get metroMaximize => 'Maximera';

  @override
  String get metroOff => 'Av';

  @override
  String metroLineN(int count) {
    return 'Rad $count';
  }

  @override
  String get metroAddNoteline => 'Lägg till notrad';

  @override
  String metroNSelected(int count) {
    return '$count markerade';
  }

  @override
  String get metroReset => 'Återställ';

  @override
  String get metroVolume => 'Volym';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Volym, $percent %';
  }

  @override
  String get metroMoveLeft => 'Flytta åt vänster';

  @override
  String get metroMoveRight => 'Flytta åt höger';

  @override
  String get metroMoveDown => 'Flytta nedåt';

  @override
  String get metroMoveUp => 'Flytta uppåt';

  @override
  String get metroBaseDrum => 'Bastrumma';

  @override
  String get metroSnare => 'Virveltrumma';

  @override
  String get metroSticks => 'Trumpinnar';

  @override
  String get metroWoodblock => 'Träblock';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Paus';

  @override
  String get metroPlaybackError =>
      'Det gick inte att starta metronomen. Försök igen.';

  @override
  String metroStepsPerCm(int count) {
    return '$count steg per cm';
  }

  @override
  String get metroSelection => 'Markera eller avmarkera raden';

  @override
  String get metroSaveError =>
      'Det gick inte att spara metronomens inställningar.';

  @override
  String get metroTuning => 'Stämning';

  @override
  String get metroAddEffect => 'Lägg till effekt';

  @override
  String get metroRandomMute => 'Slumpmässig tystnad';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Slumpmässig tystnad, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Sannolikhet för tystnad $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Alla toner tystas';

  @override
  String get metroNoNotesMuted => 'Inga toner tystas';

  @override
  String get metroStartAtNthCycle => 'Startcykel';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Börja vid cykel $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Värdet måste vara större än noll.';

  @override
  String get metroModifyBpm => 'Ändra tempo';

  @override
  String get metroChangeBy => 'Ändra med';

  @override
  String get metroEvery => 'Intervall';

  @override
  String get metroCycles => 'cykler';

  @override
  String get metroStopAt => 'Stanna vid';

  @override
  String get metroStopPlaybackAtLimit => 'Stoppa uppspelning vid gränsen';

  @override
  String get metroPlaybackStopsAtLimit => 'Uppspelningen stoppas vid gränsen';

  @override
  String get metroLimitReached => 'Gränsen nådd';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Stanna vid $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm var $count cykel',
      one: '$delta bpm varje cykel',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Ändringen ($delta bpm) är inte en multipel av det inställda steget ($step bpm). Tempot avrundas.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Gränsen ($limit bpm) ligger utanför det inställda intervallet ($minimum–$maximum bpm) och kan inte nås.';
  }

  @override
  String get metroStopPlayback => 'Stoppa uppspelningen';

  @override
  String get metroCyclesUntilStop => 'Antal cykler till stopp';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Antal cykler till stopp: $count';
  }

  @override
  String get metroTapAutoStart => 'Automatisk start';

  @override
  String get metroPlayAfterTaps => 'Antal tryck före start';

  @override
  String metroTapCount(int count) {
    return 'Slå takten ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    return 'Spela efter $count tryck';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Fortsätt trycka för högre precision ($count)';
  }

  @override
  String get metroStopwatch => 'Stoppur';

  @override
  String get metroTakeTime => 'Ta tid';

  @override
  String get metroCountBars => 'Räkna takter';

  @override
  String get metroCountBeats => 'Räkna slag';

  @override
  String metroTimeInterval(String seconds) {
    return 'Tidsintervall: $seconds s';
  }

  @override
  String get metroSecondsWord => 'sekunder';

  @override
  String get metroBars => 'takter';

  @override
  String get metroBeats => 'slag';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scen';

  @override
  String get metroScenes => 'Scener';

  @override
  String get metroSceneName => 'Scennamn';

  @override
  String get metroSaveScene => 'Spara scen';

  @override
  String get metroSaveAs => 'Spara som…';

  @override
  String get metroEditScene => 'Redigera scen';

  @override
  String get metroCopyScene => 'Kopiera scen';

  @override
  String get metroNewScene => 'Ny';

  @override
  String get metroNoScenes => 'Inga sparade scener ännu.';

  @override
  String get metroCompactView => 'Kompakt vy';

  @override
  String get metroDetailedView => 'Detaljerad vy';

  @override
  String get metroFollowTheme => 'Följ huvudtemat';

  @override
  String get metroPreviousScene => 'Föregående scen';

  @override
  String get metroNextScene => 'Nästa scen';

  @override
  String metroLoadScenes(int count) {
    return 'Antal inlästa scener: $count';
  }

  @override
  String get metroShareScenes => 'Dela objekt';

  @override
  String get metroExportScenes => 'Spara objekt till fil';

  @override
  String get metroImportScenes => 'Läs in objekt från fil';

  @override
  String get metroNoScenesToSave => 'Det finns inga objekt som kan sparas.';

  @override
  String get metroNoScenesToShare => 'Det finns inga objekt att dela.';

  @override
  String get metroSceneWriteFailed => 'Kunde inte skriva objekt till fil';

  @override
  String get metroSounds => 'Ljud';

  @override
  String get metroPercussion => 'Slagverk';

  @override
  String get metroSineWaves => 'Sinusvågor';

  @override
  String get metroSoundEditor => 'Ljudredigerare';

  @override
  String get metroChooseSound => 'Välj ljud';

  @override
  String get metroOpenFile => 'Öppna fil';

  @override
  String get metroBuiltInSound => 'Välj inbyggt ljud';

  @override
  String get metroBankName => 'Ljudbankens namn';

  @override
  String get metroCopyNoun => 'Kopia';

  @override
  String get metroSine => 'Sinus';

  @override
  String get metroDuration => 'Längd';

  @override
  String get metroSoundLoading => 'Läser in…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Förkortat till $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importerade $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Kunde inte läsa in filen.';

  @override
  String get metroVibrationDuration => 'Vibrationslängd';

  @override
  String get metroAudition => 'Förhandslyssna';

  @override
  String get metroCreateBank => 'Skapa ljudbank';

  @override
  String get metroVisualization => 'Visualisering';

  @override
  String get metroDelayVisualEffects => 'Fördröjning av visuella effekter';

  @override
  String get metroSpeedSelection => 'Tempoval';

  @override
  String get metroVibration => 'Vibration';

  @override
  String get metroVibratingNotes => 'Vibrera vid varje ton';

  @override
  String get metroVibrationStrength => 'Vibrationsstyrka';

  @override
  String get metroVibrationDelay => 'Vibrationsfördröjning';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Samplingsfrekvens';

  @override
  String get metroQueue => 'Ljudbuffert';

  @override
  String get metroTranslations => 'Översättningar';

  @override
  String get metroAudioApi => 'Ljud-API';
}
