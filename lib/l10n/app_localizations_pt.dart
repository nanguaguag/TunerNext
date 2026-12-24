// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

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
  String get windowingFunction => 'Função janela';

  @override
  String get windowHamming => 'Janela de Hamming';

  @override
  String get windowHann => 'Janela de Hann';

  @override
  String get noWindow => 'Sem função janela';

  @override
  String get appearance => 'Tema';

  @override
  String get darkAppearance => 'Aparência escura';

  @override
  String get lightAppearance => 'Aparência clara';

  @override
  String get systemAppearance => 'A aparência segue o sistema';

  @override
  String get darkAppearanceShort => 'Escuro';

  @override
  String get lightAppearanceShort => 'Claro';

  @override
  String get systemAppearanceShort => 'Padrão do sistema';

  @override
  String get settings => 'Configurações';

  @override
  String get overlap => 'Sobreposição da janela';

  @override
  String get windowSize => 'Tamanho da janela';

  @override
  String get minimumFrequency => 'Frequência mínima: ';

  @override
  String get pitchHistoryDuration => 'Duração do histórico de afinação';

  @override
  String get pitchHistoryNumFaultyValues => 'Ir para nova nota';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Após $count resultados semelhantes',
      one: 'Ir diretamente para o novo resultado',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Média móvel';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Média sobre $count resultados',
      one: 'Sem média',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Sobre';

  @override
  String aboutMessage(String version) {
    return 'App Tuner\nVersão: $version\nLicença: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Redefinir todas as configurações';

  @override
  String get resetSettingsPrompt =>
      'Deseja realmente redefinir todas as configurações?';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get autocorrelation => 'autocorrelação';

  @override
  String get pitchHistory => 'histórico de afinação';

  @override
  String get spectrum => 'espectro';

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
  String get keepScreenOn => 'Manter tela ligada';

  @override
  String get displayOnLockScreen => 'Exibir na tela de bloqueio';

  @override
  String get samples => 'amostras';

  @override
  String get scientificMode => 'Modo científico';

  @override
  String get toleranceInCents => 'Tolerância';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Avançado';

  @override
  String get basic => 'Básico';

  @override
  String get others => 'Outros';

  @override
  String get chromatic => 'Cromático';

  @override
  String get guitarEadgbe => 'Violão 6 cordas';

  @override
  String get bassEadg => 'Baixo 4 cordas';

  @override
  String get bassBeadg => 'Baixo 5 cordas';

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
  String get notation => 'Notação';

  @override
  String get notationRegional => 'Regional';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfejo';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Internacional';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Violino';

  @override
  String get abort => 'Abortar';

  @override
  String get instrumentName => 'Nome do instrumento';

  @override
  String get addNote => 'Adicionar nota';

  @override
  String get deleteNote => 'Excluir nota';

  @override
  String get latelyDetectedNotes => 'Notas detectadas recentemente';

  @override
  String get done => 'Concluído';

  @override
  String get editInstrument => 'Editar instrumento';

  @override
  String get predefinedItems => 'Padrão';

  @override
  String get customItem => 'Personalizado';

  @override
  String fileEmpty(String filename) {
    return 'O arquivo está vazio: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'O arquivo é inválido: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens excluídos',
      one: '$count item excluído',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Desfazer';

  @override
  String get pickIcon => 'Escolher ícone';

  @override
  String copyExtension(String name) {
    return '$name (cópia)';
  }

  @override
  String get failedToArchiveItems => 'Falha ao gravar itens no arquivo';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gravando $count itens em \"$filename\".',
      one: 'Gravando $count item em \"$filename\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Não há itens que possam ser salvos.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carregando $count instrumentos',
      one: 'Carregando $count instrumento',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carregando $count temperamentos',
      one: 'Carregando $count temperamento',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Carregando $count afinações estendidas',
      one: 'Carregando $count afinação estendida',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Substituir lista atual';

  @override
  String get prependCurrentList => 'Inserir no início da lista';

  @override
  String get appendCurrentList => 'Anexar ao final da lista';

  @override
  String get share => 'Compartilhar itens';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Compartilhando $count itens',
      one: 'Compartilhando $count item',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Carregar itens de arquivo';

  @override
  String get saveToDisk => 'Salvar itens em arquivo';

  @override
  String get preferFlat => 'Preferir ♭ em vez de ♯';

  @override
  String get violaCgda => 'Viola';

  @override
  String get celloCgda => 'Violoncelo';

  @override
  String get doubleBassEadg => 'Contrabaixo';

  @override
  String get equalTemperament12 => 'Temperamento igual';

  @override
  String equalTemperamentX(int divisions) {
    return 'Temperamento igual $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notas por oitava',
      one: '$count nota por oitava',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Afinação pitagórica';

  @override
  String get pythagoreanTuningAbbr => 'Pitagórica';

  @override
  String get pureTuning => 'Afinação justa';

  @override
  String get pureTuningDesc => 'Escala assimétrica de limite 5';

  @override
  String get pureTuningAbbr => 'Justa';

  @override
  String get quarterCommaMeanTone => 'Mesotônico de ¼ de coma';

  @override
  String get quarterCommaMeanToneDesc => 'Terças maiores puras';

  @override
  String get quarterCommaMeanToneAbbr => 'Mesotônico ¼ coma';

  @override
  String get thirdCommaMeanTone => 'Mesotônico de ⅓ de coma';

  @override
  String get thirdCommaMeanToneDesc => 'Terças menores puras';

  @override
  String get thirdCommaMeanToneAbbr => 'Mesotônico ⅓ coma';

  @override
  String get fifthCommaMeanTone => 'Mesotônico de ⅕ de coma';

  @override
  String get fifthCommaMeanToneDesc => 'Semitons diatônicos puros';

  @override
  String get fifthCommaMeanToneAbbr => 'Mesotônico ⅕ coma';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Divisões de ¼ de coma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Divisões de ⅓ de coma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Outras divisões de ¼ de coma';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Septenário';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Uma coma sintônica';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Divisões de ½ coma sintônica';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Divisões de ¼ de coma sintônica';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Para uma aldeia, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Para uma pequena cidade, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Para uma grande cidade, 1732';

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
  String get referenceFrequency => 'Frequência de referência';

  @override
  String get referenceNote => 'Nota de referência';

  @override
  String get frequency => 'Frequência';

  @override
  String get temperament => 'Temperamento';

  @override
  String get rootNote => 'Nota fundamental';

  @override
  String get testTuning => 'Testar afinação';

  @override
  String get details => 'Detalhes';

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
      'pC: Coma pitagórica, 531441⁄524288\nsC: Coma sintônica, 81⁄80\nsch: Cisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Ciclo das quintas';

  @override
  String get setDefault => 'Redefinir para padrão';

  @override
  String get acknowledged => 'Entendido';

  @override
  String get blackNightMode => 'Fundo preto no modo escuro';

  @override
  String get systemColorAccents => 'Cores de destaque do sistema';

  @override
  String get incorrectTemperament => 'Temperamento incompatível!';

  @override
  String get keySignatureSharp =>
      'Armadura: um sustenido a mais ou um bemol a menos';

  @override
  String get keySignatureFlat =>
      'Armadura: um bemol a mais ou um sustenido a menos';

  @override
  String get staffClef => 'Clave';

  @override
  String get staffTargetShort => 'Alvo';

  @override
  String get staffCurrentShort => 'Atual';

  @override
  String get staffDeviationShort => 'Desvio';

  @override
  String get staffClefGrand => 'Piano (sol e fá)';

  @override
  String get staffClefTreble => 'Clave de sol';

  @override
  String get staffClefTenor => 'Tenor (sol oitavada)';

  @override
  String get staffClefBass => 'Clave de fá';

  @override
  String get chromaticAsStaff => 'Afinador cromático em pauta';

  @override
  String get chromaticAsStaffSummary =>
      'Mostrar a nota alvo na pauta em vez da lista de notas';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Novo temperamento requer ajustar a nota de referência!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Capturar';

  @override
  String captureDuration(int seconds) {
    return 'Duração da captura: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Desativar captura';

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
  String get notationCarnatic => 'Carnática';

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
  String get notationByzantine => 'Bizantina';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Mesotônico ¼ coma estendido';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Terças maiores puras, 15 notas';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Mesotônico ¼ coma estendido';

  @override
  String get sensitivity => 'Sensibilidade';

  @override
  String get deleteItems => 'Excluir itens';

  @override
  String get databaseEmptyShare => 'Não há itens para compartilhar.';

  @override
  String get audioRecordPermissionRationale =>
      'Conceda acesso ao microfone para começar a afinar.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'A gravação de áudio não é compatível com essas configurações (erro $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Não foi possível acessar o microfone. Outro app pode estar usando-o.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Falha ao gravar do microfone (erro $error). Outro app pode estar usando-o.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Gravando arquivo WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Não foi possível gravar o arquivo WAV.';

  @override
  String get instruments => 'Instrumentos';

  @override
  String get edit => 'Editar';

  @override
  String get copy => 'Copiar';

  @override
  String get delete => 'Excluir';

  @override
  String get temperaments => 'Temperamentos';

  @override
  String get save => 'Salvar';

  @override
  String get temperamentEditor => 'Editar temperamento';

  @override
  String get noteNumber => 'Número de notas';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Deslocamento de oitava';

  @override
  String get ratio => 'razão';

  @override
  String get temperamentName => 'Nome do temperamento';

  @override
  String get temperamentAbbreviation => 'Abreviação';

  @override
  String get temperamentDescription => 'Descrição';

  @override
  String get decreasingValueError => 'O valor deve ser maior que o anterior.';

  @override
  String get missingNoteName => 'Nome da nota ausente.';

  @override
  String get missingValue => 'Valor em cents ou razão ausente.';

  @override
  String get duplicateNoteName => 'Nome de nota duplicado.';

  @override
  String get invalidValue => 'Valor inválido.';

  @override
  String maximumValueExceeded(int max) {
    return 'Valor máximo de $max excedido.';
  }

  @override
  String get edoTemperaments => 'Temperamentos iguais';

  @override
  String get otherTemperaments => 'Outros temperamentos';

  @override
  String get customTemperaments => 'Temperamentos personalizados';

  @override
  String get searchTemperamentsHint =>
      'Pesquisar temperamentos (ex. 19-EDO, Justa)...';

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
  String get useDefault => 'Usar padrão';

  @override
  String get detectFrequency => 'Detectar frequência';

  @override
  String get stretch => 'Estiramento';

  @override
  String get stretchTuning => 'Afinação estendida';

  @override
  String get noStretchTuning => 'Sem afinação estendida';

  @override
  String get stretchTuningOff => 'A afinação estendida está desativada.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Dados Railsback (média)';

  @override
  String get name => 'Nome';

  @override
  String get description => 'Descrição';

  @override
  String get stretchTuningEditor => 'Editar afinação estendida';

  @override
  String get stretchTuningInfo => 'Info de afinação estendida';

  @override
  String get stretchedFrequency => 'Frequência estendida';

  @override
  String get inputIsNoNumber => 'A entrada não é um número válido.';

  @override
  String get valueMustBeLargerZero => 'O valor deve ser maior que zero.';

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
    return 'As frequências estendidas devem ser estritamente crescentes (anterior: $prev Hz, atual: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Científica';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz numerada';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Representação de oitava';

  @override
  String get language => 'Idioma';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Padrão do sistema';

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
  String get advancedAcousticDsp => 'DSP acústico avançado';

  @override
  String get pitchAlgorithm => 'Motor de detecção de afinação';

  @override
  String get pitchAlgorithmSummary =>
      'Selecionar algoritmo principal de rastreamento (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autocorrelação + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algoritmo base combinando autocorrelação temporal e vocoder de fase FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Interpolação FFT complexa de 3 bins para evitar saltos de fase em notas agudas.';

  @override
  String get pitchAlgoMpm => 'MPM (Método de McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Função NSDF com seleção de primeiro pico para evitar erros de oitava.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Correspondência harmônica bidirecional com compensação de inarmonicidade.';

  @override
  String get pitchAlgoPyin => 'pYIN (Rastreamento probabilístico contínuo)';

  @override
  String get pitchAlgoPyinDescription =>
      'Rastreamento probabilístico multicandidato com suavização temporal.';

  @override
  String get octaveJumpGate => 'Filtro de salto de oitava no ataque';

  @override
  String get octaveJumpGateSummary =>
      'Suprime saltos transitórios de oitava causados pelo ataque.';

  @override
  String get medianFilter => 'Filtro mediano anti-jitter';

  @override
  String get medianFilterSummary =>
      'Aplica um filtro mediano de 3 pontos antes da média móvel.';

  @override
  String get acousticWeighting => 'Ponderação acústica';

  @override
  String get acousticWeightingSummary =>
      'Aplica curva A para atenuar zumbido de 50/60 Hz e ruído ambiente.';

  @override
  String get acousticWeightingNone => 'Plana (Sem ponderação)';

  @override
  String get acousticWeightingNoneDescription =>
      'Resposta em frequência linear sem filtragem.';

  @override
  String get acousticWeightingA => 'Ponderação A (Audição humana)';

  @override
  String get acousticWeightingADescription =>
      'Curva IEC 61672 A; atenua fortemente zumbidos graves (Recomendado).';

  @override
  String get acousticWeightingC => 'Ponderação C (Alto volume)';

  @override
  String get acousticWeightingCDescription =>
      'Curva padrão C para altos níveis de pressão sonora.';

  @override
  String get instrumentTuner => 'Afinador de instrumento';

  @override
  String get scientificTuner => 'Afinador científico';

  @override
  String get selectInstrument => 'Selecionar instrumento';

  @override
  String get referencePitchDialogTitle => 'Frequência de referência Lá4 (Hz)';

  @override
  String get unlock => 'Desbloquear';

  @override
  String get retry => 'Tentar novamente';

  @override
  String get dismiss => 'Fechar';

  @override
  String get resetTo440hz => 'Redefinir 440 Hz';

  @override
  String get exportWav => 'Exportar WAV';

  @override
  String recordingExported(String filename) {
    return 'Gravação exportada: $filename';
  }

  @override
  String get noRecordingData => 'Sem dados de gravação para exportar';

  @override
  String exportFailed(String error) {
    return 'Falha ao exportar: $error';
  }

  @override
  String get restoreAutoDetection => 'Restaurar detecção automática';

  @override
  String lockedString(String note) {
    return 'Corda bloqueada: $note';
  }

  @override
  String get italian => 'Italiano';

  @override
  String get russian => 'Russo';

  @override
  String get japanese => 'Japonês';

  @override
  String get portuguese => 'Português';

  @override
  String get czech => 'Tcheco';

  @override
  String get swedish => 'Sueco';

  @override
  String get spanish => 'Espanhol';

  @override
  String get vietnamese => 'Vietnamita';

  @override
  String get keepScreenOnDesc =>
      'Impede que a tela desligue durante a afinação';

  @override
  String get toleranceDesc => 'Limite para o indicador verde de precisão';

  @override
  String get preferFlatDesc =>
      'Exibir acidentes como bemóis (♭) em vez de sustenidos';

  @override
  String get chromaticAsStaffDesc => 'Exibir pauta musical no modo cromático';

  @override
  String get sensitivityDesc => 'Limite de ganho de entrada para detecção';

  @override
  String get octaveJumpGateDesc =>
      'Elimina duplicações harmônicas transitórias no ataque';

  @override
  String get medianFilterDesc => 'Filtra picos anômalos de um único quadro';

  @override
  String get scientificModeDesc =>
      'Ativar visualizações de espectro FFT e autocorrelação';

  @override
  String get numMovingAverageDesc => 'Amostras para o buffer de média móvel';

  @override
  String get windowSizeDesc => 'Comprimento do buffer de análise em amostras';

  @override
  String get pitchSearchFloor => 'Limite inferior da busca';

  @override
  String get overlapDesc =>
      'Sobreposição entre janelas de análise consecutivas';

  @override
  String get pitchHistoryDurationDesc =>
      'Janela temporal exibida no histórico de afinação';

  @override
  String get jumpToNewPitchDirect => 'Saltar diretamente para o novo tom';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Após $count resultados semelhantes';
  }

  @override
  String get audioCaptureDesc =>
      'Capacidade do buffer WAV (0 s desativa exportação)';

  @override
  String get audioCaptureDisabled => 'Desativado';

  @override
  String get displayOnLockScreenDesc =>
      'Permite manter o afinador ativo na tela de bloqueio';

  @override
  String get resetAllSettingsDesc => 'Restaurar parâmetros padrão de fábrica';

  @override
  String get aboutTunerDesc => 'Versão e especificações arquiteturais';

  @override
  String get resetSettingsConfirmTitle => 'Redefinir configurações';

  @override
  String get resetSettingsConfirmMessage =>
      'Tem certeza de que deseja restaurar todas as configurações padrão? Isso não pode ser desfeito.';

  @override
  String get algorithmMpmDesc =>
      'Alta precisão e supressão robusta de saltos de oitava.';

  @override
  String get algorithmTwmDesc =>
      'Correspondência espectral harmônica para sobretons ricos.';

  @override
  String get algorithmClassicDesc =>
      'Autocorrelação FFT com ajuste parabólico de pico.';

  @override
  String get algorithmJacobsenDesc =>
      'Interpolação complexa de 3 bins no phase vocoder.';

  @override
  String get algorithmPyinDesc =>
      'Rastreamento de caminho Viterbi entre quadros.';

  @override
  String get weightingNone => 'Nenhuma (Plana)';

  @override
  String get weightingNoneDesc =>
      'Espectro de frequência linear sem ponderação.';

  @override
  String get windowingTophatDesc =>
      'Sem atenuação de janela (máxima resolução de frequência).';

  @override
  String get windowingHammingDesc =>
      'Supressão moderada de lóbulos laterais (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Janela cos² suave com forte queda lateral.';

  @override
  String get pureBlackOled => 'Preto puro (OLED)';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get actions => 'Ações';

  @override
  String get searchStretchTuningsHint => 'Pesquisar afinações estendidas...';

  @override
  String get deleteStretchTuning => 'Excluir afinação estendida';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Tem certeza de que deseja excluir \"$name\"?';
  }

  @override
  String get newStretchTuning => 'Nova afinação estendida';

  @override
  String get noStretchPointsDefined =>
      'Nenhum ponto definido.\nToque em + para adicionar.';

  @override
  String get editStretchPoint => 'Editar ponto';

  @override
  String get addStretchPoint => 'Adicionar ponto';

  @override
  String get frequencyHz => 'Frequência (Hz)';

  @override
  String get stretchCents => 'Estiramento (Cents)';

  @override
  String get frequencyMustBeIncreasing => 'Deve ser > anterior';

  @override
  String get createNewStretchTuning => 'Criar afinação estendida';

  @override
  String get predefinedSection => 'PREDEFINIDOS';

  @override
  String get customSection => 'PERSONALIZADOS';

  @override
  String get searchInstruments => 'Pesquisar instrumentos...';

  @override
  String get customInstruments => 'Instrumentos personalizados';

  @override
  String get predefinedInstruments => 'Instrumentos predefinidos';

  @override
  String get newInstrument => 'Novo instrumento';

  @override
  String get deleteInstrument => 'Excluir instrumento';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Tem certeza de que deseja excluir \"$name\"?';
  }

  @override
  String get instrumentNameEmpty =>
      'O nome do instrumento não pode estar vazio';

  @override
  String get addString => 'Adicionar corda';

  @override
  String get deleteString => 'Excluir corda';

  @override
  String get selectIcon => 'Escolher ícone';

  @override
  String get duplicate => 'Duplicar';

  @override
  String get guitarDropD => 'Violão 6 cordas (Drop D)';

  @override
  String get guitarDadgad => 'Violão 6 cordas (DADGAD)';

  @override
  String get guitarOpenD => 'Violão 6 cordas (Open D)';

  @override
  String get guitarOpenG => 'Violão 6 cordas (Open G)';

  @override
  String get banjo => 'Banjo 5 cordas';

  @override
  String get mandolin => 'Bandolim';

  @override
  String get viola => 'Viola';

  @override
  String get uiSection => 'Interface e aparência';

  @override
  String get waveformStrokeWidth => 'Espessura da linha da onda';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Espessura do traço do gráfico: $width px';
  }

  @override
  String get aboutApp => 'Sobre';

  @override
  String get aboutAppSummary =>
      'Versão, repositório, licença e avisos de terceiros';

  @override
  String get appDescription =>
      'Afinador cromático multiplataforma de alta precisão com algoritmos DSP acústicos e temperamentos históricos.';

  @override
  String get version => 'Versão';

  @override
  String get sourceCode => 'Repositório do código-fonte';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licença';

  @override
  String get licenseGpl => 'Licença Pública Geral GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Licença Pública Geral GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Licenças de terceiros';

  @override
  String get thirdPartyLicensesSummary =>
      'Licenças de software livre e avisos de direitos autorais';

  @override
  String get viewDetails => 'Ver detalhes';

  @override
  String get notationSettings => 'Sistema de notação';

  @override
  String get notationSettingsSummary =>
      'Convenções de nomes de notas e estilos de oitava';

  @override
  String get octaveNotation => 'Notação de oitava';

  @override
  String get notationStandard => 'Padrão (Regional)';

  @override
  String get notationStandardDesc =>
      'Nomes regionais (C, D, E, F, G, A, B/H conforme o idioma)';

  @override
  String get notationInternationalDesc =>
      'Nomes latinos internacionais com B (nunca H)';

  @override
  String get notationSolfegeDesc =>
      'Sílabas de Dó fixo (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Notação carnática clássica Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Notação hindustani clássica Swara com variantes Komal e Tivra';

  @override
  String get notationByzantineDesc =>
      'Nomes litúrgicos bizantinos tradicionais (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Nomes tradicionais vietnamitas ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Científica (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Notação científica acústica com índice de oitava inteiro';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Notação clássica de Helmholtz com apóstrofos e subíndices';

  @override
  String get mpmParams => 'Parâmetros do algoritmo MPM';

  @override
  String get mpmCutoffClarity => 'Clareza de corte';

  @override
  String get mpmCutoffClaritySummary =>
      'Limiar da diferença quadrática normalizada para periodicidade';

  @override
  String get mpmPeakThresholdRatio => 'Razão de limiar de pico';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Fração do pico máximo para aceitação de sub-harmônicos';

  @override
  String get twmParams => 'Parâmetros do algoritmo TWM';

  @override
  String get twmMaxHarmonics => 'Máx. harmônicos avaliados';

  @override
  String get twmMaxHarmonicsSummary =>
      'Número de picos harmônicos comparados à fundamental';

  @override
  String get twmInharmonicity => 'Inarmonicidade da corda (B)';

  @override
  String get twmInharmonicitySummary =>
      'Coeficiente de dispersão de cordas rígidas para pianos e cravos';

  @override
  String get twmMaxMismatchError => 'Limiar máx. de erro de incompatibilidade';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Limiar de rejeição para padrões espectrais incompatíveis';

  @override
  String get staffDisplaySettings => 'Opções de exibição da pauta';

  @override
  String get showStaffTargetNote => 'Mostrar nota alvo na pauta';

  @override
  String get showStaffTargetNoteSummary =>
      'Exibir a nota de referência na pauta clássica';

  @override
  String get showStaffCurrentNote => 'Mostrar tom atual na pauta';

  @override
  String get showStaffCurrentNoteSummary =>
      'Exibir a afinação medida em tempo real na pauta';

  @override
  String get information => 'Informações';

  @override
  String get importAndAnalyzeAudio => 'Importar e analisar áudio';

  @override
  String get importAudioTitle => 'Importar áudio para análise';

  @override
  String get selectAudioSourcePrompt =>
      'Selecione uma fonte de áudio para analisar offline:';

  @override
  String get chooseAudioFileTitle =>
      'Escolher arquivo de áudio do dispositivo...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Decodificando e analisando áudio...';

  @override
  String get audioDecodingNoticeTitle => 'Aviso de decodificação de áudio';

  @override
  String failedToLoadAudio(String error) {
    return 'Falha ao carregar áudio: $error\n\nFormatos compatíveis: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Instantâneo WAV salvo: $target ($bytes bytes)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Nenhum áudio capturado disponível para exportar';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Falha ao salvar instantâneo WAV: $error';
  }

  @override
  String get audioPitchAnalysis => 'Análise de afinação de áudio';

  @override
  String get reanalyzeAudio => 'Reanalisar áudio';

  @override
  String get analyze => 'Analisar';

  @override
  String get changeAlgorithmWeighting => 'Alterar algoritmo / ponderação';

  @override
  String get openAnotherAudioFile => 'Abrir outro arquivo de áudio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Falha ao reanalisar áudio: $error';
  }

  @override
  String get playAction => 'Reproduzir';

  @override
  String get pauseAction => 'Pausar';

  @override
  String get muteAction => 'Silenciar';

  @override
  String get unmuteAction => 'Ativar som';

  @override
  String framesCount(int count) {
    return '$count quadros';
  }

  @override
  String samplesCount(int count) {
    return '$count amostras';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Escala: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Afinador acústico de alta precisão';

  @override
  String get scaleIntervals => 'Intervalos da escala';

  @override
  String get noteColumn => 'Nota';

  @override
  String get centsColumn => 'Cents';

  @override
  String get ratioColumn => 'Razão';

  @override
  String get centsOffsetColumn => 'Desvio (cents)';

  @override
  String get scaleDegreeIntervalsCents => 'Intervalos dos graus (Cents)';

  @override
  String get harmonicFrequencyRatios => 'Razões de frequência harmônicas';

  @override
  String get commaLegend =>
      'PC = Coma pitagórica (531441/524288), SC = Coma sintônica (81/80), S = Cisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Tônica: $root';
  }

  @override
  String get fifthColumn => 'Quinta';

  @override
  String get modificationColumn => 'Modificação';

  @override
  String get offsetColumn => 'Desvio';

  @override
  String fifthIndex(int index) {
    return 'Quinta $index';
  }

  @override
  String get closingGap => 'Lacuna de fechamento';

  @override
  String get closingFifthFC => 'F – C (fechamento)';

  @override
  String get importScl => 'Importar .scl';

  @override
  String get exportScl => 'Exportar .scl';

  @override
  String get exportSclTitle => 'Exportar Scala (.scl)';

  @override
  String get newCustomTemperament => 'Novo temperamento personalizado';

  @override
  String get invalidSclFile => 'Arquivo Scala (.scl) inválido.';

  @override
  String failedToImportScl(String error) {
    return 'Falha ao importar .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Falha ao exportar .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Excluir temperamento personalizado \"$name\"?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count passos por oitava';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Deve ser > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Editar nome da nota #$index';
  }

  @override
  String get noteNameLabel => 'Nome da nota';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Digite o número de graus por oitava ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Por favor, digite um número';

  @override
  String get invalidInteger => 'Inteiro inválido';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Deve estar entre $min e $max';
  }

  @override
  String get invalidStretchTuningFile =>
      'Arquivo de afinação estendida inválido.';

  @override
  String importedStretchName(int index) {
    return 'Afinação estendida importada $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Falha ao importar afinações estendidas: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Falha ao exportar afinações estendidas: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Exportar afinações estendidas personalizadas';

  @override
  String get importStretchTunings => 'Importar afinações estendidas';

  @override
  String get frequencyRequired => 'Frequência é obrigatória';

  @override
  String get mustBePositiveNumber => 'Deve ser um número positivo';

  @override
  String get mustBeMax50000Hz => 'Deve ser <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Frequência já existe';

  @override
  String get stretchRequired => 'Estiramento é obrigatório';

  @override
  String get mustBeValidNumber => 'Deve ser um número válido';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Deve estar entre -1200 e +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Oitava $octave';
  }

  @override
  String get standardPresets => 'Predefinições padrão';

  @override
  String get preset440Concert => '440 Hz (Concerto)';

  @override
  String get preset442Symphony => '442 Hz (Sinfônica)';

  @override
  String get preset415Baroque => '415 Hz (Barroco)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Formato de número inválido';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Frequência deve ser maior que zero';

  @override
  String get invalidInstrumentFile => 'Arquivo de instrumento inválido.';

  @override
  String failedToImportInstruments(String error) {
    return 'Falha ao importar instrumentos: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Falha ao exportar instrumentos: $error';
  }

  @override
  String get exportCustomInstruments => 'Exportar instrumentos personalizados';

  @override
  String get importInstruments => 'Importar instrumentos';

  @override
  String get allSemitonesChromatic => 'Todos os semitons (Cromático)';

  @override
  String get customInstrumentDefaultName => 'Instrumento personalizado';

  @override
  String stringsPreviewCount(int count) {
    return 'Pré-visualização de cordas ($count cordas)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Afinação da corda $index: $note';
  }

  @override
  String get accidentalLabel => 'Acidente: ';

  @override
  String get naturalAccidental => 'Bequadro (♮)';

  @override
  String get sharpAccidental => 'Sustenido (♯)';

  @override
  String get flatAccidental => 'Bemol (♭)';

  @override
  String get octaveLabel => 'Oitava: ';

  @override
  String get selectClef => 'Selecionar clave';

  @override
  String get microphoneSilentMuted =>
      'Entrada de microfone silenciosa (verifique a chave de mudo).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Permissão do microfone negada permanentemente. Abra as Configurações.';

  @override
  String get temperamentEditorTitle => 'Editor de temperamento';

  @override
  String get numberOfNotesTitle => 'Número de notas';

  @override
  String get deleteLabel => 'Excluir';

  @override
  String get editLabel => 'Editar';

  @override
  String get oscilloscope => 'Osciloscópio';

  @override
  String get shareFile => 'Compartilhar';

  @override
  String failedToShare(String error) {
    return 'Falha ao compartilhar: $error';
  }

  @override
  String get showQuickSettingsBar => 'Mostrar barra inferior';

  @override
  String get showQuickSettingsBarDesc =>
      'Exibir na parte inferior atalhos de diapasão, temperamento, acidentes e afinação estendida';

  @override
  String get scientificSections => 'Seções do afinador científico';

  @override
  String get scientificSectionsDesc =>
      'Ativar ou reordenar painéis no afinador científico';

  @override
  String get scientificSectionSpectrum => 'Espectro de frequência (FFT)';

  @override
  String get scientificSectionAutocorrelation =>
      'Autocorrelação / Osciloscópio';

  @override
  String get scientificSectionPitchHistory => 'Histórico de altura';

  @override
  String get scientificSectionNoteStaff => 'Pauta musical';

  @override
  String get microphoneAccessTitle => 'Acesso ao microfone';

  @override
  String get insufficientAudioForPitch =>
      'Não há amostras de áudio suficientes para analisar a altura.';

  @override
  String get playbackUnavailable =>
      'A reprodução de áudio está indisponível. Ainda pode consultar a análise.';

  @override
  String get scrollStringsToCenter => 'Centralizar as cordas';

  @override
  String get scrollToNextMatchingString =>
      'Ir para a próxima corda correspondente';

  @override
  String get pitchHistoryNoteSpacing => 'Espaçamento do gráfico de altura';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Ajustar o espaçamento vertical entre as notas no gráfico';

  @override
  String get pitchHistoryExponentialScale =>
      'Escala de altura real (exponencial)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Usar eixo de frequência linear para espaçamento exponencial';

  @override
  String get metroAppName => 'Metrônomo';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Figura';

  @override
  String get metroSixteenth => 'Semicolcheia';

  @override
  String get metroEighth => 'Colcheia';

  @override
  String get metroQuarter => 'Semínima';

  @override
  String get metroBeatsPerMinute => 'Batidas por minuto';

  @override
  String get metroSound => 'Som';

  @override
  String get metroNoteValue => 'Valor da nota';

  @override
  String get metroRhythm => 'Ritmo';

  @override
  String get metroSpeedIncrement => 'Aumento de velocidade';

  @override
  String get metroSpeedLimits => 'Limites de velocidade';

  @override
  String get metroMinimumSpeed => 'Velocidade mínima';

  @override
  String get metroMaximumSpeed => 'Velocidade máxima';

  @override
  String get metroSpeedChangingSensitivity =>
      'Sensibilidade de mudança de velocidade';

  @override
  String get metroTapIn => 'Marcar tempo';

  @override
  String get metroAlternate => 'Alternar';

  @override
  String get metroBounce => 'Saltar';

  @override
  String get metroBlink => 'Piscar';

  @override
  String get metroTickVisualization => 'Visualização das batidas';

  @override
  String get metroMinimize => 'Minimizar';

  @override
  String get metroMaximize => 'Maximizar';

  @override
  String get metroOff => 'Desativado';

  @override
  String metroLineN(int count) {
    return 'Linha $count';
  }

  @override
  String get metroAddNoteline => 'Adicionar linha';

  @override
  String metroNSelected(int count) {
    return 'Seleção de $count';
  }

  @override
  String get metroReset => 'Redefinir';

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
  String get metroMoveLeft => 'Mover para a esquerda';

  @override
  String get metroMoveRight => 'Mover para a direita';

  @override
  String get metroMoveDown => 'Mover para baixo';

  @override
  String get metroMoveUp => 'Mover para cima';

  @override
  String get metroBaseDrum => 'Bumbo';

  @override
  String get metroSnare => 'Caixa';

  @override
  String get metroSticks => 'Baquetas';

  @override
  String get metroWoodblock => 'Bloco de madeira';

  @override
  String get metroClaves => 'Claves';

  @override
  String get metroHihat => 'Chimbal';

  @override
  String get metroNoteRest => 'Pausa';

  @override
  String get metroPlaybackError =>
      'Não foi possível iniciar o metrônomo. Tente novamente.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passos por cm',
      one: '$count passo por cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Selecionar ou desmarcar linha';

  @override
  String get metroSaveError =>
      'Não foi possível salvar as configurações do metrônomo.';

  @override
  String get metroTuning => 'Afinação';

  @override
  String get metroAddEffect => 'Adicionar efeito';

  @override
  String get metroRandomMute => 'Silenciamento aleatório';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Silenciamento aleatório, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Probabilidade de silenciamento de $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notas sempre silenciadas';

  @override
  String get metroNoNotesMuted => 'Notas nunca silenciadas';

  @override
  String get metroStartAtNthCycle => 'Ciclo inicial';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Iniciar no ciclo $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'O valor deve ser maior que zero.';

  @override
  String get metroModifyBpm => 'Alterar andamento';

  @override
  String get metroChangeBy => 'Alterar em';

  @override
  String get metroEvery => 'A cada';

  @override
  String get metroCycles => 'ciclos';

  @override
  String get metroStopAt => 'Parar em';

  @override
  String get metroStopPlaybackAtLimit =>
      'Parar a reprodução ao atingir o limite';

  @override
  String get metroPlaybackStopsAtLimit =>
      'A reprodução para ao atingir o limite';

  @override
  String get metroLimitReached => 'Limite atingido';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Parar em $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm a cada $count ciclos',
      one: '$delta bpm a cada ciclo',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'A alteração ($delta bpm) não é um múltiplo do incremento definido ($step bpm). O andamento será arredondado.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'O limite ($limit bpm) está fora do intervalo definido ($minimum–$maximum bpm) e não pode ser atingido.';
  }

  @override
  String get metroStopPlayback => 'Parar a reprodução';

  @override
  String get metroCyclesUntilStop => 'Ciclos até parar';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Ciclos até parar: $count';
  }

  @override
  String get metroTapAutoStart => 'Início automático';

  @override
  String get metroPlayAfterTaps => 'Número de toques para iniciar';

  @override
  String metroTapCount(int count) {
    return 'Marcar tempo ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Iniciar após $count toques',
      one: 'Iniciar após 1 toque',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Continue a tocar para maior precisão ($count)';
  }

  @override
  String get metroStopwatch => 'Cronómetro';

  @override
  String get metroTakeTime => 'Cronometrar';

  @override
  String get metroCountBars => 'Contar compassos';

  @override
  String get metroCountBeats => 'Contar batidas';

  @override
  String metroTimeInterval(String seconds) {
    return 'Intervalo de tempo: $seconds s';
  }

  @override
  String get metroSecondsWord => 'segundos';

  @override
  String get metroBars => 'compassos';

  @override
  String get metroBeats => 'batidas';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Cena';

  @override
  String get metroScenes => 'Cenas';

  @override
  String get metroSceneName => 'Nome da cena';

  @override
  String get metroSaveScene => 'Guardar cena';

  @override
  String get metroSaveAs => 'Guardar como…';

  @override
  String get metroEditScene => 'Editar cena';

  @override
  String get metroCopyScene => 'Copiar cena';

  @override
  String get metroNewScene => 'Nova';

  @override
  String get metroNoScenes => 'Ainda não há cenas guardadas.';

  @override
  String get metroCompactView => 'Vista compacta';

  @override
  String get metroDetailedView => 'Vista detalhada';

  @override
  String get metroFollowTheme => 'Seguir o tema principal';

  @override
  String get metroPreviousScene => 'Cena anterior';

  @override
  String get metroNextScene => 'Cena seguinte';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cenas carregadas.',
      one: '1 cena carregada.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Compartilhar itens';

  @override
  String get metroExportScenes => 'Salvar itens em arquivo';

  @override
  String get metroImportScenes => 'Carregar itens de arquivo';

  @override
  String get metroNoScenesToSave => 'Não há itens que possam ser salvos.';

  @override
  String get metroNoScenesToShare => 'Não há itens para compartilhar.';

  @override
  String get metroSceneWriteFailed => 'Falha ao gravar itens no arquivo';

  @override
  String get metroSounds => 'Sons';

  @override
  String get metroPercussion => 'Percussão';

  @override
  String get metroSineWaves => 'Ondas senoidais';

  @override
  String get metroSoundEditor => 'Editor de sons';

  @override
  String get metroChooseSound => 'Escolher som';

  @override
  String get metroOpenFile => 'Abrir arquivo';

  @override
  String get metroBuiltInSound => 'Escolher som integrado';

  @override
  String get metroBankName => 'Nome do banco de sons';

  @override
  String get metroCopyNoun => 'Cópia';

  @override
  String get metroSine => 'Senoide';

  @override
  String get metroDuration => 'Duração';

  @override
  String get metroSoundLoading => 'Carregando…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Encurtado para $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Importados $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Falha ao carregar o arquivo.';

  @override
  String get metroVibrationDuration => 'Duração da vibração';

  @override
  String get metroAudition => 'Ouvir som';

  @override
  String get metroCreateBank => 'Criar banco de sons';

  @override
  String get metroVisualization => 'Visualização';

  @override
  String get metroDelayVisualEffects => 'Atraso dos efeitos visuais';

  @override
  String get metroSpeedSelection => 'Seleção de andamento';

  @override
  String get metroVibration => 'Vibração';

  @override
  String get metroVibratingNotes => 'Vibrar com as notas';

  @override
  String get metroVibrationStrength => 'Intensidade da vibração';

  @override
  String get metroVibrationDelay => 'Atraso da vibração';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Taxa de amostragem';

  @override
  String get metroQueue => 'Buffer de áudio';

  @override
  String get metroTranslations => 'Traduções';

  @override
  String get metroAudioApi => 'API de áudio';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get metroStopwatch => 'Cronômetro';

  @override
  String get metroSaveScene => 'Salvar cena';

  @override
  String get metroSaveAs => 'Salvar como…';

  @override
  String get metroNoScenes => 'Ainda não há cenas salvas.';

  @override
  String get metroQueue => 'Fila de áudio';
}
