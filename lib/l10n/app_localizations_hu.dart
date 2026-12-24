// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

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
  String get windowingFunction => 'Ablakozási függvény';

  @override
  String get windowHamming => 'Hamming ablak';

  @override
  String get windowHann => 'Hann ablak';

  @override
  String get noWindow => 'Nincs ablakozási függvény';

  @override
  String get appearance => 'Téma';

  @override
  String get darkAppearance => 'Sötét megjelenés';

  @override
  String get lightAppearance => 'Világos megjelenés';

  @override
  String get systemAppearance => 'Rendszert követő megjelenés';

  @override
  String get darkAppearanceShort => 'Sötét';

  @override
  String get lightAppearanceShort => 'Világos';

  @override
  String get systemAppearanceShort => 'Automatikus';

  @override
  String get settings => 'Beállítások';

  @override
  String get overlap => 'Ablakok átlapolása';

  @override
  String get windowSize => 'Ablakok mérete';

  @override
  String get minimumFrequency => 'Legkisebb frekvencia: ';

  @override
  String get pitchHistoryDuration => 'Hangmagasság-előzmények hossza';

  @override
  String get pitchHistoryNumFaultyValues => 'Új hangmagasságra ugrás';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hasonló hangmagasság-eredmény után',
      one: 'Ugrás közvetlenül az új hangmagasság-eredményre',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Mozgóátlag';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hangmagasság-eredmény átlagolása',
      one: 'Nincs átlagolás',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Névjegy';

  @override
  String aboutMessage(String version) {
    return 'Hangoló alkalmazás\nVerzió: $version\nLicenc: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Összes beállítás alaphelyzetbe állítása';

  @override
  String get resetSettingsPrompt =>
      'Biztos, hogy alaphelyzetbe állítja az összes beállítást?';

  @override
  String get yes => 'Igen';

  @override
  String get no => 'Nem';

  @override
  String get autocorrelation => 'autokorreláció';

  @override
  String get pitchHistory => 'hangmagasság-előzmények';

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
  String get keepScreenOn => 'Képernyő bekapcsolva tartása';

  @override
  String get displayOnLockScreen => 'Megjelenítés zárolt képernyőn';

  @override
  String get samples => 'minták';

  @override
  String get scientificMode => 'Tudományos mód';

  @override
  String get toleranceInCents => 'Tűrés';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Szakértő';

  @override
  String get basic => 'Alapvetők';

  @override
  String get others => 'Egyebek';

  @override
  String get chromatic => 'Kromatikus';

  @override
  String get guitarEadgbe => '6 húros gitár';

  @override
  String get bassEadg => '4 húros basszusgitár';

  @override
  String get bassBeadg => '5 húros basszusgitár';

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
  String get cSolfege => 'dó';

  @override
  String get dSolfege => 'ré';

  @override
  String get eSolfege => 'mi';

  @override
  String get fSolfege => 'fá';

  @override
  String get gSolfege => 'szó';

  @override
  String get aSolfege => 'lá';

  @override
  String get bSolfege => 'ti';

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
  String get notation => 'Jelölés';

  @override
  String get notationRegional => 'Alapértelmezett';

  @override
  String get notationRegionalDescription => 'C-D-E-…-H';

  @override
  String get notationSolfege => 'Szolfézs';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Nemzetközi';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Hegedű';

  @override
  String get abort => 'Megszakítás';

  @override
  String get instrumentName => 'Hangszer neve';

  @override
  String get addNote => 'Hangjegy hozzáadása';

  @override
  String get deleteNote => 'Hangjegy törlése';

  @override
  String get latelyDetectedNotes => 'Nemrég észlelt hangjegyek';

  @override
  String get done => 'Kész';

  @override
  String get editInstrument => 'Hangszer szerkesztése';

  @override
  String get predefinedItems => 'Alapértelmezett';

  @override
  String get customItem => 'Egyéni';

  @override
  String fileEmpty(String filename) {
    return 'A fájl üres: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'A fájl érvénytelen: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elem észlelve',
      one: '$count elem észlelve',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Visszavonás';

  @override
  String get pickIcon => 'Válasszon ikont';

  @override
  String copyExtension(String name) {
    return '$name (másolat)';
  }

  @override
  String get failedToArchiveItems => 'Az elemek fájlba írása sikertelen';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elem írása ide: „$filename”.',
      one: '$count elem írása ide: „$filename”.',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Nincsenek mentendő elemek.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hangszer betöltése',
      one: '$count hangszer betöltése',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hangolás betöltése',
      one: '$count hangolás betöltése',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nyújtott hangolás betöltése',
      one: '$count nyújtott hangolás betöltése',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Jelenlegi lista lecserélése';

  @override
  String get prependCurrentList => 'Jelenlegi lista elé fűzés';

  @override
  String get appendCurrentList => 'Jelenlegi lista mögé fűzés';

  @override
  String get share => 'Elemek megosztása';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elem megosztása',
      one: '$count elem megosztása',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Elemek betöltése fájlból';

  @override
  String get saveToDisk => 'Elemek fájlba mentése';

  @override
  String get preferFlat => '\\u266D előnyben részesítése a \\u266F-tel szemben';

  @override
  String get violaCgda => 'Brácsa';

  @override
  String get celloCgda => 'Cselló';

  @override
  String get doubleBassEadg => 'Nagybőgő';

  @override
  String get equalTemperament12 => 'Egyenletes hangolás';

  @override
  String equalTemperamentX(int divisions) {
    return '$divisions hangjegyes kiegyenlített hangolás';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hangjegy oktávonként',
      one: '$count hangjegy oktávonként',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Püthagoraszi hangolás';

  @override
  String get pythagoreanTuningAbbr => 'Püthagoraszi';

  @override
  String get pureTuning => 'Tiszta hangolás';

  @override
  String get pureTuningDesc => 'Ötfokú, aszimmetrikus skála';

  @override
  String get pureTuningAbbr => 'Kiegyenlített';

  @override
  String get quarterCommaMeanTone => '¼ kommás középhang';

  @override
  String get quarterCommaMeanToneDesc => 'Tiszta nagytercek';

  @override
  String get quarterCommaMeanToneAbbr => '¼ kommás középhang';

  @override
  String get thirdCommaMeanTone => '⅓ kommás középhang';

  @override
  String get thirdCommaMeanToneDesc => 'Tiszta kistercek';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ kommás középhang';

  @override
  String get fifthCommaMeanTone => '⅕ kommás középhang';

  @override
  String get fifthCommaMeanToneDesc => 'Tiszta diatónikus félhangok';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ kommás középhang';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => '¼ kommás osztások';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => '⅓ kommás felosztások';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Egyéb ¼ kommás felosztások';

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
  String get kirnberger1Desc => 'Egy szintonikus komma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ szintonikus kommás felosztások';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ szintonikus kommás felosztások';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Faluhoz, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Kisvároshoz, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Nagyvároshoz, 1732';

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
  String get referenceFrequency => 'Referenciafrekvencia';

  @override
  String get referenceNote => 'Referenciahang';

  @override
  String get frequency => 'Frekvencia';

  @override
  String get temperament => 'Hangolás';

  @override
  String get rootNote => 'Kulcshangjegy';

  @override
  String get testTuning => 'Teszthangolás';

  @override
  String get details => 'Részletek';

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
      'pC: püthagoraszi komma, 531441\\u2044524288\nsC: szintonikus komma, 81\\u204480\nsch: szkizma, 32805\\u204432768';

  @override
  String get circleOfFifths => 'Kvintkör';

  @override
  String get setDefault => 'Alaphelyzetbe állítás';

  @override
  String get acknowledged => 'Értettem';

  @override
  String get blackNightMode => 'Fekete háttér sötét módban';

  @override
  String get systemColorAccents => 'Rendszer kiemelőszínei';

  @override
  String get incorrectTemperament => 'Nem kompatibilis hangolás!';

  @override
  String get keySignatureSharp =>
      'Előjegyzés: eggyel több kereszt vagy eggyel kevesebb bé';

  @override
  String get keySignatureFlat =>
      'Előjegyzés: eggyel több bé vagy eggyel kevesebb kereszt';

  @override
  String get staffClef => 'Kulcs';

  @override
  String get staffTargetShort => 'Cél';

  @override
  String get staffCurrentShort => 'Aktuális';

  @override
  String get staffDeviationShort => 'Eltérés';

  @override
  String get staffClefGrand => 'Zongora (violin és basszus)';

  @override
  String get staffClefTreble => 'Violinkulcs';

  @override
  String get staffClefTenor => 'Tenorkulcs (oktáv-violin)';

  @override
  String get staffClefBass => 'Basszuskulcs';

  @override
  String get chromaticAsStaff => 'Kromatikus hangoló kottasorral';

  @override
  String get chromaticAsStaffSummary =>
      'Célhang megjelenítése kottasorban a hanglista helyett';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Az új hangoláshoz a referenciahang módosítása szükséges!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Felvétel';

  @override
  String captureDuration(int seconds) {
    return 'Felvétel hossza: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Felvétel letiltása';

  @override
  String get saCarnatic => 'Sza';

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
  String get notationCarnatic => 'Karnátikus';

  @override
  String get notationCarnaticDescription => 'Sa-Ri₁-Ri₂-…-Ni₂';

  @override
  String get saHindustani => 'Sza';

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
  String get notationHindustani => 'Hindusztáni';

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
  String get notationByzantine => 'Bizánci';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Bővített ¼ kommás középhang';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Tiszta nagytercek, 15 hangjegy';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Bővített ¼ kommás középhang';

  @override
  String get sensitivity => 'Érzékenység';

  @override
  String get deleteItems => 'Elemek törlése';

  @override
  String get databaseEmptyShare => 'Nincsenek megosztandó elemek.';

  @override
  String get audioRecordPermissionRationale =>
      'Adjon mikrofon-hozzáférést a hangolás megkezdéséhez.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'A hangfelvétel nem támogatott ezekkel a beállításokkal (hiba: $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Nem érhető el a mikrofon. Lehet, hogy egy másik alkalmazás használja.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Mikrofonos felvétel sikertelen (hiba: $error). Lehet, hogy egy másik alkalmazás használja.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Hangfájl írása: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Nem lett hangfájl írva.';

  @override
  String get instruments => 'Hangszerek';

  @override
  String get edit => 'Szerkestés';

  @override
  String get copy => 'Másolás';

  @override
  String get delete => 'Törlés';

  @override
  String get temperaments => 'Hangolások';

  @override
  String get save => 'Mentés';

  @override
  String get temperamentEditor => 'Hangolás szerkesztése';

  @override
  String get noteNumber => 'Hangjegyek száma';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Oktáveltolás';

  @override
  String get ratio => 'arány';

  @override
  String get temperamentName => 'hangolás neve';

  @override
  String get temperamentAbbreviation => 'Rövidítés';

  @override
  String get temperamentDescription => 'Leírás';

  @override
  String get decreasingValueError =>
      'Az értéknek nagyobbnak kell lennie az előzőnél.';

  @override
  String get missingNoteName => 'Hiányzó hangjegynév.';

  @override
  String get missingValue => 'Hiányzó cent- vagy arányérték.';

  @override
  String get duplicateNoteName => 'Ismétlődő hangjegynév.';

  @override
  String get invalidValue => 'Érvénytelen érték.';

  @override
  String maximumValueExceeded(int max) {
    return 'Legnagyobb érték túllépve: $max.';
  }

  @override
  String get edoTemperaments => 'Egyenletes hangolások';

  @override
  String get otherTemperaments => 'Egyéb hangolások';

  @override
  String get customTemperaments => 'Egyéni hangolások';

  @override
  String get searchTemperamentsHint =>
      'Hangolások keresése (pl. 19-EDO, Tiszta)...';

  @override
  String get notationVietnamese => 'Vietnámi';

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
  String get useDefault => 'Alapértelmezett használata';

  @override
  String get detectFrequency => 'Frekvencia felismerése';

  @override
  String get stretch => 'Nyújtás';

  @override
  String get stretchTuning => 'Nyújtott hangolás';

  @override
  String get noStretchTuning => 'Nincs nyújtott hangolás';

  @override
  String get stretchTuningOff => 'A nyújtott hangolás ki van kapcsolva.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback-adatok (átlag)';

  @override
  String get name => 'Name';

  @override
  String get description => 'Leírás';

  @override
  String get stretchTuningEditor => 'Nyújtott hangolás szerkesztése';

  @override
  String get stretchTuningInfo => 'Nyújtott hangolás infó';

  @override
  String get stretchedFrequency => 'Nyújtott frekvencia';

  @override
  String get inputIsNoNumber => 'A bevitt érték nem érvényes szám.';

  @override
  String get valueMustBeLargerZero =>
      'Az értéknek nagyobbnak kell lennie nullánál.';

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
    return 'A nyújtott frekvenciáknak szigorúan növekvőnek kell lenniük (előző: $prev Hz, jelenlegi: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Tudományos';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Számozott Helmholtz';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Oktáv jelölése';

  @override
  String get language => 'Nyelv';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Rendszer alapértelmezése';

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
  String get advancedAcousticDsp => 'Speciális akusztikai DSP';

  @override
  String get pitchAlgorithm => 'Hangmagasság-felismerő motor';

  @override
  String get pitchAlgorithmSummary =>
      'Válassza ki a frekvenciakövető algoritmust (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autokorreláció + Vokóder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Alapalgoritmus időtartományi autokorrelációval és FFT-fázisvokóderrel.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vokóder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      '3-bines komplex FFT-interpoláció a magas hangok fázisugrásai ellen.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      'Normalizált négyzetkülönbség-függvény (NSDF) oktávhibák ellen.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Kétirányú felhang-illesztés inharmonicitás-kompenzációval.';

  @override
  String get pitchAlgoPyin => 'pYIN (Valószínűségi folytonos követés)';

  @override
  String get pitchAlgoPyinDescription =>
      'Valószínűségi többjelöltes követés időbeli simítással.';

  @override
  String get octaveJumpGate => 'Indítási oktávugrás-kapu';

  @override
  String get octaveJumpGateSummary =>
      'Elnyomja az indításkori átmeneti oktávugrásokat.';

  @override
  String get medianFilter => 'Jitter-csökkentő mediánszűrő';

  @override
  String get medianFilterSummary =>
      '3 pontos súlyozott mediánszűrőt alkalmaz a mozgóátlag előtt.';

  @override
  String get acousticWeighting => 'Akusztikai súlyozás';

  @override
  String get acousticWeightingSummary =>
      'Az A-súlyozás csillapítja az 50/60 Hz-es hálózati búgást és a háttérzajt.';

  @override
  String get acousticWeightingNone => 'Lineáris (Súlyozás nélkül)';

  @override
  String get acousticWeightingNoneDescription =>
      'Lineáris frekvenciaválasz szűrés nélkül.';

  @override
  String get acousticWeightingA => 'A-súlyozás (Emberi hallás)';

  @override
  String get acousticWeightingADescription =>
      'IEC 61672 A-görbe; erősen csillapítja a mély búgást (Ajánlott).';

  @override
  String get acousticWeightingC => 'C-súlyozás (Nagy hangerő)';

  @override
  String get acousticWeightingCDescription =>
      'Szabványos C-súlyozási görbe nagy hangnyomásszinthez.';

  @override
  String get instrumentTuner => 'Hangszerhangoló';

  @override
  String get scientificTuner => 'Tudományos hangoló';

  @override
  String get selectInstrument => 'Hangszer kiválasztása';

  @override
  String get referencePitchDialogTitle => 'A4 referencia-frekvencia (Hz)';

  @override
  String get unlock => 'Feloldás';

  @override
  String get retry => 'Újra';

  @override
  String get dismiss => 'Bezárás';

  @override
  String get resetTo440hz => '440 Hz visszaállítása';

  @override
  String get exportWav => 'WAV exportálása';

  @override
  String recordingExported(String filename) {
    return 'Felvétel exportálva: $filename';
  }

  @override
  String get noRecordingData => 'Nincs exportálható felvételi adat';

  @override
  String exportFailed(String error) {
    return 'Exportálás sikertelen: $error';
  }

  @override
  String get restoreAutoDetection => 'Automatikus felismerés visszaállítása';

  @override
  String lockedString(String note) {
    return 'Zárolt húr: $note';
  }

  @override
  String get italian => 'Olasz';

  @override
  String get russian => 'Orosz';

  @override
  String get japanese => 'Japán';

  @override
  String get portuguese => 'Portugál';

  @override
  String get czech => 'Cseh';

  @override
  String get swedish => 'Svéd';

  @override
  String get spanish => 'Spanyol';

  @override
  String get vietnamese => 'Vietnámi';

  @override
  String get keepScreenOnDesc =>
      'Megakadályozza a képernyő kikapcsolását hangolás közben';

  @override
  String get toleranceDesc => 'A zöld pontossági jelző tűréshatára';

  @override
  String get preferFlatDesc =>
      'Módosítójelek megjelenítése béként (♭) kereszt helyett';

  @override
  String get chromaticAsStaffDesc =>
      'Kottavonal megjelenítése kromatikus módban';

  @override
  String get sensitivityDesc => 'Bemeneti jelszintküszöb a felismeréshez';

  @override
  String get octaveJumpGateDesc =>
      'Kiszűri az indítási felhang-megkétszereződéseket';

  @override
  String get medianFilterDesc => 'Kiszűri az egyetlen képkockás kiugrásokat';

  @override
  String get scientificModeDesc =>
      'FFT-spektrum és autokorrelációs nézet engedélyezése';

  @override
  String get numMovingAverageDesc => 'Minták száma a mozgóátlag-pufferben';

  @override
  String get windowSizeDesc => 'Elemzési puffer hossza mintákban';

  @override
  String get pitchSearchFloor => 'Keresési alsó határ';

  @override
  String get overlapDesc => 'Egymást követő elemzési ablakok átfedése';

  @override
  String get pitchHistoryDurationDesc =>
      'A hangmagasság-előzmény grafikon időablaka';

  @override
  String get jumpToNewPitchDirect => 'Azonnali ugrás az új hangra';

  @override
  String jumpToNewPitchMultiple(int count) {
    return '$count hasonló találat után';
  }

  @override
  String get audioCaptureDesc => 'WAV export puffer hossza (0 s kikapcsolja)';

  @override
  String get audioCaptureDisabled => 'Kikapcsolva';

  @override
  String get displayOnLockScreenDesc =>
      'Engedélyezi a hangolót zárolt képernyőn is';

  @override
  String get resetAllSettingsDesc => 'Gyári alapértékek visszaállítása';

  @override
  String get aboutTunerDesc => 'Verzió és technikai adatok';

  @override
  String get resetSettingsConfirmTitle => 'Beállítások visszaállítása';

  @override
  String get resetSettingsConfirmMessage =>
      'Biztosan visszaállít minden beállítást az alapértékre? Ez nem vonható vissza.';

  @override
  String get algorithmMpmDesc =>
      'Nagy pontosság és megbízható oktávhiba-elnyomás.';

  @override
  String get algorithmTwmDesc =>
      'Harmonikus spektrális illesztés gazdag felhangokhoz.';

  @override
  String get algorithmClassicDesc =>
      'FFT-alapú autokorreláció parabolikus csúcsillesztéssel.';

  @override
  String get algorithmJacobsenDesc =>
      '3-bines komplex fázisvokóder-interpoláció.';

  @override
  String get algorithmPyinDesc => 'Viterbi-útvonalkövetés több időszeleten át.';

  @override
  String get weightingNone => 'Nincs (Lineáris)';

  @override
  String get weightingNoneDesc => 'Súlyozatlan nyers frekvenciaspektrum.';

  @override
  String get windowingTophatDesc =>
      'Ablakolás nélküli csillapítás (legnagyobb frekvenciafelbontás).';

  @override
  String get windowingHammingDesc =>
      'Mérsékelt mellékhullám-elnyomás (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Sima cos² ablak erős oldalsó csillapítással.';

  @override
  String get pureBlackOled => 'Valódi fekete (OLED)';

  @override
  String get cancel => 'Mégse';

  @override
  String get confirm => 'Megerősítés';

  @override
  String get actions => 'Műveletek';

  @override
  String get searchStretchTuningsHint => 'Nyújtott hangolások keresése...';

  @override
  String get deleteStretchTuning => 'Nyújtott hangolás törlése';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Biztosan törli a következőt: „$name”?';
  }

  @override
  String get newStretchTuning => 'Új nyújtott hangolás';

  @override
  String get noStretchPointsDefined =>
      'Nincs pont megadva.\nÉrintse meg a + gombot.';

  @override
  String get editStretchPoint => 'Pont szerkesztése';

  @override
  String get addStretchPoint => 'Pont hozzáadása';

  @override
  String get frequencyHz => 'Frekvencia (Hz)';

  @override
  String get stretchCents => 'Nyújtás (Cent)';

  @override
  String get frequencyMustBeIncreasing => 'Legyen > előző';

  @override
  String get createNewStretchTuning => 'Új nyújtott hangolás létrehozása';

  @override
  String get predefinedSection => 'ELŐRE DEFINIÁLT';

  @override
  String get customSection => 'EGYÉNI';

  @override
  String get searchInstruments => 'Hangszerek keresése...';

  @override
  String get customInstruments => 'Egyéni hangszerek';

  @override
  String get predefinedInstruments => 'Előre definiált hangszerek';

  @override
  String get newInstrument => 'Új hangszer';

  @override
  String get deleteInstrument => 'Hangszer törlése';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Biztosan törli a következőt: „$name”?';
  }

  @override
  String get instrumentNameEmpty => 'A hangszer neve nem lehet üres';

  @override
  String get addString => 'Húr hozzáadása';

  @override
  String get deleteString => 'Húr törlése';

  @override
  String get selectIcon => 'Ikon választása';

  @override
  String get duplicate => 'Duplikálás';

  @override
  String get guitarDropD => '6 húros gitár (Drop D)';

  @override
  String get guitarDadgad => '6 húros gitár (DADGAD)';

  @override
  String get guitarOpenD => '6 húros gitár (Open D)';

  @override
  String get guitarOpenG => '6 húros gitár (Open G)';

  @override
  String get banjo => '5 húros bendzsó';

  @override
  String get mandolin => 'Mandolin';

  @override
  String get viola => 'Brácsa';

  @override
  String get uiSection => 'Felület és megjelenés';

  @override
  String get waveformStrokeWidth => 'Hullámforma vonalvastagsága';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'A hangmagasság-görbe vastagsága: $width px';
  }

  @override
  String get aboutApp => 'Névjegy';

  @override
  String get aboutAppSummary =>
      'Verzió, forráskód, licenc és harmadik féltől származó közlemények';

  @override
  String get appDescription =>
      'Nagy pontosságú többplatformos kromatikus hangoló fejlett DSP-algoritmusokkal és történeti hangolásokkal.';

  @override
  String get version => 'Verzió';

  @override
  String get sourceCode => 'Forráskód-tárhely';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licenc';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Harmadik felek licencei';

  @override
  String get thirdPartyLicensesSummary =>
      'Nyílt forráskódú szoftverlicencek és szerzői jogi közlemények';

  @override
  String get viewDetails => 'Részletek megtekintése';

  @override
  String get notationSettings => 'Hangjelölési rendszer';

  @override
  String get notationSettingsSummary => 'Hangnevek és oktávjelölési módok';

  @override
  String get octaveNotation => 'Oktávjelölés';

  @override
  String get notationStandard => 'Szabványos (Regionális)';

  @override
  String get notationStandardDesc =>
      'Regionális hangnevek (C, D, E, F, G, A, H/B nyelv szerint)';

  @override
  String get notationInternationalDesc =>
      'Nemzetközi latin nevek B-vel (H nélkül)';

  @override
  String get notationSolfegeDesc =>
      'Rögzített szolmizáció (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Klasszikus dél-indiai Swara jelölés (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Klasszikus észak-indiai Swara jelölés Komal és Tivra alakokkal';

  @override
  String get notationByzantineDesc =>
      'Hagyományos bizánci liturgikus nevek (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Hagyományos vietnámi ngũ cung hangnevek (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Tudományos (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Tudományos akusztikai jelölés egész számú oktávval';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Klasszikus Helmholtz-jelölés vesszőkkel és indexekkel';

  @override
  String get mpmParams => 'MPM algoritmus paraméterei';

  @override
  String get mpmCutoffClarity => 'Tisztasági küszöb';

  @override
  String get mpmCutoffClaritySummary =>
      'Normalizált négyzetkülönbség-küszöb a periodicitáshoz';

  @override
  String get mpmPeakThresholdRatio => 'Csúcsküszöb-arány';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'A maximum hányada szubharmonikus csúcsok elfogadásához';

  @override
  String get twmParams => 'TWM algoritmus paraméterei';

  @override
  String get twmMaxHarmonics => 'Max. értékelt felhang';

  @override
  String get twmMaxHarmonicsSummary =>
      'Az alaphanggal összevetett felhangcsúcsok száma';

  @override
  String get twmInharmonicity => 'Húr inharmonicitása (B)';

  @override
  String get twmInharmonicitySummary =>
      'Merev húrok diszperziós együtthatója zongorákhoz és csembalókhoz';

  @override
  String get twmMaxMismatchError => 'Max. illesztési hibaküszöb';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Elutasítási küszöb nem egyező spektrális mintákhoz';

  @override
  String get staffDisplaySettings => 'Kottavonal-megjelenítési opciók';

  @override
  String get showStaffTargetNote => 'Célhang megjelenítése a kottán';

  @override
  String get showStaffTargetNoteSummary =>
      'Referencia célhang megjelenítése a klasszikus kottában';

  @override
  String get showStaffCurrentNote => 'Aktuális hang megjelenítése a kottán';

  @override
  String get showStaffCurrentNoteSummary =>
      'A valós időben mért hangmagasság megjelenítése a kottán';

  @override
  String get information => 'Információ';

  @override
  String get importAndAnalyzeAudio => 'Hang importálása és elemzése';

  @override
  String get importAudioTitle => 'Hangfájl importálása elemzéshez';

  @override
  String get selectAudioSourcePrompt =>
      'Válasszon offline elemzendő hangforrást:';

  @override
  String get chooseAudioFileTitle => 'Hangfájl választása az eszközről...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Hang dekódolása és elemzése...';

  @override
  String get audioDecodingNoticeTitle => 'Hangdekódolási értesítés';

  @override
  String failedToLoadAudio(String error) {
    return 'Hang betöltése sikertelen: $error\n\nTámogatott formátumok: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV pillanatfelvétel mentve: $target ($bytes bájt)';
  }

  @override
  String get noCapturedAudioToExport => 'Még nincs exportálható rögzített hang';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'WAV mentése sikertelen: $error';
  }

  @override
  String get audioPitchAnalysis => 'Hangmagasság-elemzés';

  @override
  String get reanalyzeAudio => 'Hang újraelemzése';

  @override
  String get analyze => 'Elemzés';

  @override
  String get changeAlgorithmWeighting => 'Algoritmus / súlyozás módosítása';

  @override
  String get openAnotherAudioFile => 'Másik hangfájl megnyitása';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Újraelemzés sikertelen: $error';
  }

  @override
  String get playAction => 'Lejátszás';

  @override
  String get pauseAction => 'Szünet';

  @override
  String get muteAction => 'Némítás';

  @override
  String get unmuteAction => 'Némítás feloldása';

  @override
  String framesCount(int count) {
    return '$count képkocka';
  }

  @override
  String samplesCount(int count) {
    return '$count minta';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Skála: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Nagy pontosságú akusztikai hangoló';

  @override
  String get scaleIntervals => 'Skála hangközei';

  @override
  String get noteColumn => 'Hang';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Arány';

  @override
  String get centsOffsetColumn => 'Cent eltérés';

  @override
  String get scaleDegreeIntervalsCents => 'Skálafok hangközök (Cent)';

  @override
  String get harmonicFrequencyRatios => 'Harmonikus frekvenciaarányok';

  @override
  String get commaLegend =>
      'PC = Püthagoraszi komma (531441/524288), SC = Szintonikus komma (81/80), S = Szkizma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Alaphang: $root';
  }

  @override
  String get fifthColumn => 'Kvint';

  @override
  String get modificationColumn => 'Módosítás';

  @override
  String get offsetColumn => 'Eltérés';

  @override
  String fifthIndex(int index) {
    return '$index. kvint';
  }

  @override
  String get closingGap => 'Zárási eltérés';

  @override
  String get closingFifthFC => 'F – C (záró)';

  @override
  String get importScl => '.scl importálása';

  @override
  String get exportScl => '.scl exportálása';

  @override
  String get exportSclTitle => 'Scala (.scl) exportálása';

  @override
  String get newCustomTemperament => 'Új egyéni hangolás';

  @override
  String get invalidSclFile => 'Érvénytelen Scala (.scl) fájl.';

  @override
  String failedToImportScl(String error) {
    return '.scl importálása sikertelen: $error';
  }

  @override
  String failedToExportScl(String error) {
    return '.scl exportálása sikertelen: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Törli a(z) „$name” egyéni hangolást?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count lépés oktávonként';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Nagyobb kell legyen mint $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return '#$index. hang nevének szerkesztése';
  }

  @override
  String get noteNameLabel => 'Hang neve';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Adja meg az oktávonkénti fokok számát ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Adjon meg egy számot';

  @override
  String get invalidInteger => 'Érvénytelen egész szám';

  @override
  String mustBeBetweenRange(int min, int max) {
    return '$min és $max között kell lennie';
  }

  @override
  String get invalidStretchTuningFile => 'Érvénytelen nyújtott hangolási fájl.';

  @override
  String importedStretchName(int index) {
    return 'Importált nyújtás $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Nyújtott hangolások importálása sikertelen: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Nyújtott hangolások exportálása sikertelen: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Egyéni nyújtott hangolások exportálása';

  @override
  String get importStretchTunings => 'Nyújtott hangolások importálása';

  @override
  String get frequencyRequired => 'Frekvencia megadása kötelező';

  @override
  String get mustBePositiveNumber => 'Pozitív számnak kell lennie';

  @override
  String get mustBeMax50000Hz => 'Legfeljebb 50000 Hz lehet';

  @override
  String get frequencyAlreadyExists => 'Ez a frekvencia már létezik';

  @override
  String get stretchRequired => 'Nyújtás megadása kötelező';

  @override
  String get mustBeValidNumber => 'Érvényes számnak kell lennie';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      '-1200 és +1200 ¢ között kell lennie';

  @override
  String octaveNumber(int octave) {
    return '$octave. oktáv';
  }

  @override
  String get standardPresets => 'Szabványos előbeállítások';

  @override
  String get preset440Concert => '440 Hz (Koncert)';

  @override
  String get preset442Symphony => '442 Hz (Szimfonikus)';

  @override
  String get preset415Baroque => '415 Hz (Barokk)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Érvénytelen számformátum';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'A frekvenciának nagyobbnak kell lennie nullánál';

  @override
  String get invalidInstrumentFile => 'Érvénytelen hangszerfájl.';

  @override
  String failedToImportInstruments(String error) {
    return 'Hangszerek importálása sikertelen: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Hangszerek exportálása sikertelen: $error';
  }

  @override
  String get exportCustomInstruments => 'Egyéni hangszerek exportálása';

  @override
  String get importInstruments => 'Hangszerek importálása';

  @override
  String get allSemitonesChromatic => 'Minden félhang (Kromatikus)';

  @override
  String get customInstrumentDefaultName => 'Egyéni hangszer';

  @override
  String stringsPreviewCount(int count) {
    return 'Húrok előnézete ($count húr)';
  }

  @override
  String pitchForString(int index, String note) {
    return '$index. húr hangja: $note';
  }

  @override
  String get accidentalLabel => 'Előjegyzés: ';

  @override
  String get naturalAccidental => 'Feloldójel (♮)';

  @override
  String get sharpAccidental => 'Kereszt (♯)';

  @override
  String get flatAccidental => 'Bé (♭)';

  @override
  String get octaveLabel => 'Oktáv: ';

  @override
  String get selectClef => 'Kulcs választása';

  @override
  String get microphoneSilentMuted =>
      'A mikrofon bemenet néma (ellenőrizze a némító kapcsolót).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'A mikrofonengedély véglegesen megtagadva. Nyissa meg a Beállításokat.';

  @override
  String get temperamentEditorTitle => 'Hangolásszerkesztő';

  @override
  String get numberOfNotesTitle => 'Hangok száma';

  @override
  String get deleteLabel => 'Törlés';

  @override
  String get editLabel => 'Szerkesztés';

  @override
  String get oscilloscope => 'Oszcilloszkóp';

  @override
  String get shareFile => 'Megosztás';

  @override
  String failedToShare(String error) {
    return 'Sikertelen megosztás: $error';
  }

  @override
  String get showQuickSettingsBar => 'Alsó sáv megjelenítése';

  @override
  String get showQuickSettingsBarDesc =>
      'A referenciahang, temperálás, előjegyzés és nyújtott hangolás gyorsgombjai alul';

  @override
  String get scientificSections => 'Tudományos hangoló szakaszai';

  @override
  String get scientificSectionsDesc =>
      'Panelek engedélyezése vagy sorrendjének módosítása a tudományos hangolóban';

  @override
  String get scientificSectionSpectrum => 'Frekvenciaspektrum (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autokorreláció / Oszcilloszkóp';

  @override
  String get scientificSectionPitchHistory => 'Hangmagasság-előzmények';

  @override
  String get scientificSectionNoteStaff => 'Kottavonal';

  @override
  String get microphoneAccessTitle => 'Mikrofon-hozzáférés';

  @override
  String get insufficientAudioForPitch =>
      'Nincs elég hangminta a hangmagasság elemzéséhez.';

  @override
  String get playbackUnavailable =>
      'A hanglejátszás nem érhető el. Az elemzés továbbra is megtekinthető.';

  @override
  String get scrollStringsToCenter => 'Húrok középre igazítása';

  @override
  String get scrollToNextMatchingString => 'Ugrás a következő egyező húrra';

  @override
  String get pitchHistoryNoteSpacing => 'Hangmagasság-grafikon térköze';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'A hangok közötti függőleges térköz beállítása a grafikonon';

  @override
  String get pitchHistoryExponentialScale =>
      'Valódi hangmagasság-skála (exponenciális)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Lineáris frekvenciatengely használata exponenciális hangtávolsággal';

  @override
  String get metroAppName => 'Metronóm';

  @override
  String get metroSpeed => 'Tempó';

  @override
  String get metroBeatNote => 'Ütésegység';

  @override
  String get metroSixteenth => 'Tizenhatod';

  @override
  String get metroEighth => 'Nyolcad';

  @override
  String get metroQuarter => 'Negyed';

  @override
  String get metroBeatsPerMinute => 'Percenkénti ütések';

  @override
  String get metroSound => 'Hang';

  @override
  String get metroNoteValue => 'Hangérték';

  @override
  String get metroRhythm => 'Ritmus';

  @override
  String get metroSpeedIncrement => 'Tempólépés';

  @override
  String get metroSpeedLimits => 'Tempóhatárok';

  @override
  String get metroMinimumSpeed => 'Legkisebb tempó';

  @override
  String get metroMaximumSpeed => 'Legnagyobb tempó';

  @override
  String get metroSpeedChangingSensitivity => 'Tempóváltás érzékenysége';

  @override
  String get metroTapIn => 'Tempó beütése';

  @override
  String get metroAlternate => 'Váltakozás';

  @override
  String get metroBounce => 'Pattogás';

  @override
  String get metroBlink => 'Villogás';

  @override
  String get metroTickVisualization => 'Ütések megjelenítése';

  @override
  String get metroMinimize => 'Összecsukás';

  @override
  String get metroMaximize => 'Kibontás';

  @override
  String get metroOff => 'Kikapcsolva';

  @override
  String metroLineN(int count) {
    return '$count. sor';
  }

  @override
  String get metroAddNoteline => 'Sor hozzáadása';

  @override
  String metroNSelected(int count) {
    return '$count kijelölve';
  }

  @override
  String get metroReset => 'Visszaállítás';

  @override
  String get metroVolume => 'Hangerő';

  @override
  String metroPercent(int percent) {
    return '$percent%';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Hangerő, $percent%';
  }

  @override
  String get metroMoveLeft => 'Mozgatás balra';

  @override
  String get metroMoveRight => 'Mozgatás jobbra';

  @override
  String get metroMoveDown => 'Mozgatás lefelé';

  @override
  String get metroMoveUp => 'Mozgatás felfelé';

  @override
  String get metroBaseDrum => 'Nagydob';

  @override
  String get metroSnare => 'Pergődob';

  @override
  String get metroSticks => 'Dobverők';

  @override
  String get metroWoodblock => 'Fadob';

  @override
  String get metroClaves => 'Ritmusfa';

  @override
  String get metroHihat => 'Lábcin';

  @override
  String get metroNoteRest => 'Szünet';

  @override
  String get metroPlaybackError => 'A metronóm nem indult el. Próbálja újra.';

  @override
  String metroStepsPerCm(int count) {
    return '$count lépés centiméterenként';
  }

  @override
  String get metroSelection => 'Sor kijelölése vagy kijelölés törlése';

  @override
  String get metroSaveError => 'A metronóm beállításait nem sikerült menteni.';

  @override
  String get metroTuning => 'Hangolás';

  @override
  String get metroAddEffect => 'Effekt hozzáadása';

  @override
  String get metroRandomMute => 'Véletlenszerű némítás';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Véletlenszerű némítás, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'A némítás valószínűsége $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Minden hang néma';

  @override
  String get metroNoNotesMuted => 'Egyetlen hang sem néma';

  @override
  String get metroStartAtNthCycle => 'Kezdő ciklus';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Kezdés a(z) $count. ciklusban';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Az értéknek nullánál nagyobbnak kell lennie.';

  @override
  String get metroModifyBpm => 'Tempóváltás';

  @override
  String get metroChangeBy => 'Változás';

  @override
  String get metroEvery => 'Gyakoriság';

  @override
  String get metroCycles => 'ciklus';

  @override
  String get metroStopAt => 'Határérték';

  @override
  String get metroStopPlaybackAtLimit => 'Lejátszás leállítása a határértéknél';

  @override
  String get metroPlaybackStopsAtLimit => 'A lejátszás a határértéknél leáll';

  @override
  String get metroLimitReached => 'Határérték elérve';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Határérték $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    return '$count ciklusonként $delta bpm';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'A változás ($delta bpm) nem a beállított lépésköz ($step bpm) többszöröse. A tempó kerekítve lesz.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'A határérték ($limit bpm) a beállított tartományon ($minimum–$maximum bpm) kívül esik, ezért nem érhető el.';
  }

  @override
  String get metroStopPlayback => 'Lejátszás leállítása';

  @override
  String get metroCyclesUntilStop => 'Ciklusok száma a leállításig';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Leállítás $count ciklus után';
  }

  @override
  String get metroTapAutoStart => 'Automatikus indítás';

  @override
  String get metroPlayAfterTaps => 'Koppintások száma indítás előtt';

  @override
  String metroTapCount(int count) {
    return 'Tempó beütése ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    return 'Lejátszás $count koppintás után';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Koppintson tovább a pontosításhoz ($count)';
  }

  @override
  String get metroStopwatch => 'Stopperóra';

  @override
  String get metroTakeTime => 'Időmérés';

  @override
  String get metroCountBars => 'Ütemek számlálása';

  @override
  String get metroCountBeats => 'Ütések számlálása';

  @override
  String metroTimeInterval(String seconds) {
    return 'Időköz: $seconds s';
  }

  @override
  String get metroSecondsWord => 'másodperc';

  @override
  String get metroBars => 'ütem';

  @override
  String get metroBeats => 'ütés';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Jelenet';

  @override
  String get metroScenes => 'Jelenetek';

  @override
  String get metroSceneName => 'Jelenet neve';

  @override
  String get metroSaveScene => 'Jelenet mentése';

  @override
  String get metroSaveAs => 'Mentés másként…';

  @override
  String get metroEditScene => 'Jelenet szerkesztése';

  @override
  String get metroCopyScene => 'Jelenet másolása';

  @override
  String get metroNewScene => 'Új';

  @override
  String get metroNoScenes => 'Még nincsenek mentett jelenetek.';

  @override
  String get metroCompactView => 'Tömör nézet';

  @override
  String get metroDetailedView => 'Részletes nézet';

  @override
  String get metroFollowTheme => 'Fő téma követése';

  @override
  String get metroPreviousScene => 'Előző jelenet';

  @override
  String get metroNextScene => 'Következő jelenet';

  @override
  String metroLoadScenes(int count) {
    return '$count jelenet betöltve.';
  }

  @override
  String get metroShareScenes => 'Elemek megosztása';

  @override
  String get metroExportScenes => 'Elemek fájlba mentése';

  @override
  String get metroImportScenes => 'Elemek betöltése fájlból';

  @override
  String get metroNoScenesToSave => 'Nincsenek mentendő elemek.';

  @override
  String get metroNoScenesToShare => 'Nincsenek megosztandó elemek.';

  @override
  String get metroSceneWriteFailed => 'Az elemek fájlba írása sikertelen';

  @override
  String get metroSounds => 'Hangok';

  @override
  String get metroPercussion => 'Ütőhangszerek';

  @override
  String get metroSineWaves => 'Szinuszhullámok';

  @override
  String get metroSoundEditor => 'Hangszerkesztő';

  @override
  String get metroChooseSound => 'Hang kiválasztása';

  @override
  String get metroOpenFile => 'Fájl megnyitása';

  @override
  String get metroBuiltInSound => 'Beépített hang kiválasztása';

  @override
  String get metroBankName => 'Hangbank neve';

  @override
  String get metroCopyNoun => 'Másolat';

  @override
  String get metroSine => 'Szinusz';

  @override
  String get metroDuration => 'Időtartam';

  @override
  String get metroSoundLoading => 'Betöltés…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Rövidítve $seconds másodpercre.';
  }

  @override
  String metroSoundImported(String seconds) {
    return '$seconds másodperc importálva.';
  }

  @override
  String get metroSoundFailed => 'A fájl betöltése sikertelen.';

  @override
  String get metroVibrationDuration => 'Rezgés időtartama';

  @override
  String get metroAudition => 'Hang meghallgatása';

  @override
  String get metroCreateBank => 'Hangbank létrehozása';

  @override
  String get metroVisualization => 'Megjelenítés';

  @override
  String get metroDelayVisualEffects => 'Vizuális hatások késleltetése';

  @override
  String get metroSpeedSelection => 'Tempó kiválasztása';

  @override
  String get metroVibration => 'Rezgés';

  @override
  String get metroVibratingNotes => 'Rezgés hangjegyenként';

  @override
  String get metroVibrationStrength => 'Rezgés erőssége';

  @override
  String get metroVibrationDelay => 'Rezgés késleltetése';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Mintavételi frekvencia';

  @override
  String get metroQueue => 'Hangpuffer';

  @override
  String get metroTranslations => 'Fordítások';

  @override
  String get metroAudioApi => 'Hang API';
}
