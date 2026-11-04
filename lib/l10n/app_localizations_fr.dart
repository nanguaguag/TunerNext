// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
  String get windowingFunction => 'Fenêtrage';

  @override
  String get windowHamming => 'Fenêtre de Hamming';

  @override
  String get windowHann => 'Fenêtre de Hann';

  @override
  String get noWindow => 'Pas de fenêtrage';

  @override
  String get appearance => 'Apparence';

  @override
  String get darkAppearance => 'Apparence sombre';

  @override
  String get lightAppearance => 'Apparence claire';

  @override
  String get systemAppearance => 'Selon les paramètres du système';

  @override
  String get darkAppearanceShort => 'Sombre';

  @override
  String get lightAppearanceShort => 'Clair';

  @override
  String get systemAppearanceShort => 'Auto';

  @override
  String get settings => 'Paramètres';

  @override
  String get overlap => 'Chevauchement de la fenêtre';

  @override
  String get windowSize => 'Taille de la fenêtre';

  @override
  String get minimumFrequency => 'Fréquence minimale\\u00A0:';

  @override
  String get pitchHistoryDuration => 'Durée de l’historique de la hauteur';

  @override
  String get pitchHistoryNumFaultyValues => 'Allez à la nouvelle hauteur';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Après $count valeurs similaires de hauteur',
      one: 'Aller directement à la nouvelle valeur de la hauteur',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Moyenne glissante';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moyenne sur $count valeurs de hauteur',
      one: 'Pas de moyenne',
    );
    return '$_temp0';
  }

  @override
  String get about => 'À propos';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\nVersion: $version\nLicence: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Réinitialiser tous les paramètres';

  @override
  String get resetSettingsPrompt =>
      'Êtes-vous sûr de vouloir réinitialiser tous les paramètres\\u00A0?';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get autocorrelation => 'autocorrélation';

  @override
  String get pitchHistory => 'historique des hauteurs';

  @override
  String get spectrum => 'spectre';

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
  String get keepScreenOn => 'Maintenir l’écran allumé';

  @override
  String get displayOnLockScreen => 'Afficher sur l\'écran de verrouillage';

  @override
  String get samples => 'échantillons';

  @override
  String get scientificMode => 'Mode scientifique';

  @override
  String get toleranceInCents => 'Tolérance';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Expert';

  @override
  String get basic => 'Basique';

  @override
  String get others => 'Autres';

  @override
  String get chromatic => 'Chromatique';

  @override
  String get guitarEadgbe => 'Guitare à 6 cordes';

  @override
  String get bassEadg => 'Basse à 4 cordes';

  @override
  String get bassBeadg => 'Basse à 5 cordes';

  @override
  String get ukuleleGcea => 'Ukulélé';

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
  String get dSolfege => 'Ré';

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
  String get notationRegional => 'Défaut';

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
  String get violinGdae => 'Violon';

  @override
  String get abort => 'Annuler';

  @override
  String get instrumentName => 'Nom d’instrument';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get deleteNote => 'Supprimer une note';

  @override
  String get latelyDetectedNotes => 'Dernière notes détectées';

  @override
  String get done => 'Fait';

  @override
  String get editInstrument => 'Éditer l’instrument';

  @override
  String get predefinedItems => 'Défaut';

  @override
  String get customItem => 'Personnalisé';

  @override
  String fileEmpty(String filename) {
    return 'Le fichier est vide\\u00A0: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Le fichier est invalide\\u00A0: $filename';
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
  String get undo => 'Annuler';

  @override
  String get pickIcon => 'Choisir une icône';

  @override
  String copyExtension(String name) {
    return '$name (copie)';
  }

  @override
  String get failedToArchiveItems =>
      'Impossible d’enregistrer les  dans le fichier';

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
  String get databaseEmpty => 'Il n’y a pas d’élément à enregistrer.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chargement de $count instruments',
      one: 'Chargement d’$count instrument',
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
  String get replaceCurrentList => 'Remplacer la liste actuelle';

  @override
  String get prependCurrentList => 'Ajouter en haut de la liste actuelle';

  @override
  String get appendCurrentList => 'Ajouter en bas de la liste actuelle';

  @override
  String get share => 'Partager les instruments';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partager $count éléments',
      one: 'Partager $count élément',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Charger les éléments depuis un fichier';

  @override
  String get saveToDisk => 'Enregistrer les éléments dans un fichier';

  @override
  String get preferFlat => 'Préférer \\u266D à \\u266F';

  @override
  String get violaCgda => 'Alto';

  @override
  String get celloCgda => 'Violoncelle';

  @override
  String get doubleBassEadg => 'Contrebasse';

  @override
  String get equalTemperament12 => 'Equal temperament';

  @override
  String equalTemperamentX(int divisions) {
    return 'Tempérament $divisions intervalles égaux';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes par octave',
      one: '$count note par octave',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Accord pythagoricien';

  @override
  String get pythagoreanTuningAbbr => 'pythagoricien';

  @override
  String get pureTuning => 'Intonation juste';

  @override
  String get pureTuningDesc => 'à quintes et tierces justes';

  @override
  String get pureTuningAbbr => 'juste';

  @override
  String get quarterCommaMeanTone => 'Mésotonique ¼ comma';

  @override
  String get quarterCommaMeanToneDesc => 'Tierce majeure pure';

  @override
  String get quarterCommaMeanToneAbbr => 'Mésotonique ¼ comma';

  @override
  String get thirdCommaMeanTone => 'Mésotonique ⅓ comma';

  @override
  String get thirdCommaMeanToneDesc => 'Tierce mineure pure';

  @override
  String get thirdCommaMeanToneAbbr => 'Mésotonique ⅓ comma';

  @override
  String get fifthCommaMeanTone => 'Mésotonique ⅕ comma';

  @override
  String get fifthCommaMeanToneDesc => 'Pure diatonic semitones';

  @override
  String get fifthCommaMeanToneAbbr => 'Mésotonique ⅕ comma';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divisions ¼ comma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Divisions ⅓ comma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Autres divisions ¼ comma';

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
  String get kirnberger1Desc => 'Un comma syntonique';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Divisions ½ comma syntonique';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Divisions ¼ comma syntonique';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Pour un village, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Pour une petite ville, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Pour une grande ville, 1732';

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
  String get referenceFrequency => 'Fréquence de référence';

  @override
  String get referenceNote => 'Note de référence';

  @override
  String get frequency => 'Fréquence';

  @override
  String get temperament => 'Tempérament';

  @override
  String get rootNote => 'Note de base';

  @override
  String get testTuning => 'Accordage de test';

  @override
  String get details => 'Détails';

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
      'pC: Comma pythagoricien, 531441\\u2044524288\nsC: Comma syntonique, 81\\u204480\nsch: Schisma, 32805\\u204432768';

  @override
  String get circleOfFifths => 'Cycle des quintes';

  @override
  String get setDefault => 'Réinitialiser à la valeur par défaut';

  @override
  String get acknowledged => 'Vu';

  @override
  String get blackNightMode => 'Arrière-plan noir en mode sombre';

  @override
  String get systemColorAccents => 'Couleur d’accentuation du système';

  @override
  String get incorrectTemperament => 'Tempérament incompatible\\u00A0!';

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
      'L’ajustement de la note de référence est requis pour un nouveau tempérament\\u00A0!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Enregistrer';

  @override
  String captureDuration(int seconds) {
    return 'Durée d’enregistrement\\u00A0: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Pas d’enregistrement';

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
  String get notationHindustani => 'hindoustanie';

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
  String get extendedQuarterCommaMeanTone => 'Mésotonique ¼ comma étendu';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Tierce majeure pure, 15 notes';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Mésotonique ¼ comma étendu';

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
      'Rechercher des tempéraments (ex. 19-EDO, Pur)...';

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
  String get instrumentTuner => 'Accordeur d\'instrument';

  @override
  String get scientificTuner => 'Accordeur scientifique';

  @override
  String get selectInstrument => 'Sélectionner un instrument';

  @override
  String get referencePitchDialogTitle => 'Hauteur de référence A4 (Hz)';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get retry => 'Réessayer';

  @override
  String get dismiss => 'Ignorer';

  @override
  String get resetTo440hz => 'Réinitialiser 440 Hz';

  @override
  String get exportWav => 'Exporter en WAV';

  @override
  String recordingExported(String filename) {
    return 'Enregistrement exporté : $filename';
  }

  @override
  String get noRecordingData => 'Aucune donnée d\'enregistrement à exporter';

  @override
  String exportFailed(String error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String get restoreAutoDetection => 'Restaurer la détection automatique';

  @override
  String lockedString(String note) {
    return 'Corde verrouillée : $note';
  }

  @override
  String get italian => 'Italien';

  @override
  String get russian => 'Russe';

  @override
  String get japanese => 'Japonais';

  @override
  String get portuguese => 'Portugais';

  @override
  String get czech => 'Tchèque';

  @override
  String get swedish => 'Suédois';

  @override
  String get spanish => 'Espagnol';

  @override
  String get vietnamese => 'Vietnamien';

  @override
  String get keepScreenOnDesc =>
      'Empêche l\'écran de s\'éteindre pendant l\'accordage';

  @override
  String get toleranceDesc =>
      'Seuil pour l\'indicateur vert de justesse de hauteur';

  @override
  String get preferFlatDesc =>
      'Afficher les altérations en bémol plutôt qu\'en dièse (♭)';

  @override
  String get chromaticAsStaffDesc =>
      'Afficher la portée musicale en mode instrument chromatique';

  @override
  String get sensitivityDesc =>
      'Seuil de sensibilité d\'entrée pour la détection de hauteur';

  @override
  String get octaveJumpGateDesc =>
      'Élimine les attaques transitoires de doublement harmonique';

  @override
  String get medianFilterDesc =>
      'Filtre les pics parasites anormaux sur une seule trame';

  @override
  String get scientificModeDesc =>
      'Activer le spectre FFT et les vues d\'analyse de corrélation';

  @override
  String get numMovingAverageDesc =>
      'Points de moyenne mobile pour lisser les valeurs aberrantes';

  @override
  String get windowSizeDesc => 'Longueur d\'échantillon du tampon d\'analyse';

  @override
  String get overlapDesc => 'Chevauchement consécutif des fenêtres d\'analyse';

  @override
  String get pitchHistoryDurationDesc =>
      'Fenêtre de temps affichée sur l\'historique de hauteur';

  @override
  String get jumpToNewPitchDirect =>
      'Sauter directement au nouveau résultat de hauteur';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Après $count hauteurs similaires';
  }

  @override
  String get audioCaptureDesc =>
      'Capacité du tampon d\'exportation WAV (0s désactive le bouton d\'exportation)';

  @override
  String get audioCaptureDisabled => 'Désactivé';

  @override
  String get displayOnLockScreenDesc =>
      'Permet à l\'accordeur de rester actif sur l\'écran de verrouillage';

  @override
  String get resetAllSettingsDesc =>
      'Restaurer les paramètres d\'usine par défaut';

  @override
  String get aboutTunerDesc => 'Spécifications de version et d\'architecture';

  @override
  String get resetSettingsConfirmTitle => 'Réinitialiser les paramètres';

  @override
  String get resetSettingsConfirmMessage =>
      'Voulez-vous vraiment restaurer tous les paramètres d\'usine ? Cette action est irréversible.';

  @override
  String get algorithmMpmDesc =>
      'Haute précision, suppression robuste des sauts d\'octave pour cordes.';

  @override
  String get algorithmTwmDesc =>
      'Correspondance spectrale harmonique pour harmoniques riches/inharmoniques.';

  @override
  String get algorithmClassicDesc =>
      'Autocorrélation basée sur FFT avec ajustement de crête parabolique.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolation de vocodeur de phase complexe à 3 bins améliorée.';

  @override
  String get algorithmPyinDesc =>
      'Suivi des candidats de chemin de Viterbi au fil du temps.';

  @override
  String get weightingNone => 'Aucune (Linéaire)';

  @override
  String get weightingNoneDesc =>
      'Spectre de fréquence audio linéaire brut non pondéré.';

  @override
  String get windowingTophatDesc =>
      'Aucune atténuation de fenêtre (résolution de fréquence maximale).';

  @override
  String get windowingHammingDesc =>
      'Suppression modérée des lobes secondaires (-42 dB d\'atténuation).';

  @override
  String get windowingHanningDesc =>
      'Fenêtre cos² douce avec forte atténuation des lobes secondaires.';

  @override
  String get pureBlackOled => 'Noir pur (OLED)';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get actions => 'Actions';

  @override
  String get searchStretchTuningsHint => 'Rechercher des accordages étirés...';

  @override
  String get deleteStretchTuning => 'Supprimer l\'accordage étiré';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Voulez-vous vraiment supprimer \"$name\" ?';
  }

  @override
  String get newStretchTuning => 'Nouvel accordage étiré';

  @override
  String get noStretchPointsDefined =>
      'Aucun point d\'étirement défini.\nAppuyez sur + pour en ajouter un.';

  @override
  String get editStretchPoint => 'Modifier le point d\'étirement';

  @override
  String get addStretchPoint => 'Ajouter un point d\'étirement';

  @override
  String get frequencyHz => 'Fréquence (Hz)';

  @override
  String get stretchCents => 'Étirement (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Doit être > à la précédente';

  @override
  String get createNewStretchTuning => 'Créer un accordage étiré';

  @override
  String get predefinedSection => 'PRÉDÉFINI';

  @override
  String get customSection => 'PERSONNALISÉ';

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
