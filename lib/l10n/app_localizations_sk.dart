// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get appName => 'Ladička';

  @override
  String percent(int count) {
    return '$count %';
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
  String get windowingFunction => 'Okenná funkcia';

  @override
  String get windowHamming => 'Hammingovo okno';

  @override
  String get windowHann => 'Hannovo okno';

  @override
  String get noWindow => 'Bez okna';

  @override
  String get appearance => 'Téma';

  @override
  String get darkAppearance => 'Tmavý vzhľad';

  @override
  String get lightAppearance => 'Svetlý vzhľad';

  @override
  String get systemAppearance => 'Podľa nastavení systému';

  @override
  String get darkAppearanceShort => 'Tmavý';

  @override
  String get lightAppearanceShort => 'Svetlý';

  @override
  String get systemAppearanceShort => 'Podľa systému';

  @override
  String get settings => 'Nastavenia';

  @override
  String get overlap => 'Prekrytie okien';

  @override
  String get windowSize => 'Veľkosť okna';

  @override
  String get minimumFrequency => 'Minimálna frekvencia: ';

  @override
  String get pitchHistoryDuration => 'Dĺžka histórie výšky tónu';

  @override
  String get pitchHistoryNumFaultyValues => 'Prejsť na novú výšku tónu';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Po $count podobných meraniach',
      one: 'Ihneď prejsť na novú výšku tónu',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Kĺzavý priemer';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Priemer z $count meraní',
      one: 'Bez priemerovania',
    );
    return '$_temp0';
  }

  @override
  String get about => 'O aplikácii';

  @override
  String aboutMessage(String version) {
    return 'Ladička\nVerzia $version\nLicencia GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Obnoviť všetky nastavenia';

  @override
  String get resetSettingsPrompt => 'Naozaj chcete obnoviť všetky nastavenia?';

  @override
  String get yes => 'Áno';

  @override
  String get no => 'Nie';

  @override
  String get autocorrelation => 'autokorelácia';

  @override
  String get pitchHistory => 'história výšky tónu';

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
  String get keepScreenOn => 'Ponechať zapnutú obrazovku';

  @override
  String get displayOnLockScreen => 'Zobraziť na uzamknutej obrazovke';

  @override
  String get samples => 'vzorky';

  @override
  String get scientificMode => 'Vedecký režim';

  @override
  String get toleranceInCents => 'Tolerancia';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Pokročilé';

  @override
  String get basic => 'Základné';

  @override
  String get others => 'Ostatné';

  @override
  String get chromatic => 'Chromatická';

  @override
  String get guitarEadgbe => '6-strunová gitara';

  @override
  String get bassEadg => '4-strunová basgitara';

  @override
  String get bassBeadg => '5-strunová basgitara';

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
  String get notation => 'Notácia';

  @override
  String get notationRegional => 'Regionálna';

  @override
  String get notationRegionalDescription => 'C-D-E-…-H';

  @override
  String get notationSolfege => 'Solfeggio';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Medzinárodná';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Husle';

  @override
  String get abort => 'Zrušiť';

  @override
  String get instrumentName => 'Názov nástroja';

  @override
  String get addNote => 'Pridať notu';

  @override
  String get deleteNote => 'Odstrániť notu';

  @override
  String get latelyDetectedNotes => 'Naposledy zistené tóny';

  @override
  String get done => 'Hotovo';

  @override
  String get editInstrument => 'Upraviť nástroj';

  @override
  String get predefinedItems => 'Predvolené';

  @override
  String get customItem => 'Vlastné';

  @override
  String fileEmpty(String filename) {
    return 'Prázdny súbor: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Neplatný súbor: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstránených $count položiek',
      few: 'Odstránené $count položky',
      one: 'Odstránená $count položka',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Späť';

  @override
  String get pickIcon => 'Vybrať ikonu';

  @override
  String copyExtension(String name) {
    return '$name (kópia)';
  }

  @override
  String get failedToArchiveItems => 'Nepodarilo sa zapísať položky do súboru';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ukladá sa $count položiek do súboru „$filename“.',
      few: 'Ukladajú sa $count položky do súboru „$filename“.',
      one: 'Ukladá sa $count položka do súboru „$filename“.',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Nie sú žiadne položky na uloženie.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítava sa $count nástrojov',
      few: 'Načítavajú sa $count nástroje',
      one: 'Načítava sa $count nástroj',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítava sa $count ladení',
      few: 'Načítavajú sa $count ladenia',
      one: 'Načítava sa $count ladenie',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítava sa $count kriviek ladenia',
      few: 'Načítavajú sa $count krivky ladenia',
      one: 'Načítava sa $count krivka ladenia',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Nahradiť aktuálny zoznam';

  @override
  String get prependCurrentList => 'Pridať na začiatok zoznamu';

  @override
  String get appendCurrentList => 'Pridať na koniec zoznamu';

  @override
  String get share => 'Zdieľať položky';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zdieľa sa $count položiek',
      few: 'Zdieľajú sa $count položky',
      one: 'Zdieľa sa $count položka',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Načítať položky zo súboru';

  @override
  String get saveToDisk => 'Uložiť položky do súboru';

  @override
  String get preferFlat => 'Uprednostniť ♭ pred ♯';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Violončelo';

  @override
  String get doubleBassEadg => 'Kontrabas';

  @override
  String get equalTemperament12 => 'Rovnomerne temperované ladenie';

  @override
  String equalTemperamentX(int divisions) {
    return 'Rovnomerne temperované ladenie $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nôt na oktávu',
      few: '$count noty na oktávu',
      one: '$count nota na oktávu',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pytagorovské ladenie';

  @override
  String get pythagoreanTuningAbbr => 'Pytagorovské';

  @override
  String get pureTuning => 'Čisté ladenie';

  @override
  String get pureTuningDesc => 'Asymetrická stupnica s limitom 5';

  @override
  String get pureTuningAbbr => 'Čisté';

  @override
  String get quarterCommaMeanTone => 'Stredotónové ¼ komy';

  @override
  String get quarterCommaMeanToneDesc => 'Čisté veľké tercie';

  @override
  String get quarterCommaMeanToneAbbr => 'Stredotónové ¼ komy';

  @override
  String get thirdCommaMeanTone => 'Stredotónové ⅓ komy';

  @override
  String get thirdCommaMeanToneDesc => 'Čisté malé tercie';

  @override
  String get thirdCommaMeanToneAbbr => 'Stredotónové ⅓ komy';

  @override
  String get fifthCommaMeanTone => 'Stredotónové ⅕ komy';

  @override
  String get fifthCommaMeanToneDesc => 'Čisté diatonické poltóny';

  @override
  String get fifthCommaMeanToneAbbr => 'Stredotónové ⅕ komy';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Delenie po ¼ komy';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Delenie po ⅓ komy';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Iné delenie po ¼ komy';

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
  String get kirnberger1Desc => 'Jedna syntonická koma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Delenie po ½ syntonickej komy';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Delenie po ¼ syntonickej komy';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Pre dedinu, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Pre malé mesto, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Pre veľké mesto, 1732';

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
  String get referenceFrequency => 'Referenčná frekvencia';

  @override
  String get referenceNote => 'Referenčná nota';

  @override
  String get frequency => 'Frekvencia';

  @override
  String get temperament => 'Ladenie';

  @override
  String get rootNote => 'Základný tón';

  @override
  String get testTuning => 'Vyskúšať ladenie';

  @override
  String get details => 'Podrobnosti';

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
      'pC Pytagorovská koma 531441⁄524288\nsC Syntonická koma 81⁄80\nsch Schizma 32805⁄32768';

  @override
  String get circleOfFifths => 'Kvintový kruh';

  @override
  String get setDefault => 'Obnoviť predvolené';

  @override
  String get acknowledged => 'Rozumiem';

  @override
  String get blackNightMode => 'Čierne pozadie v tmavom režime';

  @override
  String get systemColorAccents => 'Farby systému';

  @override
  String get incorrectTemperament => 'Nekompatibilné ladenie!';

  @override
  String get keySignatureSharp =>
      'Predznamenanie, o krížik viac alebo o béčko menej';

  @override
  String get keySignatureFlat =>
      'Predznamenanie, o béčko viac alebo o krížik menej';

  @override
  String get staffClef => 'Kľúč';

  @override
  String get staffTargetShort => 'Cieľ';

  @override
  String get staffCurrentShort => 'Aktuálny';

  @override
  String get staffDeviationShort => 'Odchýlka';

  @override
  String get staffClefGrand => 'Klavír (husľový a basový kľúč)';

  @override
  String get staffClefTreble => 'Husľový';

  @override
  String get staffClefTenor => 'Tenorový (oktávový husľový)';

  @override
  String get staffClefBass => 'Basový';

  @override
  String get chromaticAsStaff => 'Chromatická ladička s notovou osnovou';

  @override
  String get chromaticAsStaffSummary =>
      'Zobraziť cieľovú notu na osnove namiesto zoznamu všetkých nôt';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Nové ladenie vyžaduje úpravu referenčnej noty.';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Záznam';

  @override
  String captureDuration(int seconds) {
    return 'Dĺžka záznamu: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Vypnúť záznam';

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
  String get notationHindustani => 'Hindustánska';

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
  String get extendedQuarterCommaMeanTone => 'Rozšírené stredotónové ¼ komy';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Čisté veľké tercie, 15 nôt';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      'Rozšírené stredotónové ¼ komy';

  @override
  String get sensitivity => 'Citlivosť';

  @override
  String get deleteItems => 'Odstrániť položky';

  @override
  String get databaseEmptyShare => 'Nie sú žiadne položky na zdieľanie.';

  @override
  String get audioRecordPermissionRationale =>
      'Na ladenie povoľte prístup k mikrofónu.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Aktuálne nastavenia nepodporujú nahrávanie (chyba $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Mikrofón nie je dostupný. Možno ho používa iná aplikácia.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Nahrávanie zlyhalo (chyba $error). Mikrofón možno používa iná aplikácia.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Zápis súboru WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Súbor WAV sa nezapísal.';

  @override
  String get instruments => 'Nástroje';

  @override
  String get edit => 'Upraviť';

  @override
  String get copy => 'Kopírovať';

  @override
  String get delete => 'Odstrániť';

  @override
  String get temperaments => 'Ladenia';

  @override
  String get save => 'Uložiť';

  @override
  String get temperamentEditor => 'Upraviť ladenie';

  @override
  String get noteNumber => 'Počet nôt';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Posun oktávy';

  @override
  String get ratio => 'pomer';

  @override
  String get temperamentName => 'Názov ladenia';

  @override
  String get temperamentAbbreviation => 'Skratka';

  @override
  String get temperamentDescription => 'Opis';

  @override
  String get decreasingValueError =>
      'Hodnota musí byť väčšia ako predchádzajúca.';

  @override
  String get missingNoteName => 'Chýba názov noty.';

  @override
  String get missingValue => 'Chýba hodnota v centoch alebo pomer.';

  @override
  String get duplicateNoteName => 'Duplicitný názov noty.';

  @override
  String get invalidValue => 'Neplatná hodnota.';

  @override
  String maximumValueExceeded(int max) {
    return 'Prekročená najvyššia hodnota $max.';
  }

  @override
  String get edoTemperaments => 'Rovnomerne temperované ladenia';

  @override
  String get otherTemperaments => 'Iné ladenia';

  @override
  String get customTemperaments => 'Vlastné ladenia';

  @override
  String get searchTemperamentsHint => 'Hľadať ladenia (napr. 19-EDO, čisté)…';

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
  String get useDefault => 'Použiť predvolené';

  @override
  String get detectFrequency => 'Zistiť frekvenciu';

  @override
  String get stretch => 'Roztiahnutie';

  @override
  String get stretchTuning => 'Roztiahnuté ladenie';

  @override
  String get noStretchTuning => 'Bez roztiahnutia';

  @override
  String get stretchTuningOff => 'Roztiahnuté ladenie je vypnuté.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Údaje podľa Railsbacka (priemer)';

  @override
  String get name => 'Názov';

  @override
  String get description => 'Opis';

  @override
  String get stretchTuningEditor => 'Upraviť roztiahnuté ladenie';

  @override
  String get stretchTuningInfo => 'Informácie o roztiahnutom ladení';

  @override
  String get stretchedFrequency => 'Roztiahnutá frekvencia';

  @override
  String get inputIsNoNumber => 'Neplatné číslo.';

  @override
  String get valueMustBeLargerZero => 'Hodnota musí byť väčšia ako nula.';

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
    return 'Roztiahnuté frekvencie musia prísne rásť (predošlá $prev Hz, aktuálna $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Vedecké';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Číslované Helmholtzovo';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Zobrazenie oktávy';

  @override
  String get language => 'Jazyk';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Podľa systému';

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
  String get advancedAcousticDsp => 'Pokročilé spracovanie zvuku';

  @override
  String get pitchAlgorithm => 'Detekcia výšky tónu';

  @override
  String get pitchAlgorithmSummary =>
      'Vyberte algoritmus sledovania frekvencie (klasický, MPM, TWM, pYIN, hybridný Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Klasický (autokorelácia + vokodér)';

  @override
  String get pitchAlgoClassicDescription =>
      'Spája autokoreláciu v časovej oblasti s fázovým vokodérom FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybridný Jacobsen (fázový vokodér + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpolácia troch komplexných zložiek FFT zabraňuje skokom fázy pri vysokých tónoch.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeodova metóda)';

  @override
  String get pitchAlgoMpmDescription =>
      'Výber prvého vrcholu normalizovanej funkcie štvorcových rozdielov (NSDF) potláča oktávové chyby.';

  @override
  String get pitchAlgoTwm => 'TWM (obojsmerná odchýlka)';

  @override
  String get pitchAlgoTwmDescription =>
      'Porovnáva harmonické v oboch smeroch a kompenzuje neharmonickosť. Funguje aj bez základného tónu.';

  @override
  String get pitchAlgoPyin => 'pYIN (pravdepodobnostné sledovanie)';

  @override
  String get pitchAlgoPyinDescription =>
      'Pravdepodobnostne sleduje viacero možných tónov a vyhladzuje ich priebeh v čase.';

  @override
  String get octaveJumpGate => 'Potlačenie skokov o oktávu pri nasadení';

  @override
  String get octaveJumpGateSummary =>
      'Potláča krátke skoky o oktávu pri nasadení tónu, napríklad pre vyššie harmonické pri zábere sláčika.';

  @override
  String get medianFilter => 'Mediánový filter proti chveniu';

  @override
  String get medianFilterSummary =>
      'Vážený medián troch meraní pred kĺzavým priemerom bez oneskorenia potláča výkyvy pri vysokých tónoch huslí.';

  @override
  String get acousticWeighting => 'Akustické váženie';

  @override
  String get acousticWeightingSummary =>
      'Váženie A podľa ľudského sluchu potláča sieťový brum 50/60 Hz a hluk vetrania.';

  @override
  String get acousticWeightingNone => 'Ploché (bez váženia)';

  @override
  String get acousticWeightingNoneDescription =>
      'Lineárna frekvenčná odozva bez filtrovania.';

  @override
  String get acousticWeightingA => 'Váženie A (sluch, potláča brum)';

  @override
  String get acousticWeightingADescription =>
      'Váženie A podľa IEC 61672 potláča brum a hluk vetrania (odporúčané).';

  @override
  String get acousticWeightingC => 'Váženie C (vysoká hlasitosť)';

  @override
  String get acousticWeightingCDescription =>
      'Štandardné váženie C pre vysoký akustický tlak.';

  @override
  String get instrumentTuner => 'Nástrojová ladička';

  @override
  String get scientificTuner => 'Vedecká ladička';

  @override
  String get selectInstrument => 'Vybrať nástroj';

  @override
  String get referencePitchDialogTitle => 'Referenčný tón A4 (Hz)';

  @override
  String get unlock => 'Odomknúť';

  @override
  String get retry => 'Skúsiť znova';

  @override
  String get dismiss => 'Zavrieť';

  @override
  String get resetTo440hz => 'Obnoviť 440 Hz';

  @override
  String get exportWav => 'Exportovať WAV';

  @override
  String recordingExported(String filename) {
    return 'Nahrávka exportovaná: $filename';
  }

  @override
  String get noRecordingData => 'Žiadna nahrávka na export';

  @override
  String exportFailed(String error) {
    return 'Export zlyhal: $error';
  }

  @override
  String get restoreAutoDetection => 'Obnoviť automatickú detekciu';

  @override
  String lockedString(String note) {
    return 'Uzamknutá struna: $note';
  }

  @override
  String get italian => 'Taliančina';

  @override
  String get russian => 'Ruština';

  @override
  String get japanese => 'Japončina';

  @override
  String get portuguese => 'Portugalčina';

  @override
  String get czech => 'Čeština';

  @override
  String get swedish => 'Švédčina';

  @override
  String get spanish => 'Španielčina';

  @override
  String get vietnamese => 'Vietnamčina';

  @override
  String get keepScreenOnDesc => 'Udrží displej zapnutý pri ladení';

  @override
  String get toleranceDesc => 'Prah zeleného indikátora presnosti';

  @override
  String get preferFlatDesc => 'Zobrazovať znížené tóny (♭)';

  @override
  String get chromaticAsStaffDesc => 'Osnova v chromatickom režime';

  @override
  String get sensitivityDesc => 'Prah vstupu na zistenie tónu';

  @override
  String get octaveJumpGateDesc => 'Potláča krátke zdvojenie tónu pri nasadení';

  @override
  String get medianFilterDesc => 'Filtruje výkyvy v jednej snímke';

  @override
  String get scientificModeDesc => 'Zobraziť spektrum FFT a analýzu korelácie';

  @override
  String get numMovingAverageDesc => 'Počet meraní na vyhladenie výkyvov';

  @override
  String get windowSizeDesc => 'Počet vzoriek v pamäti analýzy';

  @override
  String get pitchSearchFloor => 'Dolná hranica hľadania';

  @override
  String get overlapDesc => 'Prekrytie susedných snímok analýzy';

  @override
  String get pitchHistoryDurationDesc => 'Časový úsek grafu výšky tónu';

  @override
  String get jumpToNewPitchDirect => 'Ihneď prejsť na novú výšku tónu';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Po $count podobných meraniach';
  }

  @override
  String get audioCaptureDesc => 'Dĺžka pamäte WAV (0 s vypne export)';

  @override
  String get audioCaptureDisabled => 'Vypnuté';

  @override
  String get displayOnLockScreenDesc =>
      'Používať ladičku na uzamknutej obrazovke';

  @override
  String get resetAllSettingsDesc => 'Obnoviť výrobné nastavenia';

  @override
  String get aboutTunerDesc => 'Verzia a technické údaje';

  @override
  String get resetSettingsConfirmTitle => 'Obnoviť nastavenia';

  @override
  String get resetSettingsConfirmMessage =>
      'Obnoviť všetky výrobné nastavenia? Túto akciu nemožno vrátiť späť.';

  @override
  String get algorithmMpmDesc =>
      'Vysoká presnosť a potlačenie oktávových skokov pri strunách.';

  @override
  String get algorithmTwmDesc =>
      'Porovnanie spektra pre bohaté aj neharmonické alikvotné tóny.';

  @override
  String get algorithmClassicDesc =>
      'Autokorelácia FFT s parabolickým odhadom vrcholu.';

  @override
  String get algorithmJacobsenDesc =>
      'Vylepšená interpolácia troch zložiek fázového vokodéra.';

  @override
  String get algorithmPyinDesc =>
      'Sledovanie kandidátov v čase pomocou Viterbiho algoritmu.';

  @override
  String get weightingNone => 'Žiadne (ploché)';

  @override
  String get weightingNoneDesc => 'Nevážené lineárne zvukové spektrum.';

  @override
  String get windowingTophatDesc =>
      'Bez útlmu okna (najvyššie frekvenčné rozlíšenie).';

  @override
  String get windowingHammingDesc =>
      'Stredné potlačenie bočných lalokov (−42 dB).';

  @override
  String get windowingHanningDesc =>
      'Hladké okno cos² s prudkým poklesom bočných lalokov.';

  @override
  String get pureBlackOled => 'Úplná čierna (OLED)';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get confirm => 'Potvrdiť';

  @override
  String get actions => 'Akcie';

  @override
  String get searchStretchTuningsHint => 'Hľadať roztiahnuté ladenia…';

  @override
  String get deleteStretchTuning => 'Odstrániť roztiahnuté ladenie';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Odstrániť „$name“?';
  }

  @override
  String get newStretchTuning => 'Nové roztiahnuté ladenie';

  @override
  String get noStretchPointsDefined =>
      'Žiadne body.\nŤuknutím na + pridáte bod.';

  @override
  String get editStretchPoint => 'Upraviť bod';

  @override
  String get addStretchPoint => 'Pridať bod';

  @override
  String get frequencyHz => 'Frekvencia (Hz)';

  @override
  String get stretchCents => 'Roztiahnutie (centy)';

  @override
  String get frequencyMustBeIncreasing => 'Musí byť väčšia ako predošlá';

  @override
  String get createNewStretchTuning => 'Vytvoriť roztiahnuté ladenie';

  @override
  String get predefinedSection => 'PREDVOLENÉ';

  @override
  String get customSection => 'VLASTNÉ';

  @override
  String get searchInstruments => 'Hľadať nástroje…';

  @override
  String get customInstruments => 'Vlastné nástroje';

  @override
  String get predefinedInstruments => 'Predvolené nástroje';

  @override
  String get newInstrument => 'Nový nástroj';

  @override
  String get deleteInstrument => 'Odstrániť nástroj';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Odstrániť „$name“?';
  }

  @override
  String get instrumentNameEmpty => 'Názov nástroja nesmie byť prázdny';

  @override
  String get addString => 'Pridať strunu';

  @override
  String get deleteString => 'Odstrániť strunu';

  @override
  String get selectIcon => 'Vybrať ikonu';

  @override
  String get duplicate => 'Duplikovať';

  @override
  String get guitarDropD => '6-strunová gitara (Drop D)';

  @override
  String get guitarDadgad => '6-strunová gitara (DADGAD)';

  @override
  String get guitarOpenD => '6-strunová gitara (Open D)';

  @override
  String get guitarOpenG => '6-strunová gitara (Open G)';

  @override
  String get banjo => '5-strunové bendžo';

  @override
  String get mandolin => 'Mandolína';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'Rozhranie a vzhľad';

  @override
  String get waveformStrokeWidth => 'Hrúbka čiary priebehu';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Hrúbka čiary grafu tónu: $width px';
  }

  @override
  String get aboutApp => 'O aplikácii';

  @override
  String get aboutAppSummary =>
      'Verzia, kód, licencia a oznámenia tretích strán';

  @override
  String get appDescription =>
      'Presná multiplatformová chromatická ladička s pokročilým spracovaním zvuku a historickými ladeniami.';

  @override
  String get version => 'Verzia';

  @override
  String get sourceCode => 'Úložisko zdrojového kódu';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licencia';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Licencie tretích strán';

  @override
  String get thirdPartyLicensesSummary =>
      'Licencie otvoreného softvéru a autorské práva';

  @override
  String get viewDetails => 'Zobraziť podrobnosti';

  @override
  String get notationSettings => 'Systém notácie';

  @override
  String get notationSettingsSummary => 'Názvy nôt a označenie oktáv';

  @override
  String get octaveNotation => 'Označenie oktáv';

  @override
  String get notationStandard => 'Štandardná (regionálna)';

  @override
  String get notationStandardDesc =>
      'Miestne názvy (C, D, E, F, G, A, B/H podľa jazyka)';

  @override
  String get notationInternationalDesc => 'Latinské názvy s B bez H';

  @override
  String get notationSolfegeDesc => 'Pevné Do (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Juhoindická notácia svara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Severoindická notácia svara s variantmi Komal a Tivra';

  @override
  String get notationByzantineDesc =>
      'Východné liturgické neumy (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Vietnamské ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Vedecká (C4, A4)';

  @override
  String get octaveScientificDesc => 'Vedecká notácia s číslom oktávy';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Helmholtzova notácia s dolnými a hornými čiarkami';

  @override
  String get mpmParams => 'Parametre algoritmu MPM';

  @override
  String get mpmCutoffClarity => 'Prah čistoty';

  @override
  String get mpmCutoffClaritySummary =>
      'Prah normalizovaného štvorcového rozdielu na zistenie periodicity';

  @override
  String get mpmPeakThresholdRatio => 'Pomer prahu vrcholu';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Podiel maxima na prijatie subharmonického vrcholu';

  @override
  String get twmParams => 'Parametre algoritmu TWM';

  @override
  String get twmMaxHarmonics => 'Najvyšší počet harmonických';

  @override
  String get twmMaxHarmonicsSummary =>
      'Počet vrcholov porovnaných s možným základným tónom';

  @override
  String get twmInharmonicity => 'Neharmonickosť struny (B)';

  @override
  String get twmInharmonicitySummary =>
      'Koeficient disperzie tuhých strún klavíra a čembala';

  @override
  String get twmMaxMismatchError => 'Prah najväčšej odchýlky';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Prah na odmietnutie nezhodných spektrálnych vrcholov';

  @override
  String get staffDisplaySettings => 'Možnosti osnovy';

  @override
  String get showStaffTargetNote => 'Zobraziť cieľovú notu na osnove';

  @override
  String get showStaffTargetNoteSummary =>
      'Zobraziť hlavičku referenčnej noty na osnove';

  @override
  String get showStaffCurrentNote => 'Zobraziť aktuálny tón na osnove';

  @override
  String get showStaffCurrentNoteSummary =>
      'Zobraziť spievaný alebo hraný tón na osnove v reálnom čase';

  @override
  String get information => 'Informácie';

  @override
  String get importAndAnalyzeAudio => 'Importovať a analyzovať zvuk';

  @override
  String get importAudioTitle => 'Importovať zvuk na analýzu';

  @override
  String get selectAudioSourcePrompt =>
      'Vyberte zdroj zvuku na analýzu offline';

  @override
  String get chooseAudioFileTitle => 'Vybrať zvukový súbor zo zariadenia…';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Dekódovanie a analýza zvuku…';

  @override
  String get audioDecodingNoticeTitle => 'Dekódovanie zvuku';

  @override
  String failedToLoadAudio(String error) {
    return 'Zvuk sa nepodarilo načítať: $error\n\nPodporované sú WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Záznam WAV uložený: $target ($bytes bajtov)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Zatiaľ nie je k dispozícii žiadny záznam';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Uloženie záznamu WAV zlyhalo: $error';
  }

  @override
  String get audioPitchAnalysis => 'Analýza výšky tónu';

  @override
  String get reanalyzeAudio => 'Znova analyzovať zvuk';

  @override
  String get analyze => 'Analyzovať';

  @override
  String get changeAlgorithmWeighting => 'Zmeniť algoritmus alebo váženie';

  @override
  String get openAnotherAudioFile => 'Otvoriť iný zvukový súbor';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Opätovná analýza zlyhala: $error';
  }

  @override
  String get playAction => 'Prehrať';

  @override
  String get pauseAction => 'Pozastaviť';

  @override
  String get muteAction => 'Stíšiť';

  @override
  String get unmuteAction => 'Zapnúť zvuk';

  @override
  String framesCount(int count) {
    return 'Počet snímok: $count';
  }

  @override
  String samplesCount(int count) {
    return 'Počet vzoriek: $count';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Stupnica: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Presná akustická ladička';

  @override
  String get scaleIntervals => 'Intervaly stupnice';

  @override
  String get noteColumn => 'Nota';

  @override
  String get centsColumn => 'Centy';

  @override
  String get ratioColumn => 'Pomer';

  @override
  String get centsOffsetColumn => 'Odchýlka v centoch';

  @override
  String get scaleDegreeIntervalsCents => 'Intervaly stupňov (centy)';

  @override
  String get harmonicFrequencyRatios => 'Pomery harmonických frekvencií';

  @override
  String get commaLegend =>
      'PC = pytagorovská koma (531441/524288), SC = syntonická koma (81/80), S = schizma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Základný tón: $root';
  }

  @override
  String get fifthColumn => 'Kvinta';

  @override
  String get modificationColumn => 'Úprava';

  @override
  String get offsetColumn => 'Posun';

  @override
  String fifthIndex(int index) {
    return 'Kvinta $index';
  }

  @override
  String get closingGap => 'Záverečný rozdiel';

  @override
  String get closingFifthFC => 'F – C (uzavretie)';

  @override
  String get importScl => 'Importovať .scl';

  @override
  String get exportScl => 'Exportovať .scl';

  @override
  String get exportSclTitle => 'Exportovať Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nové vlastné ladenie';

  @override
  String get invalidSclFile => 'Neplatný súbor Scala (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Import .scl zlyhal: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Export .scl zlyhal: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Odstrániť vlastné ladenie „$name“?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return 'Počet krokov na oktávu: $count';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Musí byť > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Upraviť názov noty č. $index';
  }

  @override
  String get noteNameLabel => 'Názov noty';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Zadajte počet krokov na oktávu ($min – $max)';
  }

  @override
  String get pleaseEnterNumber => 'Zadajte číslo';

  @override
  String get invalidInteger => 'Neplatné celé číslo';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Hodnota musí byť od $min do $max';
  }

  @override
  String get invalidStretchTuningFile =>
      'Neplatný súbor roztiahnutého ladenia.';

  @override
  String importedStretchName(int index) {
    return 'Importované roztiahnutie $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Import roztiahnutých ladení zlyhal: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Export roztiahnutých ladení zlyhal: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exportovať vlastné roztiahnuté ladenia';

  @override
  String get importStretchTunings => 'Importovať roztiahnuté ladenia';

  @override
  String get frequencyRequired => 'Zadajte frekvenciu';

  @override
  String get mustBePositiveNumber => 'Číslo musí byť kladné';

  @override
  String get mustBeMax50000Hz => 'Najviac 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frekvencia už existuje';

  @override
  String get stretchRequired => 'Zadajte roztiahnutie';

  @override
  String get mustBeValidNumber => 'Zadajte platné číslo';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Hodnota musí byť od −1200 do +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Oktáva $octave';
  }

  @override
  String get standardPresets => 'Predvoľby';

  @override
  String get preset440Concert => '440 Hz (koncert)';

  @override
  String get preset442Symphony => '442 Hz (symfónia)';

  @override
  String get preset415Baroque => '415 Hz (barok)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Neplatný formát čísla';

  @override
  String get frequencyMustBeGreaterThanZero => 'Frekvencia musí byť kladná';

  @override
  String get invalidInstrumentFile => 'Neplatný súbor nástrojov.';

  @override
  String failedToImportInstruments(String error) {
    return 'Import nástrojov zlyhal: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Export nástrojov zlyhal: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportovať vlastné nástroje';

  @override
  String get importInstruments => 'Importovať nástroje';

  @override
  String get allSemitonesChromatic => 'Všetky poltóny (chromaticky)';

  @override
  String get customInstrumentDefaultName => 'Vlastný nástroj';

  @override
  String stringsPreviewCount(int count) {
    return 'Ukážka strún ($count)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Tón struny č. $index: $note';
  }

  @override
  String get accidentalLabel => 'Posuvka: ';

  @override
  String get naturalAccidental => 'Odrážka (♮)';

  @override
  String get sharpAccidental => 'Krížik (♯)';

  @override
  String get flatAccidental => 'Béčko (♭)';

  @override
  String get octaveLabel => 'Oktáva: ';

  @override
  String get selectClef => 'Vybrať kľúč';

  @override
  String get microphoneSilentMuted =>
      'Mikrofón je tichý. Skontrolujte hardvérový vypínač.';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Prístup k mikrofónu je zamietnutý. Povoľte ho v nastaveniach.';

  @override
  String get temperamentEditorTitle => 'Editor ladenia';

  @override
  String get numberOfNotesTitle => 'Počet nôt';

  @override
  String get deleteLabel => 'Odstrániť';

  @override
  String get editLabel => 'Upraviť';

  @override
  String get oscilloscope => 'Osciloskop';

  @override
  String get shareFile => 'Zdieľať';

  @override
  String failedToShare(String error) {
    return 'Zdieľanie zlyhalo: $error';
  }

  @override
  String get showQuickSettingsBar => 'Zobraziť dolný panel';

  @override
  String get showQuickSettingsBarDesc =>
      'Dole zobraziť skratky pre referenčný tón, ladenie, posuvku a roztiahnutie';

  @override
  String get scientificSections => 'Časti vedeckej ladičky';

  @override
  String get scientificSectionsDesc =>
      'Zapnúť alebo usporiadať panely vedeckej ladičky';

  @override
  String get scientificSectionSpectrum => 'Frekvenčné spektrum (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Autokorelácia / osciloskop';

  @override
  String get scientificSectionPitchHistory => 'História výšky tónu';

  @override
  String get scientificSectionNoteStaff => 'Notová osnova';

  @override
  String get microphoneAccessTitle => 'Prístup k mikrofónu';

  @override
  String get insufficientAudioForPitch =>
      'Nedostatok vzoriek na analýzu výšky tónu.';

  @override
  String get playbackUnavailable =>
      'Prehrávanie nie je dostupné. Analýzu si môžete prezrieť.';

  @override
  String get scrollStringsToCenter => 'Posunúť struny do stredu';

  @override
  String get scrollToNextMatchingString => 'Prejsť na ďalšiu zhodnú strunu';

  @override
  String get pitchHistoryNoteSpacing => 'Rozstupy v grafe tónu';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Upraviť zvislý rozstup nôt v grafe';

  @override
  String get pitchHistoryExponentialScale =>
      'Skutočná stupnica tónov (exponenciálna)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Lineárna os frekvencie zväčšuje vzdialenosť nôt exponenciálne';

  @override
  String get metroAppName => 'Metronóm';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Doba';

  @override
  String get metroSixteenth => 'Šestnástina';

  @override
  String get metroEighth => 'Osmina';

  @override
  String get metroQuarter => 'Štvrtina';

  @override
  String get metroBeatsPerMinute => 'Počet úderov za minútu';

  @override
  String get metroSound => 'Zvuk';

  @override
  String get metroNoteValue => 'Hodnota noty';

  @override
  String get metroRhythm => 'Rytmus';

  @override
  String get metroSpeedIncrement => 'Krok tempa';

  @override
  String get metroSpeedLimits => 'Hranice tempa';

  @override
  String get metroMinimumSpeed => 'Najnižšie tempo';

  @override
  String get metroMaximumSpeed => 'Najvyššie tempo';

  @override
  String get metroSpeedChangingSensitivity => 'Citlivosť zmeny tempa';

  @override
  String get metroTapIn => 'Vyťukať tempo';

  @override
  String get metroAlternate => 'Striedanie';

  @override
  String get metroBounce => 'Odskok';

  @override
  String get metroBlink => 'Blikanie';

  @override
  String get metroTickVisualization => 'Zobrazenie doby';

  @override
  String get metroMinimize => 'Zbaliť';

  @override
  String get metroMaximize => 'Rozbaliť';

  @override
  String get metroOff => 'Vypnuté';

  @override
  String metroLineN(int count) {
    return 'Riadok $count';
  }

  @override
  String get metroAddNoteline => 'Pridať riadok nôt';

  @override
  String metroNSelected(int count) {
    return 'Počet vybratých nôt $count';
  }

  @override
  String get metroReset => 'Obnoviť';

  @override
  String get metroVolume => 'Hlasitosť';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Hlasitosť, $percent %';
  }

  @override
  String get metroMoveLeft => 'Posunúť doľava';

  @override
  String get metroMoveRight => 'Posunúť doprava';

  @override
  String get metroMoveDown => 'Posunúť nadol';

  @override
  String get metroMoveUp => 'Posunúť nahor';

  @override
  String get metroBaseDrum => 'Veľký bubon';

  @override
  String get metroSnare => 'Malý bubon';

  @override
  String get metroSticks => 'Paličky';

  @override
  String get metroWoodblock => 'Drevený blok';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Pomlčka';

  @override
  String get metroPlaybackError =>
      'Metronóm sa nepodarilo spustiť. Skúste to znova.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count krokov na cm',
      few: '$count kroky na cm',
      one: '$count krok na cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Vybrať riadok alebo zrušiť výber';

  @override
  String get metroSaveError => 'Nastavenia metronómu sa nepodarilo uložiť.';

  @override
  String get metroTuning => 'Ladenie';

  @override
  String get metroAddEffect => 'Pridať efekt';

  @override
  String get metroRandomMute => 'Náhodné stíšenie';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Náhodné stíšenie, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Pravdepodobnosť stíšenia: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Noty sú vždy stíšené';

  @override
  String get metroNoNotesMuted => 'Noty sa nikdy nestíšia';

  @override
  String get metroStartAtNthCycle => 'Začať od cyklu';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Začať od cyklu $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Hodnota musí byť väčšia ako nula.';

  @override
  String get metroModifyBpm => 'Zmeniť tempo';

  @override
  String get metroChangeBy => 'Zmeniť o';

  @override
  String get metroEvery => 'Každých';

  @override
  String get metroCycles => 'cyklov';

  @override
  String get metroStopAt => 'Zastaviť pri';

  @override
  String get metroStopPlaybackAtLimit => 'Zastaviť prehrávanie na hranici';

  @override
  String get metroPlaybackStopsAtLimit => 'Prehrávanie sa na hranici zastaví';

  @override
  String get metroLimitReached => 'Hranica dosiahnutá';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Zastaviť pri $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm každých $count cyklov',
      few: '$delta bpm každé $count cykly',
      one: '$delta bpm každý cyklus',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Zmena ($delta bpm) nie je násobkom kroku ($step bpm). Tempo sa zaokrúhli.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Hranica $limit bpm je mimo rozsahu $minimum–$maximum bpm a nemožno ju dosiahnuť.';
  }

  @override
  String get metroStopPlayback => 'Zastaviť prehrávanie';

  @override
  String get metroCyclesUntilStop => 'Počet cyklov do zastavenia';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Počet cyklov do zastavenia: $count';
  }

  @override
  String get metroTapAutoStart => 'Automatické spustenie';

  @override
  String get metroPlayAfterTaps => 'Počet ťuknutí pred spustením';

  @override
  String metroTapCount(int count) {
    return 'Vyťukať tempo ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spustiť po $count ťuknutiach',
      one: 'Spustiť po 1 ťuknutí',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Pre vyššiu presnosť ťukajte ďalej ($count)';
  }

  @override
  String get metroStopwatch => 'Stopky';

  @override
  String get metroTakeTime => 'Merať čas';

  @override
  String get metroCountBars => 'Počítať takty';

  @override
  String get metroCountBeats => 'Počítať doby';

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
  String get metroSceneName => 'Názov scény';

  @override
  String get metroSaveScene => 'Uložiť scénu';

  @override
  String get metroSaveAs => 'Uložiť ako …';

  @override
  String get metroEditScene => 'Upraviť scénu';

  @override
  String get metroCopyScene => 'Kopírovať scénu';

  @override
  String get metroNewScene => 'Nová';

  @override
  String get metroNoScenes => 'Zatiaľ nie sú uložené žiadne scény.';

  @override
  String get metroCompactView => 'Kompaktné zobrazenie';

  @override
  String get metroDetailedView => 'Podrobné zobrazenie';

  @override
  String get metroFollowTheme => 'Podľa hlavnej témy';

  @override
  String get metroPreviousScene => 'Predchádzajúca scéna';

  @override
  String get metroNextScene => 'Nasledujúca scéna';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Načítava sa $count scén.',
      few: 'Načítavajú sa $count scény.',
      one: 'Načítava sa 1 scéna.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Zdieľať položky';

  @override
  String get metroExportScenes => 'Uložiť položky do súboru';

  @override
  String get metroImportScenes => 'Načítať položky zo súboru';

  @override
  String get metroNoScenesToSave => 'Nie sú žiadne položky na uloženie.';

  @override
  String get metroNoScenesToShare => 'Nie sú žiadne položky na zdieľanie.';

  @override
  String get metroSceneWriteFailed => 'Položky sa nepodarilo zapísať do súboru';

  @override
  String get metroSounds => 'Zvuky';

  @override
  String get metroPercussion => 'Bicie nástroje';

  @override
  String get metroSineWaves => 'Sínusové vlny';

  @override
  String get metroSoundEditor => 'Editor zvuku';

  @override
  String get metroChooseSound => 'Vybrať zvuk';

  @override
  String get metroOpenFile => 'Otvoriť súbor';

  @override
  String get metroBuiltInSound => 'Vybrať vstavaný zvuk';

  @override
  String get metroBankName => 'Názov zvukovej banky';

  @override
  String get metroCopyNoun => 'Kópia';

  @override
  String get metroSine => 'Sínus';

  @override
  String get metroDuration => 'Trvanie';

  @override
  String get metroSoundLoading => 'Načítava sa …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Skrátené na $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importovaných $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Súbor sa nepodarilo načítať.';

  @override
  String get metroVibrationDuration => 'Trvanie vibrácií';

  @override
  String get metroAudition => 'Vypočuť zvuk';

  @override
  String get metroCreateBank => 'Vytvoriť zvukovú banku';

  @override
  String get metroVisualization => 'Vizualizácia';

  @override
  String get metroDelayVisualEffects => 'Oneskorenie vizuálnych efektov';

  @override
  String get metroSpeedSelection => 'Výber tempa';

  @override
  String get metroVibration => 'Vibrácie';

  @override
  String get metroVibratingNotes => 'Vibrovať pri notách';

  @override
  String get metroVibrationStrength => 'Intenzita vibrácií';

  @override
  String get metroVibrationDelay => 'Oneskorenie vibrácií';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Vzorkovacia frekvencia';

  @override
  String get metroQueue => 'Zvukový front';

  @override
  String get metroTranslations => 'Preklady';

  @override
  String get metroAudioApi => 'Zvukové API';
}
