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
  String get appearance => 'Thème';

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
  String get expert => 'Avancé';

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
  String get notationRegional => 'Régional';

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
      other: '$count éléments supprimés',
      one: '$count élément supprimé',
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
      other: 'Écriture de $count éléments dans \"$filename\".',
      one: 'Écriture de $count élément dans \"$filename\".',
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
      other: 'Chargement de $count tempéraments',
      one: 'Chargement de $count tempérament',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chargement de $count accords étirés',
      one: 'Chargement de $count accord étiré',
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
  String get equalTemperament12 => 'Tempérament égal';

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
    return '$divisions-EDO';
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
  String get quarterCommaMeanTone => 'Mésotonique au ¼ de comma';

  @override
  String get quarterCommaMeanToneDesc => 'Tierces majeures pures';

  @override
  String get quarterCommaMeanToneAbbr => 'Mésotonique ¼ comma';

  @override
  String get thirdCommaMeanTone => 'Mésotonique au ⅓ de comma';

  @override
  String get thirdCommaMeanToneDesc => 'Tierces mineures pures';

  @override
  String get thirdCommaMeanToneAbbr => 'Mésotonique ⅓ comma';

  @override
  String get fifthCommaMeanTone => 'Mésotonique au ⅕ de comma';

  @override
  String get fifthCommaMeanToneDesc => 'Demi-tons diatoniques purs';

  @override
  String get fifthCommaMeanToneAbbr => 'Mésotonique ⅕ comma';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divisions au ¼ de comma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Divisions au ⅓ de comma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Autres divisions au ¼ de comma';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Septenaire';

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
  String get kirnberger2Desc => 'Divisions au ½ comma syntonique';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Divisions au ¼ de comma syntonique';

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
      'Armure : un dièse de plus ou un bémol de moins';

  @override
  String get keySignatureFlat =>
      'Armure : un bémol de plus ou un dièse de moins';

  @override
  String get staffClef => 'Clé';

  @override
  String get staffTargetShort => 'Cible';

  @override
  String get staffCurrentShort => 'Actuelle';

  @override
  String get staffDeviationShort => 'Écart';

  @override
  String get staffClefGrand => 'Piano (sol et fa)';

  @override
  String get staffClefTreble => 'Clé de sol';

  @override
  String get staffClefTenor => 'Ténor (sol octaviée)';

  @override
  String get staffClefBass => 'Clé de fa';

  @override
  String get chromaticAsStaff => 'Accordeur chromatique sur portée';

  @override
  String get chromaticAsStaffSummary =>
      'Afficher la note cible sur une portée au lieu de la liste';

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
  String get notationCarnatic => 'Carnatique';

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
      'Tierces majeures pures, 15 notes';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Mésotonique ¼ comma étendu';

  @override
  String get sensitivity => 'Sensibilité';

  @override
  String get deleteItems => 'Supprimer des éléments';

  @override
  String get databaseEmptyShare => 'Aucun élément à partager.';

  @override
  String get audioRecordPermissionRationale =>
      'Autorisez l\'accès au microphone pour commencer l\'accordage.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'L\'enregistrement audio n\'est pas pris en charge avec ces paramètres (erreur $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Impossible d\'accéder au microphone. Une autre application l\'utilise peut-être.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Échec de l\'enregistrement micro (erreur $error). Une autre application l\'utilise peut-être.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Écriture du fichier WAV : $filename';
  }

  @override
  String get failedWritingWaveFile => 'Échec d\'écriture du fichier WAV.';

  @override
  String get instruments => 'Instruments';

  @override
  String get edit => 'Modifier';

  @override
  String get copy => 'Copier';

  @override
  String get delete => 'Supprimer';

  @override
  String get temperaments => 'Tempéraments';

  @override
  String get save => 'Enregistrer';

  @override
  String get temperamentEditor => 'Modifier le tempérament';

  @override
  String get noteNumber => 'Nombre de notes';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Décalage d\'octave';

  @override
  String get ratio => 'rapport';

  @override
  String get temperamentName => 'Nom du tempérament';

  @override
  String get temperamentAbbreviation => 'Abréviation';

  @override
  String get temperamentDescription => 'Description';

  @override
  String get decreasingValueError =>
      'La valeur doit être supérieure à la précédente.';

  @override
  String get missingNoteName => 'Nom de note manquant.';

  @override
  String get missingValue => 'Valeur en cents ou rapport manquante.';

  @override
  String get duplicateNoteName => 'Nom de note en double.';

  @override
  String get invalidValue => 'Valeur invalide.';

  @override
  String maximumValueExceeded(int max) {
    return 'Valeur maximale de $max dépassée.';
  }

  @override
  String get edoTemperaments => 'Tempéraments égaux';

  @override
  String get otherTemperaments => 'Autres tempéraments';

  @override
  String get customTemperaments => 'Tempéraments personnalisés';

  @override
  String get searchTemperamentsHint =>
      'Rechercher un tempérament (ex. 19-EDO, Pur)...';

  @override
  String get notationVietnamese => 'Vietnamienne';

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
  String get useDefault => 'Valeur par défaut';

  @override
  String get detectFrequency => 'Détecter la fréquence';

  @override
  String get stretch => 'Écartement';

  @override
  String get stretchTuning => 'Accord étiré';

  @override
  String get noStretchTuning => 'Sans accord étiré';

  @override
  String get stretchTuningOff => 'L\'accord étiré est désactivé.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Données Railsback (moyenne)';

  @override
  String get name => 'Nom';

  @override
  String get description => 'Description';

  @override
  String get stretchTuningEditor => 'Modifier l\'accord étiré';

  @override
  String get stretchTuningInfo => 'Infos sur l\'accord étiré';

  @override
  String get stretchedFrequency => 'Fréquence étirée';

  @override
  String get inputIsNoNumber => 'L\'entrée n\'est pas un nombre valide.';

  @override
  String get valueMustBeLargerZero => 'La valeur doit être supérieure à zéro.';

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
    return 'Les fréquences étirées doivent être strictement croissantes (précédente : $prev Hz, actuelle : $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Scientifique';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numérotée';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Représentation d\'octave';

  @override
  String get language => 'Langue';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Par défaut du système';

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
  String get advancedAcousticDsp => 'DSP acoustique avancé';

  @override
  String get pitchAlgorithm => 'Algorithme de détection de hauteur';

  @override
  String get pitchAlgorithmSummary =>
      'Sélectionner l\'algorithme de suivi fréquentiel (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorrélation + Vocodeur)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algorithme de référence combinant autocorrélation temporelle et vocodeur de phase FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocodeur + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpolation FFT complexe sur 3 raies pour éviter les sauts de phase sur les notes aiguës.';

  @override
  String get pitchAlgoMpm => 'MPM (Méthode de McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Fonction de différence quadratique normalisée (NSDF) évitant les erreurs d\'octave.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Appariement harmonique bidirectionnel avec compensation d\'inharmonicité.';

  @override
  String get pitchAlgoPyin => 'pYIN (Suivi probabiliste continu)';

  @override
  String get pitchAlgoPyinDescription =>
      'Suivi multi-candidats probabiliste avec lissage de continuité temporelle.';

  @override
  String get octaveJumpGate => 'Filtre de saut d\'octave à l\'attaque';

  @override
  String get octaveJumpGateSummary =>
      'Supprime les sauts d\'octave transitoires lors de l\'attaque.';

  @override
  String get medianFilter => 'Filtre médian anti-gigue';

  @override
  String get medianFilterSummary =>
      'Applique un filtre médian pondéré à 3 points avant la moyenne mobile.';

  @override
  String get acousticWeighting => 'Pondération acoustique';

  @override
  String get acousticWeightingSummary =>
      'Applique la courbe A pour atténuer le ronflement secteur 50/60 Hz et les bruits de fond.';

  @override
  String get acousticWeightingNone => 'Plate (Sans pondération)';

  @override
  String get acousticWeightingNoneDescription =>
      'Réponse en fréquence linéaire sans filtrage.';

  @override
  String get acousticWeightingA => 'Pondération A (Oreille humaine)';

  @override
  String get acousticWeightingADescription =>
      'Courbe IEC 61672 A ; atténue fortement le ronflement grave (Recommandé).';

  @override
  String get acousticWeightingC => 'Pondération C (Fort volume)';

  @override
  String get acousticWeightingCDescription =>
      'Courbe C standard pour les niveaux de pression acoustique élevés.';

  @override
  String get instrumentTuner => 'Accordeur d\'instrument';

  @override
  String get scientificTuner => 'Accordeur scientifique';

  @override
  String get selectInstrument => 'Choisir l\'instrument';

  @override
  String get referencePitchDialogTitle => 'Fréquence de référence La4 (Hz)';

  @override
  String get unlock => 'Déverrouiller';

  @override
  String get retry => 'Réessayer';

  @override
  String get dismiss => 'Fermer';

  @override
  String get resetTo440hz => 'Réinitialiser à 440 Hz';

  @override
  String get exportWav => 'Exporter WAV';

  @override
  String recordingExported(String filename) {
    return 'Enregistrement exporté : $filename';
  }

  @override
  String get noRecordingData => 'Aucune donnée audio à exporter';

  @override
  String exportFailed(String error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String get restoreAutoDetection => 'Rétablir la détection auto';

  @override
  String lockedString(String note) {
    return 'Corde verrouillée : $note';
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
      'Empêche la mise en veille de l\'écran pendant l\'accordage';

  @override
  String get toleranceDesc => 'Seuil de précision pour l\'indicateur vert';

  @override
  String get preferFlatDesc =>
      'Afficher les altérations en bémols (♭) plutôt qu\'en dièses';

  @override
  String get chromaticAsStaffDesc =>
      'Afficher la portée musicale en mode chromatique';

  @override
  String get sensitivityDesc => 'Seuil de niveau d\'entrée pour la détection';

  @override
  String get octaveJumpGateDesc =>
      'Élimine les doublages harmoniques transitoires à l\'attaque';

  @override
  String get medianFilterDesc => 'Filtre les pics isolés aberrants';

  @override
  String get scientificModeDesc =>
      'Activer les vues spectre FFT et autocorrélation';

  @override
  String get numMovingAverageDesc =>
      'Taille du tampon de lissage par moyenne mobile';

  @override
  String get windowSizeDesc => 'Longueur du tampon d\'analyse en échantillons';

  @override
  String get pitchSearchFloor => 'Limite basse de recherche';

  @override
  String get overlapDesc =>
      'Chevauchement entre fenêtres d\'analyse consécutives';

  @override
  String get pitchHistoryDurationDesc =>
      'Fenêtre temporelle affichée sur l\'historique';

  @override
  String get jumpToNewPitchDirect => 'Sauter directement à la nouvelle hauteur';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Après $count détections concordantes';
  }

  @override
  String get audioCaptureDesc =>
      'Capacité du tampon WAV (0 s désactive l\'export)';

  @override
  String get audioCaptureDisabled => 'Désactivé';

  @override
  String get displayOnLockScreenDesc =>
      'Permet d\'utiliser l\'accordeur sur l\'écran verrouillé';

  @override
  String get resetAllSettingsDesc => 'Restaurer tous les paramètres d\'usine';

  @override
  String get aboutTunerDesc => 'Version et spécifications techniques';

  @override
  String get resetSettingsConfirmTitle => 'Réinitialiser les paramètres';

  @override
  String get resetSettingsConfirmMessage =>
      'Voulez-vous vraiment restaurer tous les paramètres par défaut ? Cette action est irréversible.';

  @override
  String get algorithmMpmDesc =>
      'Haute précision et suppression robuste des erreurs d\'octave.';

  @override
  String get algorithmTwmDesc =>
      'Appariement spectral pour sons riches ou inharmoniques.';

  @override
  String get algorithmClassicDesc =>
      'Autocorrélation FFT avec interpolation parabolique.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolation de phase vocodeur complexe sur 3 bins.';

  @override
  String get algorithmPyinDesc =>
      'Suivi de chemin Viterbi sur plusieurs trames.';

  @override
  String get weightingNone => 'Aucune (Plate)';

  @override
  String get weightingNoneDesc => 'Spectre linéaire brut sans pondération.';

  @override
  String get windowingTophatDesc =>
      'Sans fenêtre d\'atténuation (résolution fréquentielle max).';

  @override
  String get windowingHammingDesc =>
      'Atténuation modérée des lobes secondaires (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Fenêtre cos² lisse avec forte atténuation latérale.';

  @override
  String get pureBlackOled => 'Noir pur (OLED)';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get actions => 'Actions';

  @override
  String get searchStretchTuningsHint => 'Rechercher une courbe d\'accord...';

  @override
  String get deleteStretchTuning => 'Supprimer l\'accord étiré';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ?';
  }

  @override
  String get newStretchTuning => 'Nouvel accord étiré';

  @override
  String get noStretchPointsDefined =>
      'Aucun point défini.\nAppuyez sur + pour en ajouter.';

  @override
  String get editStretchPoint => 'Modifier le point';

  @override
  String get addStretchPoint => 'Ajouter un point';

  @override
  String get frequencyHz => 'Fréquence (Hz)';

  @override
  String get stretchCents => 'Écartement (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Doit être > précédent';

  @override
  String get createNewStretchTuning => 'Créer un accord étiré';

  @override
  String get predefinedSection => 'PRÉDÉFINIS';

  @override
  String get customSection => 'PERSONNALISÉS';

  @override
  String get searchInstruments => 'Rechercher des instruments...';

  @override
  String get customInstruments => 'Instruments personnalisés';

  @override
  String get predefinedInstruments => 'Instruments prédéfinis';

  @override
  String get newInstrument => 'Nouvel instrument';

  @override
  String get deleteInstrument => 'Supprimer l\'instrument';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ?';
  }

  @override
  String get instrumentNameEmpty =>
      'Le nom de l\'instrument ne peut pas être vide';

  @override
  String get addString => 'Ajouter une corde';

  @override
  String get deleteString => 'Supprimer la corde';

  @override
  String get selectIcon => 'Choisir une icône';

  @override
  String get duplicate => 'Dupliquer';

  @override
  String get guitarDropD => 'Guitare 6 cordes (Drop D)';

  @override
  String get guitarDadgad => 'Guitare 6 cordes (DADGAD)';

  @override
  String get guitarOpenD => 'Guitare 6 cordes (Open D)';

  @override
  String get guitarOpenG => 'Guitare 6 cordes (Open G)';

  @override
  String get banjo => 'Banjo 5 cordes';

  @override
  String get mandolin => 'Mandoline';

  @override
  String get viola => 'Alto';

  @override
  String get uiSection => 'Interface et apparence';

  @override
  String get waveformStrokeWidth => 'Épaisseur du tracé';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Épaisseur du trait de la courbe : $width px';
  }

  @override
  String get aboutApp => 'À propos';

  @override
  String get aboutAppSummary =>
      'Version, code source, licence et mentions tierces';

  @override
  String get appDescription =>
      'Accordeur chromatique multiplateforme haute précision avec algorithmes DSP acoustiques et tempéraments historiques.';

  @override
  String get version => 'Version';

  @override
  String get sourceCode => 'Dépôt de code source';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licence';

  @override
  String get licenseGpl => 'Licence publique générale GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Licence publique générale GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Licences tierces';

  @override
  String get thirdPartyLicensesSummary =>
      'Licences open source et mentions de droits d\'auteur';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get notationSettings => 'Système de notation';

  @override
  String get notationSettingsSummary =>
      'Conventions de noms de notes et styles d\'octave';

  @override
  String get octaveNotation => 'Notation d\'octave';

  @override
  String get notationStandard => 'Standard (Régionale)';

  @override
  String get notationStandardDesc =>
      'Noms de notes régionaux (C, D, E, F, G, A, B/H selon la langue)';

  @override
  String get notationInternationalDesc =>
      'Noms latins internationaux avec B (jamais H)';

  @override
  String get notationSolfegeDesc =>
      'Syllabes fixes (Do, Ré, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Notation carnatique classique (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Notation hindoustanie classique avec variantes Komal et Tivra';

  @override
  String get notationByzantineDesc =>
      'Noms liturgiques byzantins (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Noms vietnamiens traditionnels ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Scientifique (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Notation acoustique scientifique avec indice d\'octave entier';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Notation classique d\'Helmholtz avec apostrophes et indices';

  @override
  String get mpmParams => 'Paramètres de l\'algorithme MPM';

  @override
  String get mpmCutoffClarity => 'Seuil de clarté';

  @override
  String get mpmCutoffClaritySummary =>
      'Seuil de différence quadratique normalisée pour la périodicité';

  @override
  String get mpmPeakThresholdRatio => 'Ratio de seuil de pic';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Fraction du pic maximal pour accepter les sous-harmoniques';

  @override
  String get twmParams => 'Paramètres de l\'algorithme TWM';

  @override
  String get twmMaxHarmonics => 'Harmoniques max évaluées';

  @override
  String get twmMaxHarmonicsSummary =>
      'Nombre de pics harmoniques comparés au fondamental candidat';

  @override
  String get twmInharmonicity => 'Inharmonicité des cordes (B)';

  @override
  String get twmInharmonicitySummary =>
      'Coefficient de dispersion pour pianos acoustiques et clavecins';

  @override
  String get twmMaxMismatchError => 'Seuil maximal d\'erreur d\'appariement';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Seuil de rejet pour motifs spectraux discordants';

  @override
  String get staffDisplaySettings => 'Options d\'affichage de la portée';

  @override
  String get showStaffTargetNote => 'Afficher la note cible sur la portée';

  @override
  String get showStaffTargetNoteSummary =>
      'Afficher la tête de note cible sur la portée classique';

  @override
  String get showStaffCurrentNote =>
      'Afficher la hauteur actuelle sur la portée';

  @override
  String get showStaffCurrentNoteSummary =>
      'Afficher la hauteur mesurée en temps réel sur la portée';

  @override
  String get information => 'Informations';

  @override
  String get importAndAnalyzeAudio => 'Importer et analyser un audio';

  @override
  String get importAudioTitle => 'Importer un fichier audio pour analyse';

  @override
  String get selectAudioSourcePrompt =>
      'Sélectionnez une source audio à analyser hors ligne :';

  @override
  String get chooseAudioFileTitle =>
      'Choisir un fichier audio sur l\'appareil...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Décodage et analyse de l\'audio...';

  @override
  String get audioDecodingNoticeTitle => 'Avis de décodage audio';

  @override
  String failedToLoadAudio(String error) {
    return 'Échec du chargement audio : $error\n\nFormats pris en charge : WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Instantané WAV enregistré : $target ($bytes octets)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Aucun audio capturé disponible pour l\'export';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Échec de l\'enregistrement WAV : $error';
  }

  @override
  String get audioPitchAnalysis => 'Analyse de hauteur audio';

  @override
  String get reanalyzeAudio => 'Réanalyser l\'audio';

  @override
  String get analyze => 'Analyser';

  @override
  String get changeAlgorithmWeighting => 'Changer d\'algorithme / pondération';

  @override
  String get openAnotherAudioFile => 'Ouvrir un autre fichier audio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Échec de la réanalyse : $error';
  }

  @override
  String get playAction => 'Lecture';

  @override
  String get pauseAction => 'Pause';

  @override
  String get muteAction => 'Muet';

  @override
  String get unmuteAction => 'Activer le son';

  @override
  String framesCount(int count) {
    return '$count trames';
  }

  @override
  String samplesCount(int count) {
    return '$count échantillons';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Gamme : $sequence';
  }

  @override
  String get highPrecisionAcousticTuner =>
      'Accordeur acoustique haute précision';

  @override
  String get scaleIntervals => 'Intervalles de la gamme';

  @override
  String get noteColumn => 'Note';

  @override
  String get centsColumn => 'Cents';

  @override
  String get ratioColumn => 'Rapport';

  @override
  String get centsOffsetColumn => 'Décalage (cents)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervalles des degrés (Cents)';

  @override
  String get harmonicFrequencyRatios => 'Rapports de fréquences harmoniques';

  @override
  String get commaLegend =>
      'PC = Comma pythagoricien (531441/524288), SC = Comma syntonique (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Tonique : $root';
  }

  @override
  String get fifthColumn => 'Quinte';

  @override
  String get modificationColumn => 'Modification';

  @override
  String get offsetColumn => 'Décalage';

  @override
  String fifthIndex(int index) {
    return 'Quinte $index';
  }

  @override
  String get closingGap => 'Écart de clôture';

  @override
  String get closingFifthFC => 'F – C (clôture)';

  @override
  String get importScl => 'Importer .scl';

  @override
  String get exportScl => 'Exporter .scl';

  @override
  String get exportSclTitle => 'Exporter Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nouveau tempérament personnalisé';

  @override
  String get invalidSclFile => 'Fichier Scala (.scl) invalide.';

  @override
  String failedToImportScl(String error) {
    return 'Échec de l\'import .scl : $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Échec de l\'export .scl : $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Supprimer le tempérament personnalisé « $name » ?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count degrés par octave';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Doit être > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Modifier le nom de la note #$index';
  }

  @override
  String get noteNameLabel => 'Nom de note';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Entrez le nombre de degrés par octave ($min – $max) :';
  }

  @override
  String get pleaseEnterNumber => 'Veuillez entrer un nombre';

  @override
  String get invalidInteger => 'Entier invalide';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Doit être compris entre $min et $max';
  }

  @override
  String get invalidStretchTuningFile => 'Fichier d\'accord étiré invalide.';

  @override
  String importedStretchName(int index) {
    return 'Accord étiré importé $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Échec de l\'import des accords étirés : $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Échec de l\'export des accords étirés : $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exporter les accords étirés personnalisés';

  @override
  String get importStretchTunings => 'Importer des accords étirés';

  @override
  String get frequencyRequired => 'La fréquence est requise';

  @override
  String get mustBePositiveNumber => 'Doit être un nombre positif';

  @override
  String get mustBeMax50000Hz => 'Doit être <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Cette fréquence existe déjà';

  @override
  String get stretchRequired => 'L\'écartement est requis';

  @override
  String get mustBeValidNumber => 'Doit être un nombre valide';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Doit être entre -1200 et +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Octave $octave';
  }

  @override
  String get standardPresets => 'Préréglages standards';

  @override
  String get preset440Concert => '440 Hz (Concert)';

  @override
  String get preset442Symphony => '442 Hz (Symphonique)';

  @override
  String get preset415Baroque => '415 Hz (Baroque)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Format de nombre invalide';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'La fréquence doit être supérieure à zéro';

  @override
  String get invalidInstrumentFile => 'Fichier d\'instrument invalide.';

  @override
  String failedToImportInstruments(String error) {
    return 'Échec de l\'import d\'instruments : $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Échec de l\'export d\'instruments : $error';
  }

  @override
  String get exportCustomInstruments =>
      'Exporter les instruments personnalisés';

  @override
  String get importInstruments => 'Importer des instruments';

  @override
  String get allSemitonesChromatic => 'Tous les demi-tons (Chromatique)';

  @override
  String get customInstrumentDefaultName => 'Instrument personnalisé';

  @override
  String stringsPreviewCount(int count) {
    return 'Aperçu des cordes ($count cordes)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Hauteur corde $index : $note';
  }

  @override
  String get accidentalLabel => 'Altération : ';

  @override
  String get naturalAccidental => 'Bécarre (♮)';

  @override
  String get sharpAccidental => 'Dièse (♯)';

  @override
  String get flatAccidental => 'Bémol (♭)';

  @override
  String get octaveLabel => 'Octave : ';

  @override
  String get selectClef => 'Choisir la clé';

  @override
  String get microphoneSilentMuted =>
      'Entrée microphone silencieuse (vérifiez le commutateur muet).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'L\'autorisation microphone est refusée de façon permanente. Ouvrez les Réglages.';

  @override
  String get temperamentEditorTitle => 'Éditeur de tempérament';

  @override
  String get numberOfNotesTitle => 'Nombre de notes';

  @override
  String get deleteLabel => 'Supprimer';

  @override
  String get editLabel => 'Modifier';

  @override
  String get oscilloscope => 'Oscilloscope';

  @override
  String get shareFile => 'Partager';

  @override
  String failedToShare(String error) {
    return 'Échec du partage : $error';
  }

  @override
  String get showQuickSettingsBar => 'Afficher la barre inférieure';

  @override
  String get showQuickSettingsBarDesc =>
      'Afficher en bas les raccourcis de diapason, tempérament, altérations et accordage étiré';

  @override
  String get scientificSections => 'Sections de l’accordeur scientifique';

  @override
  String get scientificSectionsDesc =>
      'Activer ou réorganiser les panneaux de l’accordeur scientifique';

  @override
  String get scientificSectionSpectrum => 'Spectre de fréquences (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrélation / Oscilloscope';

  @override
  String get scientificSectionPitchHistory => 'Historique de hauteur';

  @override
  String get scientificSectionNoteStaff => 'Portée musicale';

  @override
  String get microphoneAccessTitle => 'Accès au microphone';

  @override
  String get insufficientAudioForPitch =>
      'Pas assez d’échantillons audio pour analyser la hauteur.';

  @override
  String get playbackUnavailable =>
      'La lecture audio est indisponible. Vous pouvez toujours consulter l’analyse.';

  @override
  String get scrollStringsToCenter => 'Centrer les cordes';

  @override
  String get scrollToNextMatchingString =>
      'Passer à la corde correspondante suivante';

  @override
  String get pitchHistoryNoteSpacing => 'Espacement du graphe de hauteur';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Ajuster l\'espacement vertical entre les notes sur le graphe';

  @override
  String get pitchHistoryExponentialScale =>
      'Échelle de hauteur réelle (exponentielle)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Utiliser un axe de fréquence linéaire pour un espacement exponentiel';

  @override
  String get metroAppName => 'Métronome';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Valeur de tempo';

  @override
  String get metroSixteenth => 'Double-croche';

  @override
  String get metroEighth => 'Croche';

  @override
  String get metroQuarter => 'Noire';

  @override
  String get metroBeatsPerMinute => 'Battements par minute';

  @override
  String get metroSound => 'Son';

  @override
  String get metroNoteValue => 'Durée de la note';

  @override
  String get metroRhythm => 'Motif rythmique';

  @override
  String get metroSpeedIncrement => 'Incrément du tempo';

  @override
  String get metroSpeedLimits => 'Plage de tempo';

  @override
  String get metroMinimumSpeed => 'Tempo minimum';

  @override
  String get metroMaximumSpeed => 'Tempo maximum';

  @override
  String get metroSpeedChangingSensitivity =>
      'Sensibilité du sélecteur de tempo';

  @override
  String get metroTapIn => 'Taper';

  @override
  String get metroAlternate => 'Alternance';

  @override
  String get metroBounce => 'Pendule';

  @override
  String get metroBlink => 'Flash';

  @override
  String get metroTickVisualization => 'Style de l\'animation';

  @override
  String get metroMinimize => 'Réduire';

  @override
  String get metroMaximize => 'Agrandir';

  @override
  String get metroOff => 'Éteint';

  @override
  String metroLineN(int count) {
    return 'Ligne $count';
  }

  @override
  String get metroAddNoteline => 'Ajouter une nouvelle ligne';

  @override
  String metroNSelected(int count) {
    return '$count sélectionné';
  }

  @override
  String get metroReset => 'Réinitialiser';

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
  String get metroMoveLeft => 'Déplacer vers la gauche';

  @override
  String get metroMoveRight => 'Déplacer vers la droite';

  @override
  String get metroMoveDown => 'Descendre';

  @override
  String get metroMoveUp => 'Monter';

  @override
  String get metroBaseDrum => 'Grosse caisse';

  @override
  String get metroSnare => 'Caisse claire';

  @override
  String get metroSticks => 'Baguettes';

  @override
  String get metroWoodblock => 'Woodblock';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Charleston';

  @override
  String get metroNoteRest => 'Silence';

  @override
  String get metroPlaybackError =>
      'Impossible de démarrer le métronome. Réessayez.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count crans par cm',
      one: '$count cran par cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Sélectionner ou désélectionner la ligne';

  @override
  String get metroSaveError =>
      'Impossible d’enregistrer les réglages du métronome.';

  @override
  String get metroTuning => 'Accordage';

  @override
  String get metroAddEffect => 'Ajouter un effet';

  @override
  String get metroRandomMute => 'Sourdine aléatoire';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Sourdine aléatoire, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probabilité de mise en sourdine : $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notes toujours en sourdine';

  @override
  String get metroNoNotesMuted => 'Notes jamais en sourdine';

  @override
  String get metroStartAtNthCycle => 'A partir du cycle';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'A partir du cycle : $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'La valeur doit être supérieure à zéro.';

  @override
  String get metroModifyBpm => 'Évolution du tempo';

  @override
  String get metroChangeBy => 'Variation';

  @override
  String get metroEvery => 'Tous les';

  @override
  String get metroCycles => 'cycles';

  @override
  String get metroStopAt => 'Jusqu’à';

  @override
  String get metroStopPlaybackAtLimit => 'Arrêter le métronome à la limite';

  @override
  String get metroPlaybackStopsAtLimit => 'Le métronome s’arrête à la limite';

  @override
  String get metroLimitReached => 'Limite atteinte';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Jusqu’à $limit BPM';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta BPM tous les $count cycles',
      one: '$delta BPM à chaque cycle',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'La variation ($delta BPM) n’est pas un multiple du pas configuré ($step BPM). Le tempo sera arrondi.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'La limite ($limit BPM) est hors de la plage configurée ($minimum–$maximum BPM) et ne sera pas atteinte.';
  }

  @override
  String get metroStopPlayback => 'Arrêter le métronome';

  @override
  String get metroCyclesUntilStop => 'Nombre de cycles avant l’arrêt';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Nombre de cycles avant l’arrêt : $count';
  }

  @override
  String get metroTapAutoStart => 'Démarrage automatique';

  @override
  String get metroPlayAfterTaps => 'Jouer après un nombre d’appuis';

  @override
  String metroTapCount(int count) {
    return 'Taper ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jouer après $count appuis',
      one: 'Jouer après 1 appui',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Appui pour précision ($count)';
  }

  @override
  String get metroStopwatch => 'Chronomètre';

  @override
  String get metroTakeTime => 'Afficher la durée';

  @override
  String get metroCountBars => 'Compter les mesures';

  @override
  String get metroCountBeats => 'Compter les temps';

  @override
  String metroTimeInterval(String seconds) {
    return 'Précision de la durée : $seconds s';
  }

  @override
  String get metroSecondsWord => 'secondes';

  @override
  String get metroBars => 'mesures';

  @override
  String get metroBeats => 'temps';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Réglage';

  @override
  String get metroScenes => 'Réglages';

  @override
  String get metroSceneName => 'Nom du réglage';

  @override
  String get metroSaveScene => 'Sauver le réglage';

  @override
  String get metroSaveAs => 'Sauver sous …';

  @override
  String get metroEditScene => 'Modifier le réglage';

  @override
  String get metroCopyScene => 'Copier le réglage';

  @override
  String get metroNewScene => 'Nouveau';

  @override
  String get metroNoScenes => 'Aucun réglage actuellement.';

  @override
  String get metroCompactView => 'Affichage compact';

  @override
  String get metroDetailedView => 'Affichage détaillé';

  @override
  String get metroFollowTheme => 'Suivre le thème principal';

  @override
  String get metroPreviousScene => 'Réglage précédent';

  @override
  String get metroNextScene => 'Réglage suivant';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réglages chargés.',
      one: '1 réglage chargé.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Partager les réglages';

  @override
  String get metroExportScenes => 'Enregistrer les éléments dans un fichier';

  @override
  String get metroImportScenes => 'Charger les éléments depuis un fichier';

  @override
  String get metroNoScenesToSave => 'Il n’y a pas d’élément à enregistrer.';

  @override
  String get metroNoScenesToShare => 'Aucun élément à partager.';

  @override
  String get metroSceneWriteFailed =>
      'Impossible d’enregistrer les réglages dans le fichier.';

  @override
  String get metroSounds => 'Sons';

  @override
  String get metroPercussion => 'Percussions';

  @override
  String get metroSineWaves => 'Sinusoïdales';

  @override
  String get metroSoundEditor => 'Éditeur de sons';

  @override
  String get metroChooseSound => 'Choisir le son';

  @override
  String get metroOpenFile => 'Ouvrir un fichier';

  @override
  String get metroBuiltInSound => 'Choisir un son intégré';

  @override
  String get metroBankName => 'Nom de la banque de sons';

  @override
  String get metroCopyNoun => 'Copier';

  @override
  String get metroSine => 'Sinusoïdale';

  @override
  String get metroDuration => 'Durée';

  @override
  String get metroSoundLoading => 'Chargement …';

  @override
  String metroSoundShortened(String seconds) {
    return 'Tronqué à $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importé $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Échec du chargement du fichier.';

  @override
  String get metroVibrationDuration => 'Durée de vibration';

  @override
  String get metroAudition => 'Écouter le son';

  @override
  String get metroCreateBank => 'Créer une banque de sons';

  @override
  String get metroVisualization => 'Visualisation';

  @override
  String get metroDelayVisualEffects => 'Décalage des effets visuels';

  @override
  String get metroSpeedSelection => 'Choix du tempo';

  @override
  String get metroVibration => 'Vibration';

  @override
  String get metroVibratingNotes => 'Vibrer à chaque note';

  @override
  String get metroVibrationStrength => 'Intensité des vibrations';

  @override
  String get metroVibrationDelay => 'Décalage des vibrations';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Fréquence d’échantillonnage';

  @override
  String get metroQueue => 'Tampon audio';

  @override
  String get metroTranslations => 'Traductions';

  @override
  String get metroAudioApi => 'API audio';
}
