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
  String get appearance => 'Motiv';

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
  String get expert => 'Expertní';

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
  String get notationRegionalDescription => 'C-D-E-…-H';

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
      other: '$count položek smazáno',
      one: '$count položka smazána',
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
      other: 'Zápis $count položek do \"$filename\".',
      one: 'Zápis $count položky do \"$filename\".',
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
      other: 'Načítání $count temperamentů',
      one: 'Načítání $count temperamentu',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítání $count roztažených ladění',
      one: 'Načítání $count roztaženého ladění',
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
  String get equalTemperament12 => 'Rovnoměrně temperované ladění';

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
    return '$divisions-EDO';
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
  String get fifthCommaMeanToneDesc => 'Čisté diatonické půltóny';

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
      'Předznamenání: o jeden křížek více nebo o jedno bé méně';

  @override
  String get keySignatureFlat =>
      'Předznamenání: o jedno bé více nebo o jeden křížek méně';

  @override
  String get staffClef => 'Notový klíč';

  @override
  String get staffTargetShort => 'Cíl';

  @override
  String get staffCurrentShort => 'Aktuální';

  @override
  String get staffDeviationShort => 'Odchylka';

  @override
  String get staffClefGrand => 'Klavír (houslový a basový klíč)';

  @override
  String get staffClefTreble => 'Houslový klíč';

  @override
  String get staffClefTenor => 'Tenorový klíč (oktávový houslový)';

  @override
  String get staffClefBass => 'Basový klíč';

  @override
  String get chromaticAsStaff => 'Chromatická ladička jako notová osnova';

  @override
  String get chromaticAsStaffSummary =>
      'Zobrazit cílový tón v notové osnově místo seznamu not';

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
  String get notationCarnatic => 'Karnatická';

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
  String get notationHindustani => 'Hindustánská';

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
  String get notationByzantine => 'Byzantská';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Rozšířené ¼-koma středotónové';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Čisté velké tercie, 15 tónů';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Rozšířené ¼-koma';

  @override
  String get sensitivity => 'Citlivost';

  @override
  String get deleteItems => 'Smazat položky';

  @override
  String get databaseEmptyShare => 'Nejsou žádné položky ke sdílení.';

  @override
  String get audioRecordPermissionRationale =>
      'Udělte přístup k mikrofonu pro zahájení ladění.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Záznam zvuku není s tímto nastavením podporován (chyba $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Nelze získat přístup k mikrofonu. Možná jej používá jiná aplikace.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Nahrávání z mikrofonu selhalo (chyba $error). Možná jej používá jiná aplikace.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Zápis WAV souboru: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Soubor WAV nebyl zapsán.';

  @override
  String get instruments => 'Nástroje';

  @override
  String get edit => 'Upravit';

  @override
  String get copy => 'Kopírovat';

  @override
  String get delete => 'Smazat';

  @override
  String get temperaments => 'Temperamenty';

  @override
  String get save => 'Uložit';

  @override
  String get temperamentEditor => 'Upravit temperament';

  @override
  String get noteNumber => 'Počet tónů';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Oktávový posun';

  @override
  String get ratio => 'poměr';

  @override
  String get temperamentName => 'Název temperamentu';

  @override
  String get temperamentAbbreviation => 'Zkratka';

  @override
  String get temperamentDescription => 'Popis';

  @override
  String get decreasingValueError => 'Hodnota musí být větší než předchozí.';

  @override
  String get missingNoteName => 'Chybí název tónu.';

  @override
  String get missingValue => 'Chybí hodnota v centech nebo poměr.';

  @override
  String get duplicateNoteName => 'Duplicitní název tónu.';

  @override
  String get invalidValue => 'Neplatná hodnota.';

  @override
  String maximumValueExceeded(int max) {
    return 'Překročena maximální hodnota $max.';
  }

  @override
  String get edoTemperaments => 'Rovnoměrné temperamenty';

  @override
  String get otherTemperaments => 'Ostatní temperamenty';

  @override
  String get customTemperaments => 'Vlastní temperamenty';

  @override
  String get searchTemperamentsHint =>
      'Hledat temperamenty (např. 19-EDO, Čisté)...';

  @override
  String get notationVietnamese => 'Vietnamská';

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
  String get useDefault => 'Použít výchozí';

  @override
  String get detectFrequency => 'Detekovat frekvenci';

  @override
  String get stretch => 'Roztažení';

  @override
  String get stretchTuning => 'Roztažené ladění';

  @override
  String get noStretchTuning => 'Bez roztaženého ladění';

  @override
  String get stretchTuningOff => 'Roztažené ladění je vypnuto.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsbackova data (průměr)';

  @override
  String get name => 'Name';

  @override
  String get description => 'Popis';

  @override
  String get stretchTuningEditor => 'Upravit roztažené ladění';

  @override
  String get stretchTuningInfo => 'Info o roztaženém ladění';

  @override
  String get stretchedFrequency => 'Roztažená frekvence';

  @override
  String get inputIsNoNumber => 'Vstup není platné číslo.';

  @override
  String get valueMustBeLargerZero => 'Hodnota musí být větší než nula.';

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
    return 'Roztažené frekvence musí být ostře rostoucí (předchozí: $prev Hz, aktuální: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Vědecká';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtzova číslovaná';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Zápis oktáv';

  @override
  String get language => 'Jazyk';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Výchozí systému';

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
  String get advancedAcousticDsp => 'Pokročilé akustické DSP';

  @override
  String get pitchAlgorithm => 'Algoritmus detekce výšky tónu';

  @override
  String get pitchAlgorithmSummary =>
      'Zvolte hlavní algoritmus sledování frekvence (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autokorelace + Vokodér)';

  @override
  String get pitchAlgoClassicDescription =>
      'Základní algoritmus kombinující časovou autokorelaci a FFT fázový vokodér.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vokodér + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Komplexní 3-bin FFT interpolace proti fázovým skokům na vysokých tónech.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      'Normalizovaná funkce čtverce rozdílů (NSDF) s potlačením oktávových chyb.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Obousměrné párování harmonických s kompenzací inharmonicity.';

  @override
  String get pitchAlgoPyin => 'pYIN (Pravděpodobnostní plynulé sledování)';

  @override
  String get pitchAlgoPyinDescription =>
      'Pravděpodobnostní sledování více kandidátů s časovým vyhlazením.';

  @override
  String get octaveJumpGate => 'Brána oktávového skoku při nasazení';

  @override
  String get octaveJumpGateSummary =>
      'Potlačuje přechodné oktávové skoky při nasazení tónu.';

  @override
  String get medianFilter => 'Mediánový filtr proti chvění';

  @override
  String get medianFilterSummary =>
      'Použije 3bodový vážený mediánový filtr před klouzavým průměrem.';

  @override
  String get acousticWeighting => 'Akustické vážení';

  @override
  String get acousticWeightingSummary =>
      'Vážení A potlačuje brum sítě 50/60 Hz a hluk okolí.';

  @override
  String get acousticWeightingNone => 'Ploché (Bez vážení)';

  @override
  String get acousticWeightingNoneDescription =>
      'Lineární frekvenční odezva bez filtrace.';

  @override
  String get acousticWeightingA => 'Vážení A (Lidský sluch)';

  @override
  String get acousticWeightingADescription =>
      'Křivka IEC 61672 A; silně potlačuje hluboký brum a šum (Doporučeno).';

  @override
  String get acousticWeightingC => 'Vážení C (Vysoká hlasitost)';

  @override
  String get acousticWeightingCDescription =>
      'Standardní křivka C pro vysoké hladiny akustického tlaku.';

  @override
  String get instrumentTuner => 'Ladička nástrojů';

  @override
  String get scientificTuner => 'Vědecká ladička';

  @override
  String get selectInstrument => 'Vybrat nástroj';

  @override
  String get referencePitchDialogTitle => 'Referenční výška A4 (Hz)';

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
  String get noRecordingData => 'Žádná audio data k exportu';

  @override
  String exportFailed(String error) {
    return 'Export selhal: $error';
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
  String get keepScreenOnDesc => 'Zabrání vypnutí obrazovky během ladění';

  @override
  String get toleranceDesc => 'Prahová odchylka pro zelený indikátor přesnosti';

  @override
  String get preferFlatDesc => 'Zobrazovat posuvky jako béčka (♭) místo křížků';

  @override
  String get chromaticAsStaffDesc =>
      'Zobrazovat notovou osnovu v chromatickém režimu';

  @override
  String get sensitivityDesc => 'Práh vstupního zesílení pro detekci tónu';

  @override
  String get octaveJumpGateDesc =>
      'Odstraňuje přechodné zdvojení oktávy při nasazení';

  @override
  String get medianFilterDesc => 'Filtruje anomální jednosnímkové špičky';

  @override
  String get scientificModeDesc =>
      'Povolit zobrazení FFT spektra a autokorelace';

  @override
  String get numMovingAverageDesc => 'Počet vzorků pro klouzavé průměrování';

  @override
  String get windowSizeDesc => 'Délka analytického okna ve vzorcích';

  @override
  String get pitchSearchFloor => 'Dolní mez hledání';

  @override
  String get overlapDesc => 'Překrytí po sobě jdoucích oken analýzy';

  @override
  String get pitchHistoryDurationDesc =>
      'Časové okno zobrazené v historii výšky tónu';

  @override
  String get jumpToNewPitchDirect => 'Okamžitě přejít na nový tón';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Po $count shodných výsledcích';
  }

  @override
  String get audioCaptureDesc =>
      'Kapacita WAV vyrovnávací paměti (0 s vypne export)';

  @override
  String get audioCaptureDisabled => 'Vypnuto';

  @override
  String get displayOnLockScreenDesc =>
      'Umožní činnost ladičky i na uzamčené obrazovce';

  @override
  String get resetAllSettingsDesc => 'Obnovit výchozí tovární parametry';

  @override
  String get aboutTunerDesc => 'Verze a technické specifikace';

  @override
  String get resetSettingsConfirmTitle => 'Obnovit nastavení';

  @override
  String get resetSettingsConfirmMessage =>
      'Opravdu chcete obnovit všechna nastavení na výchozí hodnoty? Tuto akci nelze vrátit.';

  @override
  String get algorithmMpmDesc =>
      'Vysoká přesnost a spolehlivé potlačení oktávových chyb.';

  @override
  String get algorithmTwmDesc =>
      'Harmonické spektrální párování pro bohaté alikvoty.';

  @override
  String get algorithmClassicDesc =>
      'FFT autokorelace s parabolickým proložením maxima.';

  @override
  String get algorithmJacobsenDesc =>
      'Komplexní 3-bin interpolace fázového vokodéru.';

  @override
  String get algorithmPyinDesc =>
      'Viterbiho sledování pravděpodobnostní dráhy mezi snímky.';

  @override
  String get weightingNone => 'Žádné (Ploché)';

  @override
  String get weightingNoneDesc => 'Surové nevážené lineární spektrum.';

  @override
  String get windowingTophatDesc =>
      'Bez váhovacího okna (nejvyšší frekvenční rozlišení).';

  @override
  String get windowingHammingDesc =>
      'Střední potlačení postranních laloků (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Hladké okno cos² se silným útlumem laloků.';

  @override
  String get pureBlackOled => 'Čistě černá (OLED)';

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
    return 'Opravdu smazat „$name“?';
  }

  @override
  String get newStretchTuning => 'Nové roztažené ladění';

  @override
  String get noStretchPointsDefined =>
      'Žádné body nedefinovány.\nKlepnutím na + přidejte bod.';

  @override
  String get editStretchPoint => 'Upravit bod';

  @override
  String get addStretchPoint => 'Přidat bod';

  @override
  String get frequencyHz => 'Frekvence (Hz)';

  @override
  String get stretchCents => 'Roztažení (Centy)';

  @override
  String get frequencyMustBeIncreasing => 'Musí být > předchozí';

  @override
  String get createNewStretchTuning => 'Vytvořit roztažené ladění';

  @override
  String get predefinedSection => 'PŘEDDEFINOVANÉ';

  @override
  String get customSection => 'VLASTNÍ';

  @override
  String get searchInstruments => 'Hledat nástroje...';

  @override
  String get customInstruments => 'Vlastní nástroje';

  @override
  String get predefinedInstruments => 'Předdefinované nástroje';

  @override
  String get newInstrument => 'Nový nástroj';

  @override
  String get deleteInstrument => 'Smazat nástroj';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Opravdu smazat „$name“?';
  }

  @override
  String get instrumentNameEmpty => 'Název nástroje nesmí být prázdný';

  @override
  String get addString => 'Přidat strunu';

  @override
  String get deleteString => 'Smazat strunu';

  @override
  String get selectIcon => 'Vybrat ikonu';

  @override
  String get duplicate => 'Duplikovat';

  @override
  String get guitarDropD => '6strunná kytara (Drop D)';

  @override
  String get guitarDadgad => '6strunná kytara (DADGAD)';

  @override
  String get guitarOpenD => '6strunná kytara (Open D)';

  @override
  String get guitarOpenG => '6strunná kytara (Open G)';

  @override
  String get banjo => '5strunné banjo';

  @override
  String get mandolin => 'Mandolína';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'Rozhraní a vzhled';

  @override
  String get waveformStrokeWidth => 'Tloušťka čáry průběhu';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Tloušťka čáry křivky výšky tónu: $width px';
  }

  @override
  String get aboutApp => 'O aplikaci';

  @override
  String get aboutAppSummary =>
      'Verze, repozitář, licence a oznámení třetích stran';

  @override
  String get appDescription =>
      'Vysoce přesná multiplatformní chromatická ladička s DSP algoritmy a historickými temperamenty.';

  @override
  String get version => 'Verze';

  @override
  String get sourceCode => 'Zdrojový kód';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licence';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Licence třetích stran';

  @override
  String get thirdPartyLicensesSummary =>
      'Open-source licence a autorská práva';

  @override
  String get viewDetails => 'Zobrazit podrobnosti';

  @override
  String get notationSettings => 'Notový systém';

  @override
  String get notationSettingsSummary => 'Konvence názvů tónů a zápisu oktáv';

  @override
  String get octaveNotation => 'Zápis oktáv';

  @override
  String get notationStandard => 'Standardní (Regionální)';

  @override
  String get notationStandardDesc =>
      'Regionální názvy tónů (C, D, E, F, G, A, H/B podle jazyka)';

  @override
  String get notationInternationalDesc =>
      'Mezinárodní latinské názvy s B (nikdy H)';

  @override
  String get notationSolfegeDesc =>
      'Pevná solmizace (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Klasická jihoindická notace Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Klasická severoindická notace Swara s variantami Komal a Tivra';

  @override
  String get notationByzantineDesc =>
      'Tradiční byzantské liturgické názvy (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Tradiční vietnamské názvy ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Vědecká (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Vědecký akustický zápis s celočíselným indexem oktávy';

  @override
  String get octaveHelmholtz => 'Helmholtzova (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Klasický Helmholtzův zápis s čárkami a indexy';

  @override
  String get mpmParams => 'Parametry algoritmu MPM';

  @override
  String get mpmCutoffClarity => 'Práh čistoty';

  @override
  String get mpmCutoffClaritySummary =>
      'Práh normalizované kvadratické diference pro periodicitu';

  @override
  String get mpmPeakThresholdRatio => 'Poměr prahu špičky';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Podíl maxima pro přijetí subharmonických špiček';

  @override
  String get twmParams => 'Parametry algoritmu TWM';

  @override
  String get twmMaxHarmonics => 'Max. hodnocených harmonických';

  @override
  String get twmMaxHarmonicsSummary =>
      'Počet harmonických špiček porovnávaných se základním tónem';

  @override
  String get twmInharmonicity => 'Inharmonicita struny (B)';

  @override
  String get twmInharmonicitySummary =>
      'Disperzní koeficient tuhých strun pro klavíry a cembala';

  @override
  String get twmMaxMismatchError => 'Max. práh chyby neshody';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Práh zamítnutí neshodných spektrálních vzorů';

  @override
  String get staffDisplaySettings => 'Možnosti zobrazení osnovy';

  @override
  String get showStaffTargetNote => 'Zobrazit cílový tón v osnově';

  @override
  String get showStaffTargetNoteSummary =>
      'Zobrazit referenční hlavičku noty v klasické osnově';

  @override
  String get showStaffCurrentNote => 'Zobrazit aktuální výšku v osnově';

  @override
  String get showStaffCurrentNoteSummary =>
      'Zobrazit aktuálně naměřenou výšku v osnově';

  @override
  String get information => 'Informace';

  @override
  String get importAndAnalyzeAudio => 'Importovat a analyzovat zvuk';

  @override
  String get importAudioTitle => 'Importovat zvuk k analýze';

  @override
  String get selectAudioSourcePrompt =>
      'Vyberte zdroj zvuku pro offline analýzu:';

  @override
  String get chooseAudioFileTitle => 'Vybrat audio soubor ze zařízení...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Dekódování a analýza zvuku...';

  @override
  String get audioDecodingNoticeTitle => 'Upozornění k dekódování zvuku';

  @override
  String failedToLoadAudio(String error) {
    return 'Nepodařilo se načíst zvuk: $error\n\nPodporované formáty: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV snímek uložen: $target ($bytes bajtů)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Zatím není zachycen žádný zvuk k exportu';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Uložení WAV snímku selhalo: $error';
  }

  @override
  String get audioPitchAnalysis => 'Analýza výšky zvuku';

  @override
  String get reanalyzeAudio => 'Znovu analyzovat zvuk';

  @override
  String get analyze => 'Analyzovat';

  @override
  String get changeAlgorithmWeighting => 'Změnit algoritmus / vážení';

  @override
  String get openAnotherAudioFile => 'Otevřít jiný audio soubor';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Opětovná analýza selhala: $error';
  }

  @override
  String get playAction => 'Přehrát';

  @override
  String get pauseAction => 'Pozastavit';

  @override
  String get muteAction => 'Ztlumit';

  @override
  String get unmuteAction => 'Zrušit ztlumení';

  @override
  String framesCount(int count) {
    return '$count snímků';
  }

  @override
  String samplesCount(int count) {
    return '$count vzorků';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Stupnice: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Vysoce přesná akustická ladička';

  @override
  String get scaleIntervals => 'Intervaly stupnice';

  @override
  String get noteColumn => 'Tón';

  @override
  String get centsColumn => 'Centy';

  @override
  String get ratioColumn => 'Poměr';

  @override
  String get centsOffsetColumn => 'Odchylka (centy)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervaly stupňů (Centy)';

  @override
  String get harmonicFrequencyRatios => 'Harmonické poměry frekvencí';

  @override
  String get commaLegend =>
      'PC = Pythagorejské koma (531441/524288), SC = Syntonické koma (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Základní tón: $root';
  }

  @override
  String get fifthColumn => 'Kvinta';

  @override
  String get modificationColumn => 'Úprava';

  @override
  String get offsetColumn => 'Odchylka';

  @override
  String fifthIndex(int index) {
    return 'Kvinta $index';
  }

  @override
  String get closingGap => 'Uzavírací rozdíl';

  @override
  String get closingFifthFC => 'F – C (závěr)';

  @override
  String get importScl => 'Importovat .scl';

  @override
  String get exportScl => 'Exportovat .scl';

  @override
  String get exportSclTitle => 'Exportovat Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nový vlastní temperament';

  @override
  String get invalidSclFile => 'Neplatný soubor Scala (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Import .scl selhal: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Export .scl selhal: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Smazat vlastní temperament „$name“?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count kroků na oktávu';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Musí být > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Upravit název tónu #$index';
  }

  @override
  String get noteNameLabel => 'Název tónu';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Zadejte počet stupňů na oktávu ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Zadejte číslo';

  @override
  String get invalidInteger => 'Neplatné celé číslo';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Musí být mezi $min a $max';
  }

  @override
  String get invalidStretchTuningFile => 'Neplatný soubor roztaženého ladění.';

  @override
  String importedStretchName(int index) {
    return 'Importované roztažení $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Import roztažených ladění selhal: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Export roztažených ladění selhal: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exportovat vlastní roztažená ladění';

  @override
  String get importStretchTunings => 'Importovat roztažená ladění';

  @override
  String get frequencyRequired => 'Frekvence je povinná';

  @override
  String get mustBePositiveNumber => 'Musí být kladné číslo';

  @override
  String get mustBeMax50000Hz => 'Musí být <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frekvence již existuje';

  @override
  String get stretchRequired => 'Roztažení je povinné';

  @override
  String get mustBeValidNumber => 'Musí být platné číslo';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Musí být mezi -1200 a +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Oktáva $octave';
  }

  @override
  String get standardPresets => 'Standardní předvolby';

  @override
  String get preset440Concert => '440 Hz (Komorní)';

  @override
  String get preset442Symphony => '442 Hz (Symfonická)';

  @override
  String get preset415Baroque => '415 Hz (Barokní)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Neplatný formát čísla';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frekvence musí být větší než nula';

  @override
  String get invalidInstrumentFile => 'Neplatný soubor nástroje.';

  @override
  String failedToImportInstruments(String error) {
    return 'Import nástrojů selhal: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Export nástrojů selhal: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportovat vlastní nástroje';

  @override
  String get importInstruments => 'Importovat nástroje';

  @override
  String get allSemitonesChromatic => 'Všechny půltóny (Chromaticky)';

  @override
  String get customInstrumentDefaultName => 'Vlastní nástroj';

  @override
  String stringsPreviewCount(int count) {
    return 'Náhled strun ($count strun)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Výška struny $index: $note';
  }

  @override
  String get accidentalLabel => 'Posuvka: ';

  @override
  String get naturalAccidental => 'Odrážka (♮)';

  @override
  String get sharpAccidental => 'Křížek (♯)';

  @override
  String get flatAccidental => 'Béčko (♭)';

  @override
  String get octaveLabel => 'Oktáva: ';

  @override
  String get selectClef => 'Vybrat klíč';

  @override
  String get microphoneSilentMuted =>
      'Vstup mikrofonu je zticha (zkontrolujte přepínač ztlumení).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Oprávnění k mikrofonu bylo trvale odepřeno. Otevřete Nastavení.';

  @override
  String get temperamentEditorTitle => 'Editor temperamentu';

  @override
  String get numberOfNotesTitle => 'Počet tónů';

  @override
  String get deleteLabel => 'Smazat';

  @override
  String get editLabel => 'Upravit';

  @override
  String get oscilloscope => 'Osciloskop';

  @override
  String get shareFile => 'Sdílet';

  @override
  String failedToShare(String error) {
    return 'Sdílení se nezdařilo: $error';
  }

  @override
  String get showQuickSettingsBar => 'Zobrazit spodní lištu';

  @override
  String get showQuickSettingsBarDesc =>
      'Zobrazit dole zkratky referenčního tónu, ladění, posuvek a roztaženého ladění';

  @override
  String get scientificSections => 'Sekce vědecké ladičky';

  @override
  String get scientificSectionsDesc =>
      'Povolit nebo změnit pořadí panelů ve vědecké ladičce';

  @override
  String get scientificSectionSpectrum => 'Frekvenční spektrum (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Autokorelace / Osciloskop';

  @override
  String get scientificSectionPitchHistory => 'Historie výšky tónu';

  @override
  String get scientificSectionNoteStaff => 'Notová osnova';

  @override
  String get microphoneAccessTitle => 'Přístup k mikrofonu';

  @override
  String get insufficientAudioForPitch =>
      'Nedostatek zvukových vzorků pro analýzu výšky tónu.';

  @override
  String get playbackUnavailable =>
      'Přehrávání zvuku není dostupné. Analýzu můžete stále procházet.';

  @override
  String get scrollStringsToCenter => 'Vycentrovat seznam strun';

  @override
  String get scrollToNextMatchingString =>
      'Přejít na další odpovídající strunu';

  @override
  String get pitchHistoryNoteSpacing => 'Rozestup grafu výšky tónu';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Upravit svislé rozestupy mezi tóny v grafu výšky tónu';

  @override
  String get pitchHistoryExponentialScale =>
      'Skutečná stupnice výšky (exponenciální)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Použít lineární osu frekvence s exponenciálním rozestupem tónů';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Doba';

  @override
  String get metroSixteenth => 'Šestnáctinová';

  @override
  String get metroEighth => 'Osminová';

  @override
  String get metroQuarter => 'Čtvrťová';

  @override
  String get metroBeatsPerMinute => 'Údery za minutu';

  @override
  String get metroSound => 'Zvuk';

  @override
  String get metroNoteValue => 'Délka noty';

  @override
  String get metroRhythm => 'Rytmus';

  @override
  String get metroSpeedIncrement => 'Krok tempa';

  @override
  String get metroSpeedLimits => 'Rozsah tempa';

  @override
  String get metroMinimumSpeed => 'Minimální tempo';

  @override
  String get metroMaximumSpeed => 'Maximální tempo';

  @override
  String get metroSpeedChangingSensitivity => 'Citlivost změny tempa';

  @override
  String get metroTapIn => 'Vyťukat tempo';

  @override
  String get metroAlternate => 'Střídat';

  @override
  String get metroBounce => 'Odskakovat';

  @override
  String get metroBlink => 'Blikat';

  @override
  String get metroTickVisualization => 'Zobrazení dob';

  @override
  String get metroMinimize => 'Sbalit';

  @override
  String get metroMaximize => 'Rozbalit';

  @override
  String get metroOff => 'Vypnuto';

  @override
  String metroLineN(int count) {
    return 'Řádek $count';
  }

  @override
  String get metroAddNoteline => 'Přidat řádek';

  @override
  String metroNSelected(int count) {
    return 'Vybráno $count';
  }

  @override
  String get metroReset => 'Obnovit';

  @override
  String get metroVolume => 'Hlasitost';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Hlasitost, $percent %';
  }

  @override
  String get metroMoveLeft => 'Přesunout doleva';

  @override
  String get metroMoveRight => 'Přesunout doprava';

  @override
  String get metroMoveDown => 'Posunout dolů';

  @override
  String get metroMoveUp => 'Posunout nahoru';

  @override
  String get metroBaseDrum => 'Velký buben';

  @override
  String get metroSnare => 'Malý buben';

  @override
  String get metroSticks => 'Paličky';

  @override
  String get metroWoodblock => 'Dřevěný blok';

  @override
  String get metroClaves => 'Ozvučná dřívka';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Pomlka';

  @override
  String get metroPlaybackError => 'Metronom nelze spustit. Zkuste to znovu.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroků na cm',
      few: '$count kroky na cm',
      one: '$count krok na cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Vybrat řádek nebo zrušit výběr';

  @override
  String get metroSaveError => 'Nastavení metronomu nelze uložit.';

  @override
  String get metroTuning => 'Ladění';

  @override
  String get metroAddEffect => 'Přidat efekt';

  @override
  String get metroRandomMute => 'Náhodné ztlumení';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Náhodné ztlumení, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Pravděpodobnost ztlumení je $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Všechny noty jsou ztlumené';

  @override
  String get metroNoNotesMuted => 'Žádná nota není ztlumená';

  @override
  String get metroStartAtNthCycle => 'Počáteční cyklus';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Od cyklu $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Hodnota musí být větší než nula.';

  @override
  String get metroModifyBpm => 'Změna tempa';

  @override
  String get metroChangeBy => 'Změnit o';

  @override
  String get metroEvery => 'Každých';

  @override
  String get metroCycles => 'cyklů';

  @override
  String get metroStopAt => 'Zastavit na';

  @override
  String get metroStopPlaybackAtLimit =>
      'Při dosažení limitu zastavit přehrávání';

  @override
  String get metroPlaybackStopsAtLimit =>
      'Přehrávání se při dosažení limitu zastaví';

  @override
  String get metroLimitReached => 'Dosaženo limitu';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Zastavit na $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm každých $count cyklů',
      few: '$delta bpm každé $count cykly',
      one: '$delta bpm každý cyklus',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Změna ($delta bpm) není násobkem nastaveného kroku ($step bpm). Tempo se zaokrouhlí.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Limit ($limit bpm) je mimo nastavený rozsah ($minimum–$maximum bpm) a nelze ho dosáhnout.';
  }

  @override
  String get metroStopPlayback => 'Zastavit přehrávání';

  @override
  String get metroCyclesUntilStop => 'Počet cyklů do zastavení';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Počet cyklů do zastavení: $count';
  }

  @override
  String get metroTapAutoStart => 'Automatické spuštění';

  @override
  String get metroPlayAfterTaps => 'Počet klepnutí do spuštění';

  @override
  String metroTapCount(int count) {
    return 'Vyťukat tempo ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spustit po $count klepnutích',
      one: 'Spustit po 1 klepnutí',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Pro zpřesnění klepejte dál ($count)';
  }

  @override
  String get metroStopwatch => 'Stopky';

  @override
  String get metroTakeTime => 'Měřit čas';

  @override
  String get metroCountBars => 'Počítat takty';

  @override
  String get metroCountBeats => 'Počítat doby';

  @override
  String metroTimeInterval(String seconds) {
    return 'Časový interval: $seconds s';
  }

  @override
  String get metroSecondsWord => 'sekundy';

  @override
  String get metroBars => 'takty';

  @override
  String get metroBeats => 'doby';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scéna';

  @override
  String get metroScenes => 'Scény';

  @override
  String get metroSceneName => 'Název scény';

  @override
  String get metroSaveScene => 'Uložit scénu';

  @override
  String get metroSaveAs => 'Uložit jako…';

  @override
  String get metroEditScene => 'Upravit scénu';

  @override
  String get metroCopyScene => 'Kopírovat scénu';

  @override
  String get metroNewScene => 'Nová';

  @override
  String get metroNoScenes => 'Zatím nejsou uloženy žádné scény.';

  @override
  String get metroCompactView => 'Kompaktní zobrazení';

  @override
  String get metroDetailedView => 'Podrobné zobrazení';

  @override
  String get metroFollowTheme => 'Podle hlavního motivu';

  @override
  String get metroPreviousScene => 'Předchozí scéna';

  @override
  String get metroNextScene => 'Další scéna';

  @override
  String metroLoadScenes(int count) {
    return 'Počet načtených scén: $count';
  }

  @override
  String get metroShareScenes => 'Sdílet scény';

  @override
  String get metroExportScenes => 'Uložit scény do souboru';

  @override
  String get metroImportScenes => 'Načíst scény ze souboru';

  @override
  String get metroNoScenesToSave => 'Nejsou žádné scény k uložení.';

  @override
  String get metroNoScenesToShare => 'Nejsou žádné scény ke sdílení.';

  @override
  String get metroSceneWriteFailed => 'Scény se nepodařilo uložit do souboru.';

  @override
  String get metroSounds => 'Zvuky';

  @override
  String get metroPercussion => 'Bicí';

  @override
  String get metroSineWaves => 'Sinusové vlny';

  @override
  String get metroSoundEditor => 'Editor zvuků';

  @override
  String get metroChooseSound => 'Vybrat zvuk';

  @override
  String get metroOpenFile => 'Otevřít soubor';

  @override
  String get metroBuiltInSound => 'Vybrat vestavěný zvuk';

  @override
  String get metroBankName => 'Název zvukové banky';

  @override
  String get metroCopyNoun => 'Kopie';

  @override
  String get metroSine => 'Sinus';

  @override
  String get metroDuration => 'Délka';

  @override
  String get metroSoundLoading => 'Načítání…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Zkráceno na $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importováno $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Soubor se nepodařilo načíst.';

  @override
  String get metroVibrationDuration => 'Délka vibrace';

  @override
  String get metroAudition => 'Přehrát ukázku';

  @override
  String get metroCreateBank => 'Vytvořit zvukovou banku';

  @override
  String get metroVisualization => 'Vizualizace';

  @override
  String get metroDelayVisualEffects => 'Zpoždění vizuálních efektů';

  @override
  String get metroSpeedSelection => 'Nastavení tempa';

  @override
  String get metroVibration => 'Vibrace';

  @override
  String get metroVibratingNotes => 'Vibrovat při přehrávání';

  @override
  String get metroVibrationStrength => 'Síla vibrací';

  @override
  String get metroVibrationDelay => 'Zpoždění vibrací';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Vzorkovací frekvence';

  @override
  String get metroQueue => 'Zvuková fronta';

  @override
  String get metroTranslations => 'Překlady';

  @override
  String get metroAudioApi => 'Zvukové API';
}
