// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Stemapparaat';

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
  String get windowingFunction => 'Vensterfunctie';

  @override
  String get windowHamming => 'Hamming-venster';

  @override
  String get windowHann => 'Hann-venster';

  @override
  String get noWindow => 'Geen vensterfunctie';

  @override
  String get appearance => 'Thema';

  @override
  String get darkAppearance => 'Donker thema';

  @override
  String get lightAppearance => 'Licht thema';

  @override
  String get systemAppearance => 'Systeemthema volgen';

  @override
  String get darkAppearanceShort => 'Donker';

  @override
  String get lightAppearanceShort => 'Licht';

  @override
  String get systemAppearanceShort => 'Systeemstandaard';

  @override
  String get settings => 'Instellingen';

  @override
  String get overlap => 'Vensteroverlap';

  @override
  String get windowSize => 'Venstergrootte';

  @override
  String get minimumFrequency => 'Minimumfrequentie: ';

  @override
  String get pitchHistoryDuration => 'Duur van toonhoogtegeschiedenis';

  @override
  String get pitchHistoryNumFaultyValues => 'Naar nieuwe toonhoogte springen';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na $count vergelijkbare metingen',
      one: 'Direct naar de nieuwe toonhoogte',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Voortschrijdend gemiddelde';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gemiddelde van $count metingen',
      one: 'Geen gemiddelde',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Over';

  @override
  String aboutMessage(String version) {
    return 'Stemapparaat\nVersie $version\nLicentie GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Alle instellingen herstellen';

  @override
  String get resetSettingsPrompt => 'Alle instellingen herstellen?';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get autocorrelation => 'autocorrelatie';

  @override
  String get pitchHistory => 'toonhoogteverloop';

  @override
  String get spectrum => 'spectrum';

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
  String get keepScreenOn => 'Scherm aanhouden';

  @override
  String get displayOnLockScreen => 'Op vergrendelscherm tonen';

  @override
  String get samples => 'samples';

  @override
  String get scientificMode => 'Wetenschappelijke modus';

  @override
  String get toleranceInCents => 'Tolerantie';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Geavanceerd';

  @override
  String get basic => 'Algemeen';

  @override
  String get others => 'Overig';

  @override
  String get chromatic => 'Chromatisch';

  @override
  String get guitarEadgbe => '6-snarige gitaar';

  @override
  String get bassEadg => '4-snarige basgitaar';

  @override
  String get bassBeadg => '5-snarige basgitaar';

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
  String get notation => 'Notatie';

  @override
  String get notationRegional => 'Regionaal';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Internationaal';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Viool';

  @override
  String get abort => 'Afbreken';

  @override
  String get instrumentName => 'Instrumentnaam';

  @override
  String get addNote => 'Noot toevoegen';

  @override
  String get deleteNote => 'Noot verwijderen';

  @override
  String get latelyDetectedNotes => 'Recent gedetecteerde tonen';

  @override
  String get done => 'Klaar';

  @override
  String get editInstrument => 'Instrument bewerken';

  @override
  String get predefinedItems => 'Standaard';

  @override
  String get customItem => 'Aangepast';

  @override
  String fileEmpty(String filename) {
    return 'Leeg bestand: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Ongeldig bestand: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items verwijderd',
      one: '$count item verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get pickIcon => 'Pictogram kiezen';

  @override
  String copyExtension(String name) {
    return '$name (kopie)';
  }

  @override
  String get failedToArchiveItems => 'Kan items niet naar bestand schrijven';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items opslaan in ‘$filename’.',
      one: '$count item opslaan in ‘$filename’.',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Er zijn geen items om op te slaan.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instrumenten laden',
      one: '$count instrument laden',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stemmingen laden',
      one: '$count stemming laden',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stemcurves laden',
      one: '$count stemcurve laden',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Huidige lijst vervangen';

  @override
  String get prependCurrentList => 'Vooraan toevoegen';

  @override
  String get appendCurrentList => 'Achteraan toevoegen';

  @override
  String get share => 'Items delen';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items delen',
      one: '$count item delen',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Items laden uit bestand';

  @override
  String get saveToDisk => 'Items opslaan in bestand';

  @override
  String get preferFlat => 'Voorkeur voor ♭ boven ♯';

  @override
  String get violaCgda => 'Altviool';

  @override
  String get celloCgda => 'Cello';

  @override
  String get doubleBassEadg => 'Contrabas';

  @override
  String get equalTemperament12 => 'Gelijkzwevende stemming';

  @override
  String equalTemperamentX(int divisions) {
    return 'Gelijkzwevende stemming $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noten per octaaf',
      one: '$count noot per octaaf',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pythagoreïsche stemming';

  @override
  String get pythagoreanTuningAbbr => 'Pythagoreïsch';

  @override
  String get pureTuning => 'Reine stemming';

  @override
  String get pureTuningDesc => 'Asymmetrische toonladder, 5-limiet';

  @override
  String get pureTuningAbbr => 'Rein';

  @override
  String get quarterCommaMeanTone => '¼-komma-middentoon';

  @override
  String get quarterCommaMeanToneDesc => 'Reine grote tertsen';

  @override
  String get quarterCommaMeanToneAbbr => '¼-komma-middentoon';

  @override
  String get thirdCommaMeanTone => '⅓-komma-middentoon';

  @override
  String get thirdCommaMeanToneDesc => 'Reine kleine tertsen';

  @override
  String get thirdCommaMeanToneAbbr => '⅓-komma-middentoon';

  @override
  String get fifthCommaMeanTone => '⅕-komma-middentoon';

  @override
  String get fifthCommaMeanToneDesc => 'Reine diatonische halve tonen';

  @override
  String get fifthCommaMeanToneAbbr => '⅕-komma-middentoon';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Verdeling in ¼ komma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Verdeling in ⅓ komma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Andere verdeling in ¼ komma';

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
  String get kirnberger1Desc => 'Eén syntonische komma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Verdeling in ½ syntonische komma';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Verdeling in ¼ syntonische komma';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Voor een dorp, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Voor een stadje, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Voor een grote stad, 1732';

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
  String get referenceFrequency => 'Referentiefrequentie';

  @override
  String get referenceNote => 'Referentienoot';

  @override
  String get frequency => 'Frequentie';

  @override
  String get temperament => 'Stemming';

  @override
  String get rootNote => 'Grondtoon';

  @override
  String get testTuning => 'Stemming testen';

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
      'pC Pythagoreïsch komma 531441⁄524288\nsC Syntonisch komma 81⁄80\nsch Schisma 32805⁄32768';

  @override
  String get circleOfFifths => 'Kwintencirkel';

  @override
  String get setDefault => 'Standaard herstellen';

  @override
  String get acknowledged => 'Begrepen';

  @override
  String get blackNightMode => 'Zwarte achtergrond in donkere modus';

  @override
  String get systemColorAccents => 'Systeemkleuren';

  @override
  String get incorrectTemperament => 'Onverenigbare stemming!';

  @override
  String get keySignatureSharp =>
      'Voortekens, één kruis meer of één mol minder';

  @override
  String get keySignatureFlat => 'Voortekens, één mol meer of één kruis minder';

  @override
  String get staffClef => 'Sleutel';

  @override
  String get staffTargetShort => 'Doel';

  @override
  String get staffCurrentShort => 'Huidig';

  @override
  String get staffDeviationShort => 'Afwijking';

  @override
  String get staffClefGrand => 'Piano (viool- en bassleutel)';

  @override
  String get staffClefTreble => 'Vioolsleutel';

  @override
  String get staffClefTenor => 'Tenor (geoctaveerde vioolsleutel)';

  @override
  String get staffClefBass => 'Bassleutel';

  @override
  String get chromaticAsStaff => 'Chromatisch stemmen met notenbalk';

  @override
  String get chromaticAsStaffSummary =>
      'Doelnoot op een notenbalk tonen in plaats van de lijst met alle noten';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Pas voor de nieuwe stemming de referentienoot aan.';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Opname';

  @override
  String captureDuration(int seconds) {
    return 'Opnameduur: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Opname uitschakelen';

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
  String get notationHindustani => 'Hindoestaans';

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
  String get notationByzantine => 'Byzantijns';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Uitgebreide ¼-komma-middentoon';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Reine grote tertsen, 15 noten';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      'Uitgebreide ¼-komma-middentoon';

  @override
  String get sensitivity => 'Gevoeligheid';

  @override
  String get deleteItems => 'Items verwijderen';

  @override
  String get databaseEmptyShare => 'Er zijn geen items om te delen.';

  @override
  String get audioRecordPermissionRationale =>
      'Geef toegang tot de microfoon om te stemmen.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Opnemen wordt niet ondersteund met deze instellingen (fout $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Geen toegang tot de microfoon. Mogelijk gebruikt een andere app deze.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Opnemen is mislukt (fout $error). Mogelijk gebruikt een andere app de microfoon.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'WAV-bestand schrijven: $filename';
  }

  @override
  String get failedWritingWaveFile => 'WAV-bestand niet geschreven.';

  @override
  String get instruments => 'Instrumenten';

  @override
  String get edit => 'Bewerken';

  @override
  String get copy => 'Kopiëren';

  @override
  String get delete => 'Verwijderen';

  @override
  String get temperaments => 'Stemmingen';

  @override
  String get save => 'Opslaan';

  @override
  String get temperamentEditor => 'Stemming bewerken';

  @override
  String get noteNumber => 'Aantal noten';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Octaafverschuiving';

  @override
  String get ratio => 'verhouding';

  @override
  String get temperamentName => 'Naam van stemming';

  @override
  String get temperamentAbbreviation => 'Afkorting';

  @override
  String get temperamentDescription => 'Beschrijving';

  @override
  String get decreasingValueError => 'Waarde moet groter zijn dan de vorige.';

  @override
  String get missingNoteName => 'Nootnaam ontbreekt.';

  @override
  String get missingValue => 'Centwaarde of verhouding ontbreekt.';

  @override
  String get duplicateNoteName => 'Dubbele nootnaam.';

  @override
  String get invalidValue => 'Ongeldige waarde.';

  @override
  String maximumValueExceeded(int max) {
    return 'Maximum van $max overschreden.';
  }

  @override
  String get edoTemperaments => 'Gelijkzwevende stemmingen';

  @override
  String get otherTemperaments => 'Andere stemmingen';

  @override
  String get customTemperaments => 'Eigen stemmingen';

  @override
  String get searchTemperamentsHint => 'Stemming zoeken (bijv. 19-EDO, rein)…';

  @override
  String get notationVietnamese => 'Vietnamees';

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
  String get useDefault => 'Standaard gebruiken';

  @override
  String get detectFrequency => 'Frequentie meten';

  @override
  String get stretch => 'Spreiding';

  @override
  String get stretchTuning => 'Gespreide stemming';

  @override
  String get noStretchTuning => 'Geen spreiding';

  @override
  String get stretchTuningOff => 'Gespreide stemming staat uit.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback-gegevens (gemiddeld)';

  @override
  String get name => 'Naam';

  @override
  String get description => 'Beschrijving';

  @override
  String get stretchTuningEditor => 'Gespreide stemming bewerken';

  @override
  String get stretchTuningInfo => 'Over gespreide stemming';

  @override
  String get stretchedFrequency => 'Gespreide frequentie';

  @override
  String get inputIsNoNumber => 'Geen geldig getal.';

  @override
  String get valueMustBeLargerZero => 'Waarde moet positief zijn.';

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
    return 'Gespreide frequenties moeten strikt stijgen (vorige $prev Hz, huidige $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Wetenschappelijk';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz met cijfers';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Octaafweergave';

  @override
  String get language => 'Taal';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Systeemstandaard';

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
  String get advancedAcousticDsp => 'Geavanceerde akoestische DSP';

  @override
  String get pitchAlgorithm => 'Toonhoogtedetectie';

  @override
  String get pitchAlgorithmSummary =>
      'Kies een algoritme voor frequentiemeting (klassiek, MPM, TWM, pYIN, hybride Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Klassiek (autocorrelatie + vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Combineert autocorrelatie in het tijdsdomein met een FFT-fasevocoder.';

  @override
  String get pitchAlgoHybrid => 'Hybride Jacobsen (fasevocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpoleert drie complexe FFT-bins om fasesprongen bij hoge noten te voorkomen.';

  @override
  String get pitchAlgoMpm => 'MPM (methode van McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Kiest de eerste piek van de genormaliseerde kwadratische verschilfunctie (NSDF) om octaaffouten te beperken.';

  @override
  String get pitchAlgoTwm => 'TWM (tweerichtingsafwijking)';

  @override
  String get pitchAlgoTwmDescription =>
      'Vergelijkt harmonischen in beide richtingen met correctie voor inharmoniciteit. Werkt ook bij een ontbrekende grondtoon.';

  @override
  String get pitchAlgoPyin => 'pYIN (probabilistisch volgen)';

  @override
  String get pitchAlgoPyinDescription =>
      'Volgt meerdere mogelijke toonhoogten en vereffent het verloop in de tijd.';

  @override
  String get octaveJumpGate => 'Octaafsprongen bij de aanzet onderdrukken';

  @override
  String get octaveJumpGateSummary =>
      'Onderdrukt kortstondige octaafsprongen bij de aanzet, bijvoorbeeld door boventonen van de strijkstok.';

  @override
  String get medianFilter => 'Mediaanfilter tegen fluctuaties';

  @override
  String get medianFilterSummary =>
      'Een gewogen mediaan van drie metingen vóór het gemiddelde verwijdert uitschieters bij hoge viooltonen zonder extra vertraging.';

  @override
  String get acousticWeighting => 'Akoestische weging';

  @override
  String get acousticWeightingSummary =>
      'A-weging volgt het menselijk gehoor en onderdrukt netbrom van 50 of 60 Hz en ventilatiegeluid.';

  @override
  String get acousticWeightingNone => 'Vlak (ongewogen)';

  @override
  String get acousticWeightingNoneDescription =>
      'Lineaire frequentierespons zonder filtering.';

  @override
  String get acousticWeightingA => 'A-weging (gehoor, onderdrukt brom)';

  @override
  String get acousticWeightingADescription =>
      'A-weging volgens IEC 61672 onderdrukt brom en ventilatiegeluid (aanbevolen).';

  @override
  String get acousticWeightingC => 'C-weging (hoog volume)';

  @override
  String get acousticWeightingCDescription =>
      'Standaard C-weging voor hoge geluidsdruk.';

  @override
  String get instrumentTuner => 'Stemapparaat voor instrumenten';

  @override
  String get scientificTuner => 'Wetenschappelijk stemapparaat';

  @override
  String get selectInstrument => 'Instrument kiezen';

  @override
  String get referencePitchDialogTitle => 'Referentietoon A4 (Hz)';

  @override
  String get unlock => 'Ontgrendelen';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get dismiss => 'Sluiten';

  @override
  String get resetTo440hz => 'Terug naar 440 Hz';

  @override
  String get exportWav => 'WAV exporteren';

  @override
  String recordingExported(String filename) {
    return 'Opname geëxporteerd: $filename';
  }

  @override
  String get noRecordingData => 'Geen opname om te exporteren';

  @override
  String exportFailed(String error) {
    return 'Exporteren mislukt: $error';
  }

  @override
  String get restoreAutoDetection => 'Automatische detectie herstellen';

  @override
  String lockedString(String note) {
    return 'Vaste snaar: $note';
  }

  @override
  String get italian => 'Italiaans';

  @override
  String get russian => 'Russisch';

  @override
  String get japanese => 'Japans';

  @override
  String get portuguese => 'Portugees';

  @override
  String get czech => 'Tsjechisch';

  @override
  String get swedish => 'Zweeds';

  @override
  String get spanish => 'Spaans';

  @override
  String get vietnamese => 'Vietnamees';

  @override
  String get keepScreenOnDesc => 'Houdt het scherm aan tijdens het stemmen';

  @override
  String get toleranceDesc => 'Drempel voor de groene stemindicator';

  @override
  String get preferFlatDesc => 'Voortekens als mol (♭) weergeven';

  @override
  String get chromaticAsStaffDesc => 'Notenbalk in chromatische modus';

  @override
  String get sensitivityDesc => 'Ingangsdrempel voor toonhoogtedetectie';

  @override
  String get octaveJumpGateDesc =>
      'Onderdrukt kortstondige verdubbeling bij de aanzet';

  @override
  String get medianFilterDesc => 'Filtert uitschieters van één frame';

  @override
  String get scientificModeDesc => 'FFT-spectrum en correlatieanalyse tonen';

  @override
  String get numMovingAverageDesc =>
      'Aantal metingen voor het filteren van uitbijters';

  @override
  String get windowSizeDesc => 'Aantal samples in analysebuffer';

  @override
  String get pitchSearchFloor => 'Ondergrens zoekbereik';

  @override
  String get overlapDesc => 'Overlap tussen analyseframes';

  @override
  String get pitchHistoryDurationDesc =>
      'Tijdsvenster van het toonhoogteverloop';

  @override
  String get jumpToNewPitchDirect => 'Direct naar de nieuwe toonhoogte';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Na $count vergelijkbare metingen';
  }

  @override
  String get audioCaptureDesc => 'WAV-bufferduur (0 s schakelt export uit)';

  @override
  String get audioCaptureDisabled => 'Uitgeschakeld';

  @override
  String get displayOnLockScreenDesc =>
      'Stemapparaat op het vergrendelscherm gebruiken';

  @override
  String get resetAllSettingsDesc => 'Fabrieksinstellingen herstellen';

  @override
  String get aboutTunerDesc => 'Versie en technische gegevens';

  @override
  String get resetSettingsConfirmTitle => 'Instellingen herstellen';

  @override
  String get resetSettingsConfirmMessage =>
      'Alle fabrieksinstellingen herstellen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get algorithmMpmDesc =>
      'Hoge precisie met onderdrukking van octaafsprongen bij snaren.';

  @override
  String get algorithmTwmDesc =>
      'Spectrale vergelijking voor rijke of inharmonische boventonen.';

  @override
  String get algorithmClassicDesc =>
      'FFT-autocorrelatie met parabolische piekbepaling.';

  @override
  String get algorithmJacobsenDesc =>
      'Verbeterde interpolatie met drie complexe FFT-bins.';

  @override
  String get algorithmPyinDesc => 'Viterbi volgt kandidaten door de tijd.';

  @override
  String get weightingNone => 'Geen (vlak)';

  @override
  String get weightingNoneDesc => 'Ongewogen lineair audiospectrum.';

  @override
  String get windowingTophatDesc =>
      'Geen vensterdemping (hoogste frequentieresolutie).';

  @override
  String get windowingHammingDesc =>
      'Matige onderdrukking van zijlobben (−42 dB).';

  @override
  String get windowingHanningDesc =>
      'Glad cos²-venster met snel afnemende zijlobben.';

  @override
  String get pureBlackOled => 'Puur zwart (OLED)';

  @override
  String get cancel => 'Annuleren';

  @override
  String get confirm => 'Bevestigen';

  @override
  String get actions => 'Acties';

  @override
  String get searchStretchTuningsHint => 'Gespreide stemmingen zoeken…';

  @override
  String get deleteStretchTuning => 'Gespreide stemming verwijderen';

  @override
  String deleteStretchTuningConfirm(String name) {
    return '‘$name’ verwijderen?';
  }

  @override
  String get newStretchTuning => 'Nieuwe gespreide stemming';

  @override
  String get noStretchPointsDefined =>
      'Geen punten ingesteld.\nTik op + om een punt toe te voegen.';

  @override
  String get editStretchPoint => 'Punt bewerken';

  @override
  String get addStretchPoint => 'Punt toevoegen';

  @override
  String get frequencyHz => 'Frequentie (Hz)';

  @override
  String get stretchCents => 'Spreiding (cent)';

  @override
  String get frequencyMustBeIncreasing => 'Moet groter zijn dan de vorige';

  @override
  String get createNewStretchTuning => 'Gespreide stemming maken';

  @override
  String get predefinedSection => 'VOORAF INGESTELD';

  @override
  String get customSection => 'EIGEN';

  @override
  String get searchInstruments => 'Instrumenten zoeken…';

  @override
  String get customInstruments => 'Eigen instrumenten';

  @override
  String get predefinedInstruments => 'Vooraf ingestelde instrumenten';

  @override
  String get newInstrument => 'Nieuw instrument';

  @override
  String get deleteInstrument => 'Instrument verwijderen';

  @override
  String deleteInstrumentConfirm(String name) {
    return '‘$name’ verwijderen?';
  }

  @override
  String get instrumentNameEmpty => 'Instrumentnaam mag niet leeg zijn';

  @override
  String get addString => 'Snaar toevoegen';

  @override
  String get deleteString => 'Snaar verwijderen';

  @override
  String get selectIcon => 'Pictogram kiezen';

  @override
  String get duplicate => 'Dupliceren';

  @override
  String get guitarDropD => '6-snarige gitaar (Drop D)';

  @override
  String get guitarDadgad => '6-snarige gitaar (DADGAD)';

  @override
  String get guitarOpenD => '6-snarige gitaar (open D)';

  @override
  String get guitarOpenG => '6-snarige gitaar (open G)';

  @override
  String get banjo => '5-snarige banjo';

  @override
  String get mandolin => 'Mandoline';

  @override
  String get viola => 'Altviool';

  @override
  String get uiSection => 'Interface en uiterlijk';

  @override
  String get waveformStrokeWidth => 'Lijndikte golfvorm';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Lijndikte toonhoogtegrafiek: $width px';
  }

  @override
  String get aboutApp => 'Over';

  @override
  String get aboutAppSummary =>
      'Versie, broncode, licentie en vermeldingen van derden';

  @override
  String get appDescription =>
      'Nauwkeurig chromatisch stemapparaat voor meerdere platforms met geavanceerde DSP en historische stemmingen.';

  @override
  String get version => 'Versie';

  @override
  String get sourceCode => 'Broncode';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licentie';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Licenties van derden';

  @override
  String get thirdPartyLicensesSummary =>
      'Opensourcelicenties en auteursrechten';

  @override
  String get viewDetails => 'Details bekijken';

  @override
  String get notationSettings => 'Notatiesysteem';

  @override
  String get notationSettingsSummary => 'Nootnamen en octaafweergave';

  @override
  String get octaveNotation => 'Octaafnotatie';

  @override
  String get notationStandard => 'Standaard (regionaal)';

  @override
  String get notationStandardDesc =>
      'Regionale namen (C, D, E, F, G, A, B/H volgens taal)';

  @override
  String get notationInternationalDesc => 'Latijnse letters met B, geen H';

  @override
  String get notationSolfegeDesc => 'Vaste do (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Zuid-Indiase swara’s (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Noord-Indiase swara’s met Komal en Tivra';

  @override
  String get notationByzantineDesc =>
      'Oosterse liturgische neumen (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Vietnamese ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Wetenschappelijk (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Wetenschappelijke notatie met gehele octaafindex';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Helmholtz-notatie met lage en hoge accenten';

  @override
  String get mpmParams => 'MPM-parameters';

  @override
  String get mpmCutoffClarity => 'Helderheidsdrempel';

  @override
  String get mpmCutoffClaritySummary =>
      'Drempel van het genormaliseerde kwadratische verschil voor periodiciteit';

  @override
  String get mpmPeakThresholdRatio => 'Piekdrempelverhouding';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Deel van de hoogste piek voor acceptatie van subharmonischen';

  @override
  String get twmParams => 'TWM-parameters';

  @override
  String get twmMaxHarmonics => 'Maximaal aantal harmonischen';

  @override
  String get twmMaxHarmonicsSummary =>
      'Aantal pieken vergeleken met de mogelijke grondtoon';

  @override
  String get twmInharmonicity => 'Inharmoniciteit van snaar (B)';

  @override
  String get twmInharmonicitySummary =>
      'Dispersiecoëfficiënt van stijve snaren voor piano en klavecimbel';

  @override
  String get twmMaxMismatchError => 'Maximale afwijking';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Drempel voor afwijzing van afwijkende piekpatronen';

  @override
  String get staffDisplaySettings => 'Notenbalkopties';

  @override
  String get showStaffTargetNote => 'Doelnoot op notenbalk tonen';

  @override
  String get showStaffTargetNoteSummary =>
      'Nootkop van de referentietoon tonen';

  @override
  String get showStaffCurrentNote => 'Huidige toonhoogte tonen';

  @override
  String get showStaffCurrentNoteSummary =>
      'Gemeten zang- of speeltoon live op de notenbalk tonen';

  @override
  String get information => 'Informatie';

  @override
  String get importAndAnalyzeAudio => 'Audio importeren en analyseren';

  @override
  String get importAudioTitle => 'Audio voor analyse importeren';

  @override
  String get selectAudioSourcePrompt =>
      'Kies een audiobron voor offline analyse';

  @override
  String get chooseAudioFileTitle => 'Audiobestand op apparaat kiezen…';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Audio decoderen en analyseren…';

  @override
  String get audioDecodingNoticeTitle => 'Audiodecodering';

  @override
  String failedToLoadAudio(String error) {
    return 'Kan audio niet laden: $error\n\nOndersteund zijn WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV-opname opgeslagen: $target ($bytes bytes)';
  }

  @override
  String get noCapturedAudioToExport => 'Nog geen opname om te exporteren';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'WAV-opname opslaan mislukt: $error';
  }

  @override
  String get audioPitchAnalysis => 'Toonhoogteanalyse';

  @override
  String get reanalyzeAudio => 'Audio opnieuw analyseren';

  @override
  String get analyze => 'Analyseren';

  @override
  String get changeAlgorithmWeighting => 'Algoritme of weging wijzigen';

  @override
  String get openAnotherAudioFile => 'Ander audiobestand openen';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Nieuwe analyse mislukt: $error';
  }

  @override
  String get playAction => 'Afspelen';

  @override
  String get pauseAction => 'Pauzeren';

  @override
  String get muteAction => 'Dempen';

  @override
  String get unmuteAction => 'Geluid aan';

  @override
  String framesCount(int count) {
    return '$count frames';
  }

  @override
  String samplesCount(int count) {
    return '$count samples';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Toonladder: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Nauwkeurig akoestisch stemapparaat';

  @override
  String get scaleIntervals => 'Intervallen';

  @override
  String get noteColumn => 'Noot';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Verhouding';

  @override
  String get centsOffsetColumn => 'Afwijking in cent';

  @override
  String get scaleDegreeIntervalsCents => 'Intervallen per trap (cent)';

  @override
  String get harmonicFrequencyRatios => 'Harmonische frequentieverhoudingen';

  @override
  String get commaLegend =>
      'PC = pythagoreïsch komma (531441/524288), SC = syntonisch komma (81/80), S = schisma (32805⁄32768).';

  @override
  String rootWithValue(String root) {
    return 'Grondtoon: $root';
  }

  @override
  String get fifthColumn => 'Kwint';

  @override
  String get modificationColumn => 'Aanpassing';

  @override
  String get offsetColumn => 'Verschuiving';

  @override
  String fifthIndex(int index) {
    return 'Kwint $index';
  }

  @override
  String get closingGap => 'Sluitingsverschil';

  @override
  String get closingFifthFC => 'F – C (sluiting)';

  @override
  String get importScl => '.scl importeren';

  @override
  String get exportScl => '.scl exporteren';

  @override
  String get exportSclTitle => 'Scala exporteren (.scl)';

  @override
  String get newCustomTemperament => 'Nieuwe eigen stemming';

  @override
  String get invalidSclFile => 'Ongeldig Scala-bestand (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Importeren van .scl mislukt: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Exporteren van .scl mislukt: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Eigen stemming ‘$name’ verwijderen?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count stappen per octaaf';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Moet > $cents ¢ zijn';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Naam van noot $index bewerken';
  }

  @override
  String get noteNameLabel => 'Nootnaam';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Aantal stappen per octaaf ($min – $max)';
  }

  @override
  String get pleaseEnterNumber => 'Voer een getal in';

  @override
  String get invalidInteger => 'Ongeldig geheel getal';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Moet tussen $min en $max liggen';
  }

  @override
  String get invalidStretchTuningFile =>
      'Ongeldig bestand voor gespreide stemming.';

  @override
  String importedStretchName(int index) {
    return 'Geïmporteerde spreiding $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Importeren van stemcurves mislukt: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Exporteren van stemcurves mislukt: $error';
  }

  @override
  String get exportCustomStretchTunings => 'Eigen stemcurves exporteren';

  @override
  String get importStretchTunings => 'Stemcurves importeren';

  @override
  String get frequencyRequired => 'Frequentie vereist';

  @override
  String get mustBePositiveNumber => 'Moet positief zijn';

  @override
  String get mustBeMax50000Hz => 'Mag maximaal 50000 Hz zijn';

  @override
  String get frequencyAlreadyExists => 'Frequentie bestaat al';

  @override
  String get stretchRequired => 'Spreiding vereist';

  @override
  String get mustBeValidNumber => 'Geef een geldig getal op';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Moet tussen −1200 en +1200 ¢ liggen';

  @override
  String octaveNumber(int octave) {
    return 'Octaaf $octave';
  }

  @override
  String get standardPresets => 'Standaardwaarden';

  @override
  String get preset440Concert => '440 Hz (concert)';

  @override
  String get preset442Symphony => '442 Hz (symfonie)';

  @override
  String get preset415Baroque => '415 Hz (barok)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Ongeldige getalnotatie';

  @override
  String get frequencyMustBeGreaterThanZero => 'Frequentie moet positief zijn';

  @override
  String get invalidInstrumentFile => 'Ongeldig instrumentbestand.';

  @override
  String failedToImportInstruments(String error) {
    return 'Instrumenten importeren mislukt: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Instrumenten exporteren mislukt: $error';
  }

  @override
  String get exportCustomInstruments => 'Eigen instrumenten exporteren';

  @override
  String get importInstruments => 'Instrumenten importeren';

  @override
  String get allSemitonesChromatic => 'Alle halve tonen (chromatisch)';

  @override
  String get customInstrumentDefaultName => 'Eigen instrument';

  @override
  String stringsPreviewCount(int count) {
    return 'Voorbeeld ($count snaren)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Toon van snaar $index: $note';
  }

  @override
  String get accidentalLabel => 'Voorteken: ';

  @override
  String get naturalAccidental => 'Herstellingsteken (♮)';

  @override
  String get sharpAccidental => 'Kruis (♯)';

  @override
  String get flatAccidental => 'Mol (♭)';

  @override
  String get octaveLabel => 'Octaaf: ';

  @override
  String get selectClef => 'Sleutel kiezen';

  @override
  String get microphoneSilentMuted =>
      'Geen microfoonsignaal. Controleer de dempschakelaar.';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Microfoontoegang geweigerd. Geef toestemming in Instellingen.';

  @override
  String get temperamentEditorTitle => 'Stemming bewerken';

  @override
  String get numberOfNotesTitle => 'Aantal noten';

  @override
  String get deleteLabel => 'Verwijderen';

  @override
  String get editLabel => 'Bewerken';

  @override
  String get oscilloscope => 'Oscilloscoop';

  @override
  String get shareFile => 'Delen';

  @override
  String failedToShare(String error) {
    return 'Delen mislukt: $error';
  }

  @override
  String get showQuickSettingsBar => 'Onderbalk tonen';

  @override
  String get showQuickSettingsBarDesc =>
      'Sneltoetsen voor referentietoon, stemming, voortekens en spreiding onderaan tonen';

  @override
  String get scientificSections => 'Panelen wetenschappelijk stemapparaat';

  @override
  String get scientificSectionsDesc => 'Panelen inschakelen of verplaatsen';

  @override
  String get scientificSectionSpectrum => 'Frequentiespectrum (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrelatie / oscilloscoop';

  @override
  String get scientificSectionPitchHistory => 'Toonhoogteverloop';

  @override
  String get scientificSectionNoteStaff => 'Notenbalk';

  @override
  String get microphoneAccessTitle => 'Microfoontoegang';

  @override
  String get insufficientAudioForPitch =>
      'Onvoldoende samples om de toonhoogte te analyseren.';

  @override
  String get playbackUnavailable =>
      'Afspelen niet beschikbaar. U kunt de analyse nog bekijken.';

  @override
  String get scrollStringsToCenter => 'Snaren centreren';

  @override
  String get scrollToNextMatchingString => 'Naar volgende passende snaar';

  @override
  String get pitchHistoryNoteSpacing => 'Afstand in toonhoogtegrafiek';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Verticale afstand tussen noten aanpassen';

  @override
  String get pitchHistoryExponentialScale =>
      'Werkelijke toonhoogteschaal (exponentieel)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Lineaire frequentieas voor exponentieel toenemende nootafstanden';

  @override
  String get metroAppName => 'Metronoom';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Teleenheid';

  @override
  String get metroSixteenth => 'Zestiende';

  @override
  String get metroEighth => 'Achtste';

  @override
  String get metroQuarter => 'Kwartnoot';

  @override
  String get metroBeatsPerMinute => 'Tellen per minuut';

  @override
  String get metroSound => 'Geluid';

  @override
  String get metroNoteValue => 'Nootwaarde';

  @override
  String get metroRhythm => 'Ritme';

  @override
  String get metroSpeedIncrement => 'Tempostap';

  @override
  String get metroSpeedLimits => 'Tempogrenzen';

  @override
  String get metroMinimumSpeed => 'Minimumtempo';

  @override
  String get metroMaximumSpeed => 'Maximumtempo';

  @override
  String get metroSpeedChangingSensitivity =>
      'Gevoeligheid van de temporegeling';

  @override
  String get metroTapIn => 'Tempo tikken';

  @override
  String get metroAlternate => 'Afwisselen';

  @override
  String get metroBounce => 'Stuiteren';

  @override
  String get metroBlink => 'Knipperen';

  @override
  String get metroTickVisualization => 'Telweergave';

  @override
  String get metroMinimize => 'Inklappen';

  @override
  String get metroMaximize => 'Uitklappen';

  @override
  String get metroOff => 'Uit';

  @override
  String metroLineN(int count) {
    return 'Regel $count';
  }

  @override
  String get metroAddNoteline => 'Notenregel toevoegen';

  @override
  String metroNSelected(int count) {
    return '$count geselecteerd';
  }

  @override
  String get metroReset => 'Herstellen';

  @override
  String get metroVolume => 'Volume';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Volume, $percent %';
  }

  @override
  String get metroMoveLeft => 'Naar links';

  @override
  String get metroMoveRight => 'Naar rechts';

  @override
  String get metroMoveDown => 'Omlaag';

  @override
  String get metroMoveUp => 'Omhoog';

  @override
  String get metroBaseDrum => 'Basdrum';

  @override
  String get metroSnare => 'Snaredrum';

  @override
  String get metroSticks => 'Stokken';

  @override
  String get metroWoodblock => 'Houtblok';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Rust';

  @override
  String get metroPlaybackError =>
      'De metronoom kan niet afspelen. Probeer het opnieuw.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen per cm',
      one: '$count stap per cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Regel selecteren of deselecteren';

  @override
  String get metroSaveError => 'Kan metronoominstellingen niet opslaan.';

  @override
  String get metroTuning => 'Stemmen';

  @override
  String get metroAddEffect => 'Effect toevoegen';

  @override
  String get metroRandomMute => 'Willekeurig dempen';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Willekeurig dempen, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Kans op dempen: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Noten altijd gedempt';

  @override
  String get metroNoNotesMuted => 'Noten nooit gedempt';

  @override
  String get metroStartAtNthCycle => 'Begin bij cyclus';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Begin bij cyclus $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'De waarde moet groter zijn dan nul.';

  @override
  String get metroModifyBpm => 'Tempo wijzigen';

  @override
  String get metroChangeBy => 'Wijzigen met';

  @override
  String get metroEvery => 'Elke';

  @override
  String get metroCycles => 'cycli';

  @override
  String get metroStopAt => 'Stoppen bij';

  @override
  String get metroStopPlaybackAtLimit => 'Afspelen stoppen bij de grens';

  @override
  String get metroPlaybackStopsAtLimit => 'Afspelen stopt bij de grens';

  @override
  String get metroLimitReached => 'Grens bereikt';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Stoppen bij $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm per $count cycli',
      one: '$delta bpm per cyclus',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'De wijziging ($delta bpm) is geen veelvoud van de stap ($step bpm). Het tempo wordt afgerond.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'De grens ($limit bpm) ligt buiten het bereik ($minimum–$maximum bpm) en kan niet worden bereikt.';
  }

  @override
  String get metroStopPlayback => 'Afspelen stoppen';

  @override
  String get metroCyclesUntilStop => 'Cycli tot stoppen';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Cycli tot stoppen: $count';
  }

  @override
  String get metroTapAutoStart => 'Automatisch starten';

  @override
  String get metroPlayAfterTaps => 'Aantal tikken voor de start';

  @override
  String metroTapCount(int count) {
    return 'Tempo tikken ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afspelen na $count tikken',
      one: 'Afspelen na 1 tik',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Tik verder voor meer precisie ($count)';
  }

  @override
  String get metroStopwatch => 'Stopwatch';

  @override
  String get metroTakeTime => 'Tijd meten';

  @override
  String get metroCountBars => 'Maten tellen';

  @override
  String get metroCountBeats => 'Tellen bijhouden';

  @override
  String metroTimeInterval(String seconds) {
    return 'Tijdsinterval: $seconds s';
  }

  @override
  String get metroSecondsWord => 'seconden';

  @override
  String get metroBars => 'maten';

  @override
  String get metroBeats => 'tellen';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scène';

  @override
  String get metroScenes => 'Scènes';

  @override
  String get metroSceneName => 'Scènenaam';

  @override
  String get metroSaveScene => 'Scène opslaan';

  @override
  String get metroSaveAs => 'Opslaan als …';

  @override
  String get metroEditScene => 'Scène bewerken';

  @override
  String get metroCopyScene => 'Scène kopiëren';

  @override
  String get metroNewScene => 'Nieuw';

  @override
  String get metroNoScenes => 'Er zijn nog geen scènes opgeslagen.';

  @override
  String get metroCompactView => 'Compacte weergave';

  @override
  String get metroDetailedView => 'Detailweergave';

  @override
  String get metroFollowTheme => 'Hoofdthema volgen';

  @override
  String get metroPreviousScene => 'Vorige scène';

  @override
  String get metroNextScene => 'Volgende scène';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scènes laden.',
      one: '1 scène laden.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Items delen';

  @override
  String get metroExportScenes => 'Items opslaan in bestand';

  @override
  String get metroImportScenes => 'Items laden uit bestand';

  @override
  String get metroNoScenesToSave => 'Er zijn geen items om op te slaan.';

  @override
  String get metroNoScenesToShare => 'Er zijn geen items om te delen.';

  @override
  String get metroSceneWriteFailed => 'Kan items niet naar bestand schrijven';

  @override
  String get metroSounds => 'Geluiden';

  @override
  String get metroPercussion => 'Slagwerk';

  @override
  String get metroSineWaves => 'Sinusgolven';

  @override
  String get metroSoundEditor => 'Geluidseditor';

  @override
  String get metroChooseSound => 'Geluid kiezen';

  @override
  String get metroOpenFile => 'Bestand openen';

  @override
  String get metroBuiltInSound => 'Ingebouwd geluid kiezen';

  @override
  String get metroBankName => 'Naam van geluidsbank';

  @override
  String get metroCopyNoun => 'Kopie';

  @override
  String get metroSine => 'Sinus';

  @override
  String get metroDuration => 'Duur';

  @override
  String get metroSoundLoading => 'Laden …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Ingekort tot $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return '$seconds s geïmporteerd.';
  }

  @override
  String get metroSoundFailed => 'Kan bestand niet laden.';

  @override
  String get metroVibrationDuration => 'Trillingsduur';

  @override
  String get metroAudition => 'Geluid beluisteren';

  @override
  String get metroCreateBank => 'Geluidsbank maken';

  @override
  String get metroVisualization => 'Visualisatie';

  @override
  String get metroDelayVisualEffects => 'Visuele effecten vertragen';

  @override
  String get metroSpeedSelection => 'Tempokeuze';

  @override
  String get metroVibration => 'Trillen';

  @override
  String get metroVibratingNotes => 'Trillen bij noten';

  @override
  String get metroVibrationStrength => 'Trillingssterkte';

  @override
  String get metroVibrationDelay => 'Trillingsvertraging';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Samplefrequentie';

  @override
  String get metroQueue => 'Audiowachtrij';

  @override
  String get metroTranslations => 'Vertalingen';

  @override
  String get metroAudioApi => 'Audio-API';
}
