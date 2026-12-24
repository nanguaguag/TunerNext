// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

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
  String get windowingFunction => 'Funzione finestra';

  @override
  String get windowHamming => 'Finestra di Hamming';

  @override
  String get windowHann => 'Finestra di Hann';

  @override
  String get noWindow => 'Nessuna funzione finestra';

  @override
  String get appearance => 'Tema';

  @override
  String get darkAppearance => 'Aspetto scuro';

  @override
  String get lightAppearance => 'Aspetto chiaro';

  @override
  String get systemAppearance => 'L\'aspetto segue il sistema';

  @override
  String get darkAppearanceShort => 'Scuro';

  @override
  String get lightAppearanceShort => 'Chiaro';

  @override
  String get systemAppearanceShort => 'Predefinito di sistema';

  @override
  String get settings => 'Impostazioni';

  @override
  String get overlap => 'Sovrapposizione finestra';

  @override
  String get windowSize => 'Dimensione finestra';

  @override
  String get minimumFrequency => 'Frequenza minima: ';

  @override
  String get pitchHistoryDuration => 'Durata cronologia intonazione';

  @override
  String get pitchHistoryNumFaultyValues => 'Salta alla nuova nota';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dopo $count risultati simili',
      one: 'Salta subito al nuovo risultato',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Media mobile';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Media su $count rilevamenti',
      one: 'Nessuna media',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Informazioni';

  @override
  String aboutMessage(String version) {
    return 'App Tuner\nVersione: $version\nLicenza: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Ripristina tutte le impostazioni';

  @override
  String get resetSettingsPrompt =>
      'Vuoi davvero ripristinare tutte le impostazioni?';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get autocorrelation => 'autocorrelazione';

  @override
  String get pitchHistory => 'cronologia intonazione';

  @override
  String get spectrum => 'spettro';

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
  String get keepScreenOn => 'Mantieni schermo acceso';

  @override
  String get displayOnLockScreen => 'Mostra su schermata di blocco';

  @override
  String get samples => 'campioni';

  @override
  String get scientificMode => 'Modalità scientifica';

  @override
  String get toleranceInCents => 'Tolleranza';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Esperto';

  @override
  String get basic => 'Base';

  @override
  String get others => 'Altro';

  @override
  String get chromatic => 'Cromatico';

  @override
  String get guitarEadgbe => 'Chitarra 6 corde';

  @override
  String get bassEadg => 'Basso 4 corde';

  @override
  String get bassBeadg => 'Basso 5 corde';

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
  String get notation => 'Notazione';

  @override
  String get notationRegional => 'Regionale';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfeggio';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Internazionale';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Violino';

  @override
  String get abort => 'Annulla';

  @override
  String get instrumentName => 'Nome strumento';

  @override
  String get addNote => 'Aggiungi nota';

  @override
  String get deleteNote => 'Elimina nota';

  @override
  String get latelyDetectedNotes => 'Toni rilevati di recente';

  @override
  String get done => 'Fatto';

  @override
  String get editInstrument => 'Modifica strumento';

  @override
  String get predefinedItems => 'Predefinito';

  @override
  String get customItem => 'Personalizzato';

  @override
  String fileEmpty(String filename) {
    return 'Il file è vuoto: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Il file non è valido: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi eliminati',
      one: '$count elemento eliminato',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Annulla';

  @override
  String get pickIcon => 'Scegli icona';

  @override
  String copyExtension(String name) {
    return '$name (copia)';
  }

  @override
  String get failedToArchiveItems =>
      'Scrittura degli elementi su file non riuscita';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scrittura di $count elementi in \"$filename\".',
      one: 'Scrittura di $count elemento in \"$filename\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Non ci sono elementi da salvare.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caricamento di $count strumenti',
      one: 'Caricamento di $count strumento',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caricamento di $count temperamenti',
      one: 'Caricamento di $count temperamento',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caricamento di $count accordature estese',
      one: 'Caricamento di $count accordatura estesa',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Sostituisci elenco corrente';

  @override
  String get prependCurrentList => 'Anteponi all\'elenco corrente';

  @override
  String get appendCurrentList => 'Accoda all\'elenco corrente';

  @override
  String get share => 'Condividi elementi';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Condivisione di $count elementi',
      one: 'Condivisione di $count elemento',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Carica da file';

  @override
  String get saveToDisk => 'Salva su file';

  @override
  String get preferFlat => 'Preferisci ♭ a ♯';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Violoncello';

  @override
  String get doubleBassEadg => 'Contrabbasso';

  @override
  String get equalTemperament12 => 'Temperamento equabile';

  @override
  String equalTemperamentX(int divisions) {
    return 'Temperamento equabile $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note per ottava',
      one: '$count nota per ottava',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Accordatura pitagorica';

  @override
  String get pythagoreanTuningAbbr => 'Pitagorica';

  @override
  String get pureTuning => 'Intonazione giusta';

  @override
  String get pureTuningDesc => 'Scala asimmetrica a limite 5';

  @override
  String get pureTuningAbbr => 'Giusta';

  @override
  String get quarterCommaMeanTone => 'Mesotonico a ¼ di comma';

  @override
  String get quarterCommaMeanToneDesc => 'Terze maggiori pure';

  @override
  String get quarterCommaMeanToneAbbr => 'Mesotonico ¼ comma';

  @override
  String get thirdCommaMeanTone => 'Mesotonico a ⅓ di comma';

  @override
  String get thirdCommaMeanToneDesc => 'Terze minori pure';

  @override
  String get thirdCommaMeanToneAbbr => 'Mesotonico ⅓ comma';

  @override
  String get fifthCommaMeanTone => 'Mesotonico a ⅕ di comma';

  @override
  String get fifthCommaMeanToneDesc => 'Semitoni diatonici puri';

  @override
  String get fifthCommaMeanToneAbbr => 'Mesotonico ⅕ comma';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divisioni a ¼ di comma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Divisioni a ⅓ di comma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Altre divisioni a ¼ di comma';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Settenario';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Un comma sintonico';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Divisioni a ½ comma sintonico';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Divisioni a ¼ di comma sintonico';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Per un villaggio, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Per una piccola città, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Per una grande città, 1732';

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
  String get referenceFrequency => 'Frequenza di riferimento';

  @override
  String get referenceNote => 'Nota di riferimento';

  @override
  String get frequency => 'Frequenza';

  @override
  String get temperament => 'Temperamento';

  @override
  String get rootNote => 'Nota fondamentale';

  @override
  String get testTuning => 'Prova accordatura';

  @override
  String get details => 'Dettagli';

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
      'pC: Comma pitagorico, 531441⁄524288\nsC: Comma sintonico, 81⁄80\nsch: Schisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Circolo delle quinte';

  @override
  String get setDefault => 'Ripristina predefinito';

  @override
  String get acknowledged => 'OK';

  @override
  String get blackNightMode => 'Sfondo nero in modalità scura';

  @override
  String get systemColorAccents => 'Colori d\'accento di sistema';

  @override
  String get incorrectTemperament => 'Temperamento incompatibile!';

  @override
  String get keySignatureSharp =>
      'Armatura: un diesis in più o un bemolle in meno';

  @override
  String get keySignatureFlat =>
      'Armatura: un bemolle in più o un diesis in meno';

  @override
  String get staffClef => 'Chiave';

  @override
  String get staffTargetShort => 'Obiettivo';

  @override
  String get staffCurrentShort => 'Attuale';

  @override
  String get staffDeviationShort => 'Scostamento';

  @override
  String get staffClefGrand => 'Pianoforte (violino e basso)';

  @override
  String get staffClefTreble => 'Chiave di violino';

  @override
  String get staffClefTenor => 'Tenore (violino ottavata)';

  @override
  String get staffClefBass => 'Chiave di basso';

  @override
  String get chromaticAsStaff => 'Accordatore cromatico su pentagramma';

  @override
  String get chromaticAsStaffSummary =>
      'Mostra la nota obiettivo sul pentagramma invece dell\'elenco';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Il nuovo temperamento richiede l\'adattamento della nota di riferimento!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Cattura';

  @override
  String captureDuration(int seconds) {
    return 'Durata cattura: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Disattiva cattura';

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
  String get notationCarnatic => 'Carnatica';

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
  String get notationHindustani => 'Indostana';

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
  String get notationByzantine => 'Bizantina';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Mesotonico ¼ comma esteso';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Terze maggiori pure, 15 note';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Mesotonico ¼ comma esteso';

  @override
  String get sensitivity => 'Sensibilità';

  @override
  String get deleteItems => 'Elimina elementi';

  @override
  String get databaseEmptyShare => 'Non ci sono elementi da condividere.';

  @override
  String get audioRecordPermissionRationale =>
      'Concedi l\'accesso al microfono per iniziare ad accordare.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Registrazione audio non supportata con queste impostazioni (errore $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Impossibile accedere al microfono. Un\'altra app potrebbe usarlo.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Registrazione dal microfono non riuscita (errore $error). Un\'altra app potrebbe usarlo.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Scrittura file WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Scrittura file WAV non riuscita.';

  @override
  String get instruments => 'Strumenti';

  @override
  String get edit => 'Modifica';

  @override
  String get copy => 'Copia';

  @override
  String get delete => 'Elimina';

  @override
  String get temperaments => 'Temperamenti';

  @override
  String get save => 'Salva';

  @override
  String get temperamentEditor => 'Modifica temperamento';

  @override
  String get noteNumber => 'Numero di note';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Scostamento ottava';

  @override
  String get ratio => 'rapporto';

  @override
  String get temperamentName => 'Nome temperamento';

  @override
  String get temperamentAbbreviation => 'Abbreviazione';

  @override
  String get temperamentDescription => 'Descrizione';

  @override
  String get decreasingValueError =>
      'Il valore deve essere maggiore del precedente.';

  @override
  String get missingNoteName => 'Nome della nota mancante.';

  @override
  String get missingValue => 'Valore in cent o rapporto mancante.';

  @override
  String get duplicateNoteName => 'Nome della nota duplicato.';

  @override
  String get invalidValue => 'Valore non valido.';

  @override
  String maximumValueExceeded(int max) {
    return 'Valore massimo di $max superato.';
  }

  @override
  String get edoTemperaments => 'Temperamenti equabili';

  @override
  String get otherTemperaments => 'Altri temperamenti';

  @override
  String get customTemperaments => 'Temperamenti personalizzati';

  @override
  String get searchTemperamentsHint =>
      'Cerca temperamenti (es. 19-EDO, Giusta)...';

  @override
  String get notationVietnamese => 'Vietnamita';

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
  String get useDefault => 'Usa predefinito';

  @override
  String get detectFrequency => 'Rileva frequenza';

  @override
  String get stretch => 'Estensione';

  @override
  String get stretchTuning => 'Accordatura estesa';

  @override
  String get noStretchTuning => 'Nessuna accordatura estesa';

  @override
  String get stretchTuningOff => 'L\'accordatura estesa è disattivata.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Dati Railsback (media)';

  @override
  String get name => 'Nome';

  @override
  String get description => 'Descrizione';

  @override
  String get stretchTuningEditor => 'Modifica accordatura estesa';

  @override
  String get stretchTuningInfo => 'Info accordatura estesa';

  @override
  String get stretchedFrequency => 'Frequenza estesa';

  @override
  String get inputIsNoNumber => 'L\'inserimento non è un numero valido.';

  @override
  String get valueMustBeLargerZero => 'Il valore deve essere maggiore di zero.';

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
    return 'Le frequenze estese devono essere strettamente crescenti (precedente: $prev Hz, attuale: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Scientifica';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numerata';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Rappresentazione ottava';

  @override
  String get language => 'Lingua';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Predefinito di sistema';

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
  String get advancedAcousticDsp => 'DSP acustico avanzato';

  @override
  String get pitchAlgorithm => 'Algoritmo di rilevamento tono';

  @override
  String get pitchAlgorithmSummary =>
      'Scegli l\'algoritmo di tracciamento (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorrelazione + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algoritmo base con autocorrelazione nel tempo e vocoder di fase FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpolazione FFT complessa a 3 bin per evitare salti di fase sulle note acute.';

  @override
  String get pitchAlgoMpm => 'MPM (Metodo di McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Funzione NSDF con selezione del primo picco per eliminare errori d\'ottava.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Abbinamento armonico bidirezionale con compensazione di inarmonicità.';

  @override
  String get pitchAlgoPyin => 'pYIN (Tracciamento probabilistico continuo)';

  @override
  String get pitchAlgoPyinDescription =>
      'Tracciamento probabilistico multi-candidato con smussamento temporale.';

  @override
  String get octaveJumpGate => 'Gate anti-salto d\'ottava all\'attacco';

  @override
  String get octaveJumpGateSummary =>
      'Sopprime i salti transitori d\'ottava durante l\'attacco.';

  @override
  String get medianFilter => 'Filtro mediano anti-jitter';

  @override
  String get medianFilterSummary =>
      'Applica un filtro mediano a 3 campioni prima della media mobile.';

  @override
  String get acousticWeighting => 'Ponderazione acustica';

  @override
  String get acousticWeightingSummary =>
      'Applica la curva A per attenuare ronzii a 50/60 Hz e rumori ambientali.';

  @override
  String get acousticWeightingNone => 'Piatta (Nessuna ponderazione)';

  @override
  String get acousticWeightingNoneDescription =>
      'Risposta in frequenza lineare senza filtri.';

  @override
  String get acousticWeightingA => 'Ponderazione A (Udito umano)';

  @override
  String get acousticWeightingADescription =>
      'Curva IEC 61672 A; attenua fortemente ronzii gravi (Consigliata).';

  @override
  String get acousticWeightingC => 'Ponderazione C (Alto volume)';

  @override
  String get acousticWeightingCDescription =>
      'Curva di ponderazione C standard per alti livelli di pressione sonora.';

  @override
  String get instrumentTuner => 'Accordatore strumento';

  @override
  String get scientificTuner => 'Accordatore scientifico';

  @override
  String get selectInstrument => 'Seleziona strumento';

  @override
  String get referencePitchDialogTitle => 'Frequenza di riferimento La4 (Hz)';

  @override
  String get unlock => 'Sblocca';

  @override
  String get retry => 'Riprova';

  @override
  String get dismiss => 'Chiudi';

  @override
  String get resetTo440hz => 'Ripristina 440 Hz';

  @override
  String get exportWav => 'Esporta WAV';

  @override
  String recordingExported(String filename) {
    return 'Registrazione esportata: $filename';
  }

  @override
  String get noRecordingData => 'Nessun dato audio da esportare';

  @override
  String exportFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get restoreAutoDetection => 'Ripristina rilevamento auto';

  @override
  String lockedString(String note) {
    return 'Corda bloccata: $note';
  }

  @override
  String get italian => 'Italiano';

  @override
  String get russian => 'Russo';

  @override
  String get japanese => 'Giapponese';

  @override
  String get portuguese => 'Portoghese';

  @override
  String get czech => 'Ceco';

  @override
  String get swedish => 'Svedese';

  @override
  String get spanish => 'Spagnolo';

  @override
  String get vietnamese => 'Vietnamita';

  @override
  String get keepScreenOnDesc =>
      'Impedisce lo spegnimento dello schermo durante l\'accordatura';

  @override
  String get toleranceDesc => 'Soglia per l\'indicatore verde di precisione';

  @override
  String get preferFlatDesc =>
      'Mostra alterazioni come bemolli (♭) anziché diesis';

  @override
  String get chromaticAsStaffDesc =>
      'Mostra il pentagramma in modalità cromatica';

  @override
  String get sensitivityDesc =>
      'Soglia di guadagno in ingresso per il rilevamento';

  @override
  String get octaveJumpGateDesc =>
      'Elimina i raddoppi armonici transitori all\'attacco';

  @override
  String get medianFilterDesc => 'Filtra picchi anomali di singoli fotogrammi';

  @override
  String get scientificModeDesc =>
      'Abilita spettro FFT e viste di autocorrelazione';

  @override
  String get numMovingAverageDesc =>
      'Campioni per il buffer di smussamento a media mobile';

  @override
  String get windowSizeDesc => 'Lunghezza del buffer di analisi in campioni';

  @override
  String get pitchSearchFloor => 'Limite inferiore di ricerca';

  @override
  String get overlapDesc =>
      'Sovrapposizione tra finestre di analisi consecutive';

  @override
  String get pitchHistoryDurationDesc =>
      'Finestra temporale mostrata sul grafico della cronologia';

  @override
  String get jumpToNewPitchDirect => 'Salta subito alla nuova altezza';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Dopo $count risultati concordi';
  }

  @override
  String get audioCaptureDesc =>
      'Capacità buffer WAV (0 s disattiva esportazione)';

  @override
  String get audioCaptureDisabled => 'Disattivato';

  @override
  String get displayOnLockScreenDesc =>
      'Consente l\'uso dell\'accordatore su schermo bloccato';

  @override
  String get resetAllSettingsDesc =>
      'Ripristina i parametri predefiniti di fabbrica';

  @override
  String get aboutTunerDesc => 'Versione e specifiche architetturali';

  @override
  String get resetSettingsConfirmTitle => 'Ripristina impostazioni';

  @override
  String get resetSettingsConfirmMessage =>
      'Ripristinare tutte le impostazioni ai valori predefiniti? L\'operazione non può essere annullata.';

  @override
  String get algorithmMpmDesc =>
      'Alta precisione e robusta soppressione dei salti d\'ottava.';

  @override
  String get algorithmTwmDesc =>
      'Abbinamento spettrale armonico per armonici complessi.';

  @override
  String get algorithmClassicDesc =>
      'Autocorrelazione FFT con interpolazione parabolica.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolazione phase vocoder complessa a 3 bin.';

  @override
  String get algorithmPyinDesc =>
      'Tracciamento probabilistico Viterbi su più frame.';

  @override
  String get weightingNone => 'Nessuna (Piatta)';

  @override
  String get weightingNoneDesc => 'Spettro lineare grezzo non ponderato.';

  @override
  String get windowingTophatDesc =>
      'Nessuna attenuazione di finestra (massima risoluzione).';

  @override
  String get windowingHammingDesc =>
      'Attenuazione moderata dei lobi laterali (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Finestra cos² fluida con forte decadimento laterale.';

  @override
  String get pureBlackOled => 'Nero puro (OLED)';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirm => 'Conferma';

  @override
  String get actions => 'Azioni';

  @override
  String get searchStretchTuningsHint => 'Cerca accordature estese...';

  @override
  String get deleteStretchTuning => 'Elimina accordatura estesa';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get newStretchTuning => 'Nuova accordatura estesa';

  @override
  String get noStretchPointsDefined =>
      'Nessun punto definito.\nTocca + per aggiungerne uno.';

  @override
  String get editStretchPoint => 'Modifica punto';

  @override
  String get addStretchPoint => 'Aggiungi punto';

  @override
  String get frequencyHz => 'Frequenza (Hz)';

  @override
  String get stretchCents => 'Estensione (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Deve essere > precedente';

  @override
  String get createNewStretchTuning => 'Crea accordatura estesa';

  @override
  String get predefinedSection => 'PREDEFINITI';

  @override
  String get customSection => 'PERSONALIZZATI';

  @override
  String get searchInstruments => 'Cerca strumenti...';

  @override
  String get customInstruments => 'Strumenti personalizzati';

  @override
  String get predefinedInstruments => 'Strumenti predefiniti';

  @override
  String get newInstrument => 'Nuovo strumento';

  @override
  String get deleteInstrument => 'Elimina strumento';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get instrumentNameEmpty =>
      'Il nome dello strumento non può essere vuoto';

  @override
  String get addString => 'Aggiungi corda';

  @override
  String get deleteString => 'Elimina corda';

  @override
  String get selectIcon => 'Scegli icona';

  @override
  String get duplicate => 'Duplica';

  @override
  String get guitarDropD => 'Chitarra 6 corde (Drop D)';

  @override
  String get guitarDadgad => 'Chitarra 6 corde (DADGAD)';

  @override
  String get guitarOpenD => 'Chitarra 6 corde (Open D)';

  @override
  String get guitarOpenG => 'Chitarra 6 corde (Open G)';

  @override
  String get banjo => 'Banjo 5 corde';

  @override
  String get mandolin => 'Mandolino';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'Interfaccia e aspetto';

  @override
  String get waveformStrokeWidth => 'Spessore linea forma d\'onda';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Spessore del tratto del grafico: $width px';
  }

  @override
  String get aboutApp => 'Informazioni';

  @override
  String get aboutAppSummary =>
      'Versione, codice sorgente, licenza e note di terze parti';

  @override
  String get appDescription =>
      'Accordatore cromatico multipiattaforma ad alta precisione con algoritmi DSP acustici e temperamenti storici.';

  @override
  String get version => 'Versione';

  @override
  String get sourceCode => 'Repository codice sorgente';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licenza';

  @override
  String get licenseGpl => 'Licenza Pubblica Generica GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Licenza Pubblica Generica GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Licenze di terze parti';

  @override
  String get thirdPartyLicensesSummary =>
      'Licenze software open source e note sul copyright';

  @override
  String get viewDetails => 'Vedi dettagli';

  @override
  String get notationSettings => 'Sistema di notazione';

  @override
  String get notationSettingsSummary =>
      'Convenzioni dei nomi delle note e stili d\'ottava';

  @override
  String get octaveNotation => 'Notazione ottava';

  @override
  String get notationStandard => 'Standard (Regionale)';

  @override
  String get notationStandardDesc =>
      'Nomi regionali (C, D, E, F, G, A, B/H in base alla lingua)';

  @override
  String get notationInternationalDesc =>
      'Nomi latini internazionali con B (mai H)';

  @override
  String get notationSolfegeDesc =>
      'Sillabe a Do fisso (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Notazione carnatica classica Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Notazione indostana classica Swara con varianti Komal e Tivra';

  @override
  String get notationByzantineDesc =>
      'Nomi liturgici bizantini tradizionali (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Nomi tradizionali vietnamiti ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Scientifica (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Notazione scientifica acustica con indice d\'ottava intero';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Notazione classica di Helmholtz con apici e pedici';

  @override
  String get mpmParams => 'Parametri algoritmo MPM';

  @override
  String get mpmCutoffClarity => 'Soglia di chiarezza';

  @override
  String get mpmCutoffClaritySummary =>
      'Soglia della differenza quadratica normalizzata per la periodicità';

  @override
  String get mpmPeakThresholdRatio => 'Rapporto soglia di picco';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Frazione del picco massimo per accettare i sub-armonici';

  @override
  String get twmParams => 'Parametri algoritmo TWM';

  @override
  String get twmMaxHarmonics => 'Armoniche max valutate';

  @override
  String get twmMaxHarmonicsSummary =>
      'Numero di picchi armonici confrontati con la fondamentale';

  @override
  String get twmInharmonicity => 'Inarmonicità della corda (B)';

  @override
  String get twmInharmonicitySummary =>
      'Coefficiente di dispersione per pianoforti acustici e clavicembali';

  @override
  String get twmMaxMismatchError => 'Soglia massima errore di disallineamento';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Soglia di scarto per pattern spettrali non corrispondenti';

  @override
  String get staffDisplaySettings => 'Opzioni visualizzazione pentagramma';

  @override
  String get showStaffTargetNote => 'Mostra nota obiettivo sul pentagramma';

  @override
  String get showStaffTargetNoteSummary =>
      'Visualizza la nota di riferimento sul pentagramma classico';

  @override
  String get showStaffCurrentNote =>
      'Mostra intonazione attuale sul pentagramma';

  @override
  String get showStaffCurrentNoteSummary =>
      'Visualizza l\'altezza rilevata in tempo reale sul pentagramma';

  @override
  String get information => 'Informazioni';

  @override
  String get importAndAnalyzeAudio => 'Importa e analizza audio';

  @override
  String get importAudioTitle => 'Importa audio per analisi';

  @override
  String get selectAudioSourcePrompt =>
      'Seleziona una sorgente audio da analizzare offline:';

  @override
  String get chooseAudioFileTitle => 'Scegli file audio dal dispositivo...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Decodifica e analisi audio in corso...';

  @override
  String get audioDecodingNoticeTitle => 'Avviso decodifica audio';

  @override
  String failedToLoadAudio(String error) {
    return 'Caricamento audio non riuscito: $error\n\nFormati supportati: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Istantanea WAV salvata: $target ($bytes byte)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Nessun audio acquisito disponibile per l\'esportazione';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Salvataggio istantanea WAV non riuscito: $error';
  }

  @override
  String get audioPitchAnalysis => 'Analisi intonazione audio';

  @override
  String get reanalyzeAudio => 'Rianalizza audio';

  @override
  String get analyze => 'Analizza';

  @override
  String get changeAlgorithmWeighting => 'Cambia algoritmo / ponderazione';

  @override
  String get openAnotherAudioFile => 'Apri un altro file audio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Rianalisi audio non riuscita: $error';
  }

  @override
  String get playAction => 'Riproduci';

  @override
  String get pauseAction => 'Pausa';

  @override
  String get muteAction => 'Muto';

  @override
  String get unmuteAction => 'Riattiva audio';

  @override
  String framesCount(int count) {
    return '$count frame';
  }

  @override
  String samplesCount(int count) {
    return '$count campioni';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Scala: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner =>
      'Accordatore acustico ad alta precisione';

  @override
  String get scaleIntervals => 'Intervalli della scala';

  @override
  String get noteColumn => 'Nota';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Rapporto';

  @override
  String get centsOffsetColumn => 'Scostamento (cent)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervalli dei gradi (Cent)';

  @override
  String get harmonicFrequencyRatios => 'Rapporti di frequenza armonici';

  @override
  String get commaLegend =>
      'PC = Comma pitagorico (531441/524288), SC = Comma sintonico (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Fondamentale: $root';
  }

  @override
  String get fifthColumn => 'Quinta';

  @override
  String get modificationColumn => 'Modifica';

  @override
  String get offsetColumn => 'Scostamento';

  @override
  String fifthIndex(int index) {
    return 'Quinta $index';
  }

  @override
  String get closingGap => 'Divario di chiusura';

  @override
  String get closingFifthFC => 'F – C (chiusura)';

  @override
  String get importScl => 'Importa .scl';

  @override
  String get exportScl => 'Esporta .scl';

  @override
  String get exportSclTitle => 'Esporta Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nuovo temperamento personalizzato';

  @override
  String get invalidSclFile => 'File Scala (.scl) non valido.';

  @override
  String failedToImportScl(String error) {
    return 'Importazione .scl non riuscita: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Esportazione .scl non riuscita: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Eliminare il temperamento personalizzato \"$name\"?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count gradi per ottava';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Deve essere > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Modifica nome nota #$index';
  }

  @override
  String get noteNameLabel => 'Nome nota';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Inserisci il numero di gradi per ottava ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Inserisci un numero';

  @override
  String get invalidInteger => 'Intero non valido';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Deve essere tra $min e $max';
  }

  @override
  String get invalidStretchTuningFile =>
      'File di accordatura estesa non valido.';

  @override
  String importedStretchName(int index) {
    return 'Accordatura estesa importata $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Importazione accordature estese non riuscita: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Esportazione accordature estese non riuscita: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Esporta accordature estese personalizzate';

  @override
  String get importStretchTunings => 'Importa accordature estese';

  @override
  String get frequencyRequired => 'La frequenza è obbligatoria';

  @override
  String get mustBePositiveNumber => 'Deve essere un numero positivo';

  @override
  String get mustBeMax50000Hz => 'Deve essere <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frequenza già presente';

  @override
  String get stretchRequired => 'L\'estensione è obbligatoria';

  @override
  String get mustBeValidNumber => 'Deve essere un numero valido';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Deve essere tra -1200 e +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Ottava $octave';
  }

  @override
  String get standardPresets => 'Preimpostazioni standard';

  @override
  String get preset440Concert => '440 Hz (Concerto)';

  @override
  String get preset442Symphony => '442 Hz (Sinfonica)';

  @override
  String get preset415Baroque => '415 Hz (Barocco)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Formato numerico non valido';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'La frequenza deve essere maggiore di zero';

  @override
  String get invalidInstrumentFile => 'File strumento non valido.';

  @override
  String failedToImportInstruments(String error) {
    return 'Importazione strumenti non riuscita: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Esportazione strumenti non riuscita: $error';
  }

  @override
  String get exportCustomInstruments => 'Esporta strumenti personalizzati';

  @override
  String get importInstruments => 'Importa strumenti';

  @override
  String get allSemitonesChromatic => 'Tutti i semitoni (Cromatico)';

  @override
  String get customInstrumentDefaultName => 'Strumento personalizzato';

  @override
  String stringsPreviewCount(int count) {
    return 'Anteprima corde ($count corde)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Intonazione corda $index: $note';
  }

  @override
  String get accidentalLabel => 'Alterazione: ';

  @override
  String get naturalAccidental => 'Bequadro (♮)';

  @override
  String get sharpAccidental => 'Diesis (♯)';

  @override
  String get flatAccidental => 'Bemolle (♭)';

  @override
  String get octaveLabel => 'Ottava: ';

  @override
  String get selectClef => 'Seleziona chiave';

  @override
  String get microphoneSilentMuted =>
      'Ingresso microfono silenzioso (controlla l\'interruttore muto).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Permesso microfono negato in modo permanente. Apri Impostazioni.';

  @override
  String get temperamentEditorTitle => 'Editor temperamenti';

  @override
  String get numberOfNotesTitle => 'Numero di note';

  @override
  String get deleteLabel => 'Elimina';

  @override
  String get editLabel => 'Modifica';

  @override
  String get oscilloscope => 'Oscilloscopio';

  @override
  String get shareFile => 'Condividi';

  @override
  String failedToShare(String error) {
    return 'Condivisione non riuscita: $error';
  }

  @override
  String get showQuickSettingsBar => 'Mostra barra inferiore';

  @override
  String get showQuickSettingsBarDesc =>
      'Mostra in basso le scorciatoie per diapason, temperamento, alterazioni e accordatura estesa';

  @override
  String get scientificSections => 'Sezioni dell’accordatore scientifico';

  @override
  String get scientificSectionsDesc =>
      'Attiva o riordina i pannelli nell’accordatore scientifico';

  @override
  String get scientificSectionSpectrum => 'Spettro di frequenza (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrelazione / Oscilloscopio';

  @override
  String get scientificSectionPitchHistory => 'Cronologia dell’altezza';

  @override
  String get scientificSectionNoteStaff => 'Pentagramma';

  @override
  String get microphoneAccessTitle => 'Accesso al microfono';

  @override
  String get insufficientAudioForPitch =>
      'Campioni audio insufficienti per l’analisi dell’altezza.';

  @override
  String get playbackUnavailable =>
      'La riproduzione audio non è disponibile. Puoi comunque esaminare l’analisi.';

  @override
  String get scrollStringsToCenter => 'Centra le corde';

  @override
  String get scrollToNextMatchingString =>
      'Vai alla corda corrispondente successiva';

  @override
  String get pitchHistoryNoteSpacing => 'Spaziatura grafico altezza';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Regola la spaziatura verticale tra le note nel grafico dell\'altezza';

  @override
  String get pitchHistoryExponentialScale =>
      'Scala di altezza reale (esponenziale)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Usa asse di frequenza lineare per una spaziatura esponenziale';

  @override
  String get metroAppName => 'Metronomo';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Unità di tempo';

  @override
  String get metroSixteenth => 'Semicroma';

  @override
  String get metroEighth => 'Croma';

  @override
  String get metroQuarter => 'Semiminima';

  @override
  String get metroBeatsPerMinute => 'Battiti al minuto';

  @override
  String get metroSound => 'Suono';

  @override
  String get metroNoteValue => 'Valore della nota';

  @override
  String get metroRhythm => 'Ritmo';

  @override
  String get metroSpeedIncrement => 'Incremento del tempo';

  @override
  String get metroSpeedLimits => 'Limiti di tempo';

  @override
  String get metroMinimumSpeed => 'Tempo minimo';

  @override
  String get metroMaximumSpeed => 'Tempo massimo';

  @override
  String get metroSpeedChangingSensitivity => 'Sensibilità del cambio di tempo';

  @override
  String get metroTapIn => 'Batti il tempo';

  @override
  String get metroAlternate => 'Alternanza';

  @override
  String get metroBounce => 'Rimbalzo';

  @override
  String get metroBlink => 'Lampeggio';

  @override
  String get metroTickVisualization => 'Visualizzazione dei battiti';

  @override
  String get metroMinimize => 'Riduci';

  @override
  String get metroMaximize => 'Espandi';

  @override
  String get metroOff => 'Disattivata';

  @override
  String metroLineN(int count) {
    return 'Riga $count';
  }

  @override
  String get metroAddNoteline => 'Aggiungi riga';

  @override
  String metroNSelected(int count) {
    return 'Selezione di $count note';
  }

  @override
  String get metroReset => 'Ripristina';

  @override
  String get metroVolume => 'Volume';

  @override
  String metroPercent(int percent) {
    return '$percent%';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Volume, $percent%';
  }

  @override
  String get metroMoveLeft => 'Sposta a sinistra';

  @override
  String get metroMoveRight => 'Sposta a destra';

  @override
  String get metroMoveDown => 'Sposta in basso';

  @override
  String get metroMoveUp => 'Sposta in alto';

  @override
  String get metroBaseDrum => 'Grancassa';

  @override
  String get metroSnare => 'Rullante';

  @override
  String get metroSticks => 'Bacchette';

  @override
  String get metroWoodblock => 'Blocco di legno';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Charleston';

  @override
  String get metroNoteRest => 'Pausa';

  @override
  String get metroPlaybackError => 'Impossibile avviare il metronomo. Riprova.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passi per cm',
      one: '$count passo per cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Seleziona o deseleziona la riga';

  @override
  String get metroSaveError =>
      'Impossibile salvare le impostazioni del metronomo.';

  @override
  String get metroTuning => 'Accordatura';

  @override
  String get metroAddEffect => 'Aggiungi effetto';

  @override
  String get metroRandomMute => 'Silenziamento casuale';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Silenziamento casuale, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probabilità di silenziamento del $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Note sempre silenziate';

  @override
  String get metroNoNotesMuted => 'Note mai silenziate';

  @override
  String get metroStartAtNthCycle => 'Ciclo iniziale';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Inizia dal ciclo $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Il valore deve essere maggiore di zero.';

  @override
  String get metroModifyBpm => 'Modifica tempo';

  @override
  String get metroChangeBy => 'Variazione';

  @override
  String get metroEvery => 'Ogni';

  @override
  String get metroCycles => 'cicli';

  @override
  String get metroStopAt => 'Ferma a';

  @override
  String get metroStopPlaybackAtLimit => 'Ferma la riproduzione al limite';

  @override
  String get metroPlaybackStopsAtLimit => 'La riproduzione si ferma al limite';

  @override
  String get metroLimitReached => 'Limite raggiunto';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Ferma a $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm ogni $count cicli',
      one: '$delta bpm ogni ciclo',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'La variazione ($delta bpm) non è un multiplo del passo impostato ($step bpm). Il tempo verrà arrotondato.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Il limite ($limit bpm) non rientra nell’intervallo impostato ($minimum–$maximum bpm) e non può essere raggiunto.';
  }

  @override
  String get metroStopPlayback => 'Ferma la riproduzione';

  @override
  String get metroCyclesUntilStop => 'Cicli prima dell’arresto';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Cicli prima dell’arresto: $count';
  }

  @override
  String get metroTapAutoStart => 'Avvio automatico';

  @override
  String get metroPlayAfterTaps => 'Numero di tocchi per iniziare';

  @override
  String metroTapCount(int count) {
    return 'Batti il tempo ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Avvia dopo $count tocchi',
      one: 'Avvia dopo 1 tocco',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Continua per una maggiore precisione ($count)';
  }

  @override
  String get metroStopwatch => 'Cronometro';

  @override
  String get metroTakeTime => 'Misura il tempo';

  @override
  String get metroCountBars => 'Conta battute';

  @override
  String get metroCountBeats => 'Conta battiti';

  @override
  String metroTimeInterval(String seconds) {
    return 'Intervallo di tempo: $seconds s';
  }

  @override
  String get metroSecondsWord => 'secondi';

  @override
  String get metroBars => 'battute';

  @override
  String get metroBeats => 'battiti';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scena';

  @override
  String get metroScenes => 'Scene';

  @override
  String get metroSceneName => 'Nome della scena';

  @override
  String get metroSaveScene => 'Salva scena';

  @override
  String get metroSaveAs => 'Salva con nome…';

  @override
  String get metroEditScene => 'Modifica scena';

  @override
  String get metroCopyScene => 'Copia scena';

  @override
  String get metroNewScene => 'Nuova';

  @override
  String get metroNoScenes => 'Nessuna scena salvata.';

  @override
  String get metroCompactView => 'Vista compatta';

  @override
  String get metroDetailedView => 'Vista dettagliata';

  @override
  String get metroFollowTheme => 'Segui il tema principale';

  @override
  String get metroPreviousScene => 'Scena precedente';

  @override
  String get metroNextScene => 'Scena successiva';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scene caricate.',
      one: '1 scena caricata.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Condividi elementi';

  @override
  String get metroExportScenes => 'Salva su file';

  @override
  String get metroImportScenes => 'Carica da file';

  @override
  String get metroNoScenesToSave => 'Non ci sono elementi da salvare.';

  @override
  String get metroNoScenesToShare => 'Non ci sono elementi da condividere.';

  @override
  String get metroSceneWriteFailed =>
      'Scrittura degli elementi su file non riuscita';

  @override
  String get metroSounds => 'Suoni';

  @override
  String get metroPercussion => 'Percussioni';

  @override
  String get metroSineWaves => 'Onde sinusoidali';

  @override
  String get metroSoundEditor => 'Editor dei suoni';

  @override
  String get metroChooseSound => 'Scegli suono';

  @override
  String get metroOpenFile => 'Apri file';

  @override
  String get metroBuiltInSound => 'Scegli un suono integrato';

  @override
  String get metroBankName => 'Nome del banco di suoni';

  @override
  String get metroCopyNoun => 'Copia';

  @override
  String get metroSine => 'Sinusoide';

  @override
  String get metroDuration => 'Durata';

  @override
  String get metroSoundLoading => 'Caricamento…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Accorciato a $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importati $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Caricamento del file non riuscito.';

  @override
  String get metroVibrationDuration => 'Durata vibrazione';

  @override
  String get metroAudition => 'Ascolta suono';

  @override
  String get metroCreateBank => 'Crea banco di suoni';

  @override
  String get metroVisualization => 'Visualizzazione';

  @override
  String get metroDelayVisualEffects => 'Ritardo degli effetti visivi';

  @override
  String get metroSpeedSelection => 'Selezione del tempo';

  @override
  String get metroVibration => 'Vibrazione';

  @override
  String get metroVibratingNotes => 'Vibrazione sulle note';

  @override
  String get metroVibrationStrength => 'Intensità della vibrazione';

  @override
  String get metroVibrationDelay => 'Ritardo della vibrazione';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Frequenza di campionamento';

  @override
  String get metroQueue => 'Buffer audio';

  @override
  String get metroTranslations => 'Traduzioni';

  @override
  String get metroAudioApi => 'API audio';
}
