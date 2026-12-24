// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get windowingFunction => 'Windowing function';

  @override
  String get windowHamming => 'Hamming window';

  @override
  String get windowHann => 'Hann window';

  @override
  String get noWindow => 'No windowing function';

  @override
  String get appearance => 'Theme';

  @override
  String get darkAppearance => 'Dark appearance';

  @override
  String get lightAppearance => 'Light appearance';

  @override
  String get systemAppearance => 'Appearance follows system settings';

  @override
  String get darkAppearanceShort => 'Dark';

  @override
  String get lightAppearanceShort => 'Light';

  @override
  String get systemAppearanceShort => 'System Default';

  @override
  String get settings => 'Settings';

  @override
  String get overlap => 'Window overlap';

  @override
  String get windowSize => 'Window size';

  @override
  String get minimumFrequency => 'Minimum frequency: ';

  @override
  String get pitchHistoryDuration => 'Duration of pitch history';

  @override
  String get pitchHistoryNumFaultyValues => 'Jump to new pitch';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'After $count similar pitch results',
      one: 'Directly jump to new pitch result',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Moving average';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Average over $count pitch results',
      one: 'No averaging',
    );
    return '$_temp0';
  }

  @override
  String get about => 'About';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\nVersion: $version\nLicense: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Reset all settings';

  @override
  String get resetSettingsPrompt => 'Do you really want to reset all settings?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get autocorrelation => 'autocorrelation';

  @override
  String get pitchHistory => 'pitch history';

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
  String get keepScreenOn => 'Keep screen on';

  @override
  String get displayOnLockScreen => 'Display on lock screen';

  @override
  String get samples => 'samples';

  @override
  String get scientificMode => 'Scientific mode';

  @override
  String get toleranceInCents => 'Tolerance';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Expert';

  @override
  String get basic => 'Basic';

  @override
  String get others => 'Others';

  @override
  String get chromatic => 'Chromatic';

  @override
  String get guitarEadgbe => '6-string guitar';

  @override
  String get bassEadg => '4-string bass';

  @override
  String get bassBeadg => '5-string bass';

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
  String get notation => 'Notation';

  @override
  String get notationRegional => 'Regional';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfège';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'International';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Violin';

  @override
  String get abort => 'Abort';

  @override
  String get instrumentName => 'Instrument name';

  @override
  String get addNote => 'Add note';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get latelyDetectedNotes => 'Lately detected tones';

  @override
  String get done => 'Done';

  @override
  String get editInstrument => 'Edit instrument';

  @override
  String get predefinedItems => 'Default';

  @override
  String get customItem => 'Custom';

  @override
  String fileEmpty(String filename) {
    return 'File is empty: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'File is invalid: $filename';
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
  String get undo => 'Undo';

  @override
  String get pickIcon => 'Pick icon';

  @override
  String copyExtension(String name) {
    return '$name (copy)';
  }

  @override
  String get failedToArchiveItems => 'Failed to write items to file';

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
  String get databaseEmpty => 'There are no items which can be saved.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loading $count instruments',
      one: 'Loading $count instrument',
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
  String get replaceCurrentList => 'Replace current list';

  @override
  String get prependCurrentList => 'Prepend to current list';

  @override
  String get appendCurrentList => 'Append to current list';

  @override
  String get share => 'Share items';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sharing $count items',
      one: 'Sharing $count items',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Load items from file';

  @override
  String get saveToDisk => 'Save items to file';

  @override
  String get preferFlat => 'Prefer \\u266D over \\u266F';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Cello';

  @override
  String get doubleBassEadg => 'Double bass';

  @override
  String get equalTemperament12 => 'Equal temperament';

  @override
  String equalTemperamentX(int divisions) {
    return 'Equal temperament $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes per octave',
      one: '$count note per octave',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pythagorean tuning';

  @override
  String get pythagoreanTuningAbbr => 'Pythagorean';

  @override
  String get pureTuning => 'Just tuning';

  @override
  String get pureTuningDesc => '5-limit, asymmetric scale';

  @override
  String get pureTuningAbbr => 'Just';

  @override
  String get quarterCommaMeanTone => '¼ comma meantone';

  @override
  String get quarterCommaMeanToneDesc => 'Pure major 3rds';

  @override
  String get quarterCommaMeanToneAbbr => '¼ comma meantone';

  @override
  String get thirdCommaMeanTone => '⅓ comma meantone';

  @override
  String get thirdCommaMeanToneDesc => 'Pure minor 3rds';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ comma meantone';

  @override
  String get fifthCommaMeanTone => '⅕ comma meantone';

  @override
  String get fifthCommaMeanToneDesc => 'Pure diatonic semitones';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ comma meantone';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => '¼ comma divisions';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => '⅓ comma divisions';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Other ¼ comma divisions';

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
  String get kirnberger1Desc => 'One syntonic comma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ syntonic comma divisions';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ syntonic comma divisions';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'For a village, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'For a small town, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'For a big city, 1732';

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
  String get referenceFrequency => 'Reference frequency';

  @override
  String get referenceNote => 'Reference note';

  @override
  String get frequency => 'Frequency';

  @override
  String get temperament => 'Temperament';

  @override
  String get rootNote => 'Key note';

  @override
  String get testTuning => 'Test tuning';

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
      'pC: Pythagorean Comma, 531441\\u2044524288\nsC: Syntonic Comma, 81\\u204480\nsch: Schisma, 32805\\u204432768';

  @override
  String get circleOfFifths => 'Circle of fifths';

  @override
  String get setDefault => 'Reset to default';

  @override
  String get acknowledged => 'Acknowledged';

  @override
  String get blackNightMode => 'Black background in dark mode';

  @override
  String get systemColorAccents => 'Color accents from system';

  @override
  String get incorrectTemperament => 'Incompatible temperament!';

  @override
  String get keySignatureSharp =>
      'Key signature: one more sharp or one less flat';

  @override
  String get keySignatureFlat =>
      'Key signature: one more flat or one less sharp';

  @override
  String get staffClef => 'Clef';

  @override
  String get staffTargetShort => 'Target';

  @override
  String get staffCurrentShort => 'Current';

  @override
  String get staffDeviationShort => 'Deviation';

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
      'New temperament requires adapting the reference note!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Capture';

  @override
  String captureDuration(int seconds) {
    return 'Capture duration: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Disable capturing';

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
  String get searchTemperamentsHint =>
      'Search temperaments (e.g. 19-EDO, Pure)...';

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
  String get instrumentTuner => 'Instrument Tuner';

  @override
  String get scientificTuner => 'Scientific Tuner';

  @override
  String get selectInstrument => 'Select Instrument';

  @override
  String get referencePitchDialogTitle => 'A4 Reference Pitch (Hz)';

  @override
  String get unlock => 'Unlock';

  @override
  String get retry => 'Retry';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get resetTo440hz => 'Reset 440 Hz';

  @override
  String get exportWav => 'Export WAV';

  @override
  String recordingExported(String filename) {
    return 'Recording exported: $filename';
  }

  @override
  String get noRecordingData => 'No recording data to export';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get restoreAutoDetection => 'Restore Auto Detection';

  @override
  String lockedString(String note) {
    return 'Locked String: $note';
  }

  @override
  String get italian => 'Italian';

  @override
  String get russian => 'Russian';

  @override
  String get japanese => 'Japanese';

  @override
  String get portuguese => 'Portuguese';

  @override
  String get czech => 'Czech';

  @override
  String get swedish => 'Swedish';

  @override
  String get spanish => 'Spanish';

  @override
  String get vietnamese => 'Vietnamese';

  @override
  String get keepScreenOnDesc => 'Prevents display from sleeping while tuning';

  @override
  String get toleranceDesc => 'Threshold for green pitch accuracy indicator';

  @override
  String get preferFlatDesc =>
      'Display accidentals as flat instead of sharp (♭)';

  @override
  String get chromaticAsStaffDesc =>
      'Display musical stave in chromatic instrument mode';

  @override
  String get sensitivityDesc => 'Input gain threshold for pitch detection';

  @override
  String get octaveJumpGateDesc =>
      'Eliminates transient harmonic doubling attacks';

  @override
  String get medianFilterDesc => 'Filters anomalous single-frame pitch spikes';

  @override
  String get scientificModeDesc =>
      'Enable FFT spectrum and correlation analysis views';

  @override
  String get numMovingAverageDesc =>
      'Taps for outlier-removing smoothing buffer';

  @override
  String get windowSizeDesc => 'Analysis buffer sample length';

  @override
  String get pitchSearchFloor => 'Search floor';

  @override
  String get overlapDesc => 'Consecutive analysis frame overlap';

  @override
  String get pitchHistoryDurationDesc =>
      'Time window shown on pitch history plot';

  @override
  String get jumpToNewPitchDirect => 'Directly jump to new pitch result';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'After $count similar pitch results';
  }

  @override
  String get audioCaptureDesc =>
      'WAV export buffer capacity (0s disables export button)';

  @override
  String get audioCaptureDisabled => 'Disabled';

  @override
  String get displayOnLockScreenDesc =>
      'Allows tuner to be active over device lock screen';

  @override
  String get resetAllSettingsDesc => 'Restore factory default parameters';

  @override
  String get aboutTunerDesc => 'Version and architectural specifications';

  @override
  String get resetSettingsConfirmTitle => 'Reset Settings';

  @override
  String get resetSettingsConfirmMessage =>
      'Are you sure you want to restore all settings to default factory values? This cannot be undone.';

  @override
  String get algorithmMpmDesc =>
      'High precision, robust octave-jump suppression for strings.';

  @override
  String get algorithmTwmDesc =>
      'Harmonic spectral matching for rich/inharmonic overtones.';

  @override
  String get algorithmClassicDesc =>
      'FFT-based autocorrelation with parabolic peak fitting.';

  @override
  String get algorithmJacobsenDesc =>
      'Enhanced complex 3-bin phase vocoder interpolation.';

  @override
  String get algorithmPyinDesc =>
      'Viterbi path candidate tracking over time frames.';

  @override
  String get weightingNone => 'None (Flat)';

  @override
  String get weightingNoneDesc =>
      'Raw unweighted linear audio frequency spectrum.';

  @override
  String get windowingTophatDesc =>
      'No windowing attenuation (highest frequency resolution).';

  @override
  String get windowingHammingDesc =>
      'Moderate sidelobe suppression (-42 dB attenuation).';

  @override
  String get windowingHanningDesc =>
      'Smooth cos^2 window with strong sidelobe drop-off.';

  @override
  String get pureBlackOled => 'Pure Black (OLED)';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get actions => 'Actions';

  @override
  String get searchStretchTuningsHint => 'Search stretch tunings...';

  @override
  String get deleteStretchTuning => 'Delete Stretch Tuning';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get newStretchTuning => 'New Stretch Tuning';

  @override
  String get noStretchPointsDefined =>
      'No stretch points defined.\nTap + to add one.';

  @override
  String get editStretchPoint => 'Edit Stretch Point';

  @override
  String get addStretchPoint => 'Add Stretch Point';

  @override
  String get frequencyHz => 'Frequency (Hz)';

  @override
  String get stretchCents => 'Stretch (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Must be > previous';

  @override
  String get createNewStretchTuning => 'Create new stretch tuning';

  @override
  String get predefinedSection => 'PREDEFINED';

  @override
  String get customSection => 'CUSTOM';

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
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'License';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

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

  @override
  String get information => 'Information';

  @override
  String get importAndAnalyzeAudio => 'Import & Analyze Audio';

  @override
  String get importAudioTitle => 'Import Audio for Analysis';

  @override
  String get selectAudioSourcePrompt =>
      'Select an audio source to analyze offline:';

  @override
  String get chooseAudioFileTitle => 'Choose Audio File from Device...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Decoding and analyzing audio...';

  @override
  String get audioDecodingNoticeTitle => 'Audio Decoding Notice';

  @override
  String failedToLoadAudio(String error) {
    return 'Failed to load audio: $error\n\nSupported formats: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Saved WAV snapshot: $target ($bytes bytes)';
  }

  @override
  String get noCapturedAudioToExport =>
      'No captured audio available to export yet';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Failed to save WAV snapshot: $error';
  }

  @override
  String get audioPitchAnalysis => 'Audio Pitch Analysis';

  @override
  String get reanalyzeAudio => 'Re-analyze Audio';

  @override
  String get analyze => 'Analyze';

  @override
  String get changeAlgorithmWeighting => 'Change Algorithm / Weighting';

  @override
  String get openAnotherAudioFile => 'Open Another Audio File';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Failed to re-analyze audio: $error';
  }

  @override
  String get playAction => 'Play';

  @override
  String get pauseAction => 'Pause';

  @override
  String get muteAction => 'Mute';

  @override
  String get unmuteAction => 'Unmute';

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
    return 'Scale: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'High-Precision Acoustic Tuner';

  @override
  String get scaleIntervals => 'Scale Intervals';

  @override
  String get noteColumn => 'Note';

  @override
  String get centsColumn => 'Cents';

  @override
  String get ratioColumn => 'Ratio';

  @override
  String get centsOffsetColumn => 'Cents Offset';

  @override
  String get scaleDegreeIntervalsCents => 'Scale Degree Intervals (Cents)';

  @override
  String get harmonicFrequencyRatios => 'Harmonic Frequency Ratios';

  @override
  String get commaLegend =>
      'PC = Pythagorean comma (531441/524288), SC = Syntonic comma (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Root: $root';
  }

  @override
  String get fifthColumn => 'Fifth';

  @override
  String get modificationColumn => 'Modification';

  @override
  String get offsetColumn => 'Offset';

  @override
  String fifthIndex(int index) {
    return 'Fifth $index';
  }

  @override
  String get closingGap => 'Closing gap';

  @override
  String get closingFifthFC => 'F – C (closing)';

  @override
  String get importScl => 'Import .scl';

  @override
  String get exportScl => 'Export .scl';

  @override
  String get exportSclTitle => 'Export Scala (.scl)';

  @override
  String get newCustomTemperament => 'New custom temperament';

  @override
  String get invalidSclFile => 'Invalid Scala (.scl) file.';

  @override
  String failedToImportScl(String error) {
    return 'Failed to import .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Failed to export .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Delete custom temperament \"$name\"?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count steps per octave';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Must be > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Edit Note #$index Name';
  }

  @override
  String get noteNameLabel => 'Note name';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Enter the number of scale steps per octave ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Please enter a number';

  @override
  String get invalidInteger => 'Invalid integer';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Must be between $min and $max';
  }

  @override
  String get invalidStretchTuningFile => 'Invalid stretch tuning file.';

  @override
  String importedStretchName(int index) {
    return 'Imported Stretch $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Failed to import stretch tunings: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Failed to export stretch tunings: $error';
  }

  @override
  String get exportCustomStretchTunings => 'Export Custom Stretch Tunings';

  @override
  String get importStretchTunings => 'Import stretch tunings';

  @override
  String get frequencyRequired => 'Frequency is required';

  @override
  String get mustBePositiveNumber => 'Must be a positive number';

  @override
  String get mustBeMax50000Hz => 'Must be <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frequency already exists';

  @override
  String get stretchRequired => 'Stretch is required';

  @override
  String get mustBeValidNumber => 'Must be a valid number';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Must be between -1200 and +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Octave $octave';
  }

  @override
  String get standardPresets => 'Standard Presets';

  @override
  String get preset440Concert => '440 Hz (Concert)';

  @override
  String get preset442Symphony => '442 Hz (Symphony)';

  @override
  String get preset415Baroque => '415 Hz (Baroque)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Invalid number format';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frequency must be greater than zero';

  @override
  String get invalidInstrumentFile => 'Invalid instrument file.';

  @override
  String failedToImportInstruments(String error) {
    return 'Failed to import instruments: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Failed to export instruments: $error';
  }

  @override
  String get exportCustomInstruments => 'Export Custom Instruments';

  @override
  String get importInstruments => 'Import instruments';

  @override
  String get allSemitonesChromatic => 'All semitones (Chromatic)';

  @override
  String get customInstrumentDefaultName => 'Custom Instrument';

  @override
  String stringsPreviewCount(int count) {
    return 'Strings Preview ($count Strings)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Pitch for String $index: $note';
  }

  @override
  String get accidentalLabel => 'Accidental: ';

  @override
  String get naturalAccidental => 'Natural (♮)';

  @override
  String get sharpAccidental => 'Sharp (♯)';

  @override
  String get flatAccidental => 'Flat (♭)';

  @override
  String get octaveLabel => 'Octave: ';

  @override
  String get selectClef => 'Select clef';

  @override
  String get microphoneSilentMuted =>
      'Microphone input is silent (check hardware mute switch).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Microphone permission is permanently denied. Open Settings to grant access.';

  @override
  String get temperamentEditorTitle => 'Temperament Editor';

  @override
  String get numberOfNotesTitle => 'Number of Notes';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get editLabel => 'Edit';

  @override
  String get oscilloscope => 'Oscilloscope';

  @override
  String get shareFile => 'Share';

  @override
  String failedToShare(String error) {
    return 'Failed to share: $error';
  }

  @override
  String get showQuickSettingsBar => 'Show bottom bar';

  @override
  String get showQuickSettingsBarDesc =>
      'Display reference pitch, temperament, accidental, and stretch tuning shortcuts at the bottom';

  @override
  String get scientificSections => 'Scientific Tuner sections';

  @override
  String get scientificSectionsDesc =>
      'Enable or reorder panels in Scientific Tuner';

  @override
  String get scientificSectionSpectrum => 'Frequency Spectrum (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrelation / Oscilloscope';

  @override
  String get scientificSectionPitchHistory => 'Pitch History';

  @override
  String get scientificSectionNoteStaff => 'Musical Staff';

  @override
  String get microphoneAccessTitle => 'Microphone Access';

  @override
  String get insufficientAudioForPitch =>
      'Not enough audio samples for pitch analysis.';

  @override
  String get playbackUnavailable =>
      'Audio playback is unavailable. You can still inspect the analysis.';

  @override
  String get scrollStringsToCenter => 'Scroll strings to center';

  @override
  String get scrollToNextMatchingString => 'Scroll to next matching string';

  @override
  String get pitchHistoryNoteSpacing => 'Pitch graph spacing';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Adjust vertical spacing between notes on the pitch graph';

  @override
  String get pitchHistoryExponentialScale => 'True pitch scale (exponential)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Use linear frequency axis so note spacing grows exponentially with pitch';

  @override
  String get metroAppName => 'Metronome';

  @override
  String get metroSpeed => 'Speed';

  @override
  String get metroBeatNote => 'Beat note';

  @override
  String get metroSixteenth => 'Sixteenth';

  @override
  String get metroEighth => 'Eighth';

  @override
  String get metroQuarter => 'Quarter';

  @override
  String get metroBeatsPerMinute => 'Beats per minute';

  @override
  String get metroSound => 'Sound';

  @override
  String get metroNoteValue => 'Note value';

  @override
  String get metroRhythm => 'Rhythm';

  @override
  String get metroSpeedIncrement => 'Speed increment';

  @override
  String get metroSpeedLimits => 'Speed limits';

  @override
  String get metroMinimumSpeed => 'Minimum speed';

  @override
  String get metroMaximumSpeed => 'Maximum speed';

  @override
  String get metroSpeedChangingSensitivity => 'Speed changing sensitivity';

  @override
  String get metroTapIn => 'Tap in';

  @override
  String get metroAlternate => 'Alternate';

  @override
  String get metroBounce => 'Bounce';

  @override
  String get metroBlink => 'Blink';

  @override
  String get metroTickVisualization => 'Tick visualization';

  @override
  String get metroMinimize => 'Minimize';

  @override
  String get metroMaximize => 'Maximize';

  @override
  String get metroOff => 'Off';

  @override
  String metroLineN(int count) {
    return 'Line $count';
  }

  @override
  String get metroAddNoteline => 'Add noteline';

  @override
  String metroNSelected(int count) {
    return '$count selected';
  }

  @override
  String get metroReset => 'Reset';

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
  String get metroMoveLeft => 'Move left';

  @override
  String get metroMoveRight => 'Move right';

  @override
  String get metroMoveDown => 'Move down';

  @override
  String get metroMoveUp => 'Move up';

  @override
  String get metroBaseDrum => 'Base';

  @override
  String get metroSnare => 'Snare';

  @override
  String get metroSticks => 'Sticks';

  @override
  String get metroWoodblock => 'Woodblock';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Hihat';

  @override
  String get metroNoteRest => 'Rest';

  @override
  String get metroPlaybackError => 'Could not play the metronome. Try again.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps per cm',
      one: '$count step per cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Select or clear line';

  @override
  String get metroSaveError => 'Could not save metronome settings.';

  @override
  String get metroTuning => 'Tuning';

  @override
  String get metroAddEffect => 'Add effect';

  @override
  String get metroRandomMute => 'Random mute';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Random mute, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probability to be muted: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notes always muted';

  @override
  String get metroNoNotesMuted => 'Notes never muted';

  @override
  String get metroStartAtNthCycle => 'Start at cycle';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Start at cycle: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Value must be greater than zero.';

  @override
  String get metroModifyBpm => 'Modify bpm';

  @override
  String get metroChangeBy => 'Change by';

  @override
  String get metroEvery => 'Every';

  @override
  String get metroCycles => 'cycles';

  @override
  String get metroStopAt => 'Stop at';

  @override
  String get metroStopPlaybackAtLimit => 'Stop playback at limit';

  @override
  String get metroPlaybackStopsAtLimit => 'Playback stops at limit';

  @override
  String get metroLimitReached => 'Limit reached';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Stop at $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm every $count cycles',
      one: '$delta bpm every cycle',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'The change ($delta bpm) is not a multiple of the configured step ($step bpm). The tempo will be rounded.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'The limit ($limit bpm) is outside the configured range ($minimum–$maximum bpm) and cannot be reached.';
  }

  @override
  String get metroStopPlayback => 'Stop playback';

  @override
  String get metroCyclesUntilStop => 'Cycles until stop';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Cycles until stop: $count';
  }

  @override
  String get metroTapAutoStart => 'Auto start';

  @override
  String get metroPlayAfterTaps => 'Play after number of taps';

  @override
  String metroTapCount(int count) {
    return 'Tap in ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Play after $count taps',
      one: 'Play after 1 tap',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Tap on for accuracy ($count)';
  }

  @override
  String get metroStopwatch => 'Stopwatch';

  @override
  String get metroTakeTime => 'Take time';

  @override
  String get metroCountBars => 'Count bars';

  @override
  String get metroCountBeats => 'Count beats';

  @override
  String metroTimeInterval(String seconds) {
    return 'Time interval: $seconds s';
  }

  @override
  String get metroSecondsWord => 'seconds';

  @override
  String get metroBars => 'bars';

  @override
  String get metroBeats => 'beats';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scene';

  @override
  String get metroScenes => 'Scenes';

  @override
  String get metroSceneName => 'Scene name';

  @override
  String get metroSaveScene => 'Save scene';

  @override
  String get metroSaveAs => 'Save as …';

  @override
  String get metroEditScene => 'Edit scene';

  @override
  String get metroCopyScene => 'Copy scene';

  @override
  String get metroNewScene => 'New';

  @override
  String get metroNoScenes => 'Currently no saved scenes.';

  @override
  String get metroCompactView => 'Compact view';

  @override
  String get metroDetailedView => 'Detailed view';

  @override
  String get metroFollowTheme => 'Follow main theme';

  @override
  String get metroPreviousScene => 'Previous scene';

  @override
  String get metroNextScene => 'Next scene';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Loading $count scenes.',
      one: 'Loading 1 scene.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Share items';

  @override
  String get metroExportScenes => 'Save items to file';

  @override
  String get metroImportScenes => 'Load items from file';

  @override
  String get metroNoScenesToSave => 'There are no items which can be saved.';

  @override
  String get metroNoScenesToShare => 'There are no items to share.';

  @override
  String get metroSceneWriteFailed => 'Failed to write items to file';

  @override
  String get metroSounds => 'Sounds';

  @override
  String get metroPercussion => 'Percussion';

  @override
  String get metroSineWaves => 'Sine waves';

  @override
  String get metroSoundEditor => 'Sound editor';

  @override
  String get metroChooseSound => 'Choose sound';

  @override
  String get metroOpenFile => 'Open file';

  @override
  String get metroBuiltInSound => 'Choose built-in sound';

  @override
  String get metroBankName => 'Sound bank name';

  @override
  String get metroCopyNoun => 'Copy';

  @override
  String get metroSine => 'Sine';

  @override
  String get metroDuration => 'Duration';

  @override
  String get metroSoundLoading => 'Loading …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Shortened to $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Imported $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Loading file failed.';

  @override
  String get metroVibrationDuration => 'Vibration duration';

  @override
  String get metroAudition => 'Preview sound';

  @override
  String get metroCreateBank => 'Create sound bank';

  @override
  String get metroVisualization => 'Visualization';

  @override
  String get metroDelayVisualEffects => 'Delay visual effects';

  @override
  String get metroSpeedSelection => 'Speed selection';

  @override
  String get metroVibration => 'Vibration';

  @override
  String get metroVibratingNotes => 'Vibrating notes';

  @override
  String get metroVibrationStrength => 'Vibration strength';

  @override
  String get metroVibrationDelay => 'Vibration delay';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Sample rate';

  @override
  String get metroQueue => 'Audio queue';

  @override
  String get metroTranslations => 'Translations';

  @override
  String get metroAudioApi => 'Audio API';
}
