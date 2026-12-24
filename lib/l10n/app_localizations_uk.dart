// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Тюнер';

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
  String get windowingFunction => 'Віконна функція';

  @override
  String get windowHamming => 'Вікно Геммінга';

  @override
  String get windowHann => 'Вікно Ганна';

  @override
  String get noWindow => 'Без віконної функції';

  @override
  String get appearance => 'Тема';

  @override
  String get darkAppearance => 'Темна тема';

  @override
  String get lightAppearance => 'Світла тема';

  @override
  String get systemAppearance => 'Дотримуватися налаштувань системи';

  @override
  String get darkAppearanceShort => 'Темна тема';

  @override
  String get lightAppearanceShort => 'Світла тема';

  @override
  String get systemAppearanceShort => 'Автоматично';

  @override
  String get settings => 'Налаштування';

  @override
  String get overlap => 'Перекривання вікон';

  @override
  String get windowSize => 'Розмір вікон';

  @override
  String get minimumFrequency => 'Мінімальна частота: ';

  @override
  String get pitchHistoryDuration => 'Тривалість звучання';

  @override
  String get pitchHistoryNumFaultyValues => 'Перехід до нового тону';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Переходити після $count подібних результатів',
      one: 'Одразу переходити до нового тону',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Рухоме середнє';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Визначати за $count результатами тону',
      one: 'Не визначати середнє',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Про додаток';

  @override
  String aboutMessage(String version) {
    return 'Тюнер\nВерсія: $version\nЛіцензія: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Скинути всі налаштування';

  @override
  String get resetSettingsPrompt =>
      'Ви справді хочете скинути всі налаштування?';

  @override
  String get yes => 'Так';

  @override
  String get no => 'Ні';

  @override
  String get autocorrelation => 'автокореляція';

  @override
  String get pitchHistory => 'звучання';

  @override
  String get spectrum => 'спектр';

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
  String get keepScreenOn => 'Не вимикати екран';

  @override
  String get displayOnLockScreen => 'Показувати на заблокованому екрані';

  @override
  String get samples => 'семплів';

  @override
  String get scientificMode => 'Науковий режим';

  @override
  String get toleranceInCents => 'Допустиме відхилення';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Експертні налаштування';

  @override
  String get basic => 'Основні';

  @override
  String get others => 'Інше';

  @override
  String get chromatic => 'Хроматичні';

  @override
  String get guitarEadgbe => '6-струнна гітара';

  @override
  String get bassEadg => '4-струнний бас';

  @override
  String get bassBeadg => '5-струнний бас';

  @override
  String get ukuleleGcea => 'Укулеле';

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
  String get cSolfege => 'до';

  @override
  String get dSolfege => 'ре';

  @override
  String get eSolfege => 'мі';

  @override
  String get fSolfege => 'фа';

  @override
  String get gSolfege => 'соль';

  @override
  String get aSolfege => 'ля';

  @override
  String get bSolfege => 'сі';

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
  String get notation => 'Нотація';

  @override
  String get notationRegional => 'Регіональна';

  @override
  String get notationRegionalDescription => 'C-D-E-…-H';

  @override
  String get notationSolfege => 'Сольфеджіо';

  @override
  String get notationSolfegeDescription => 'до-ре-мі-…-сі';

  @override
  String get notationInternational => 'Міжнародна';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Скрипка';

  @override
  String get abort => 'Скасувати';

  @override
  String get instrumentName => 'Назва інструмента';

  @override
  String get addNote => 'Додати ноту';

  @override
  String get deleteNote => 'Видалити ноту';

  @override
  String get latelyDetectedNotes => 'Нещодавно розпізнані ноти';

  @override
  String get done => 'Готово';

  @override
  String get editInstrument => 'Редагувати інструмент';

  @override
  String get predefinedItems => 'Попередньо налаштовані';

  @override
  String get customItem => 'Користувацькі';

  @override
  String fileEmpty(String filename) {
    return 'Файл порожній: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Неправильний файл: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count елементів видалено',
      one: '$count елемент видалено',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Скасувати';

  @override
  String get pickIcon => 'Вибрати значок';

  @override
  String copyExtension(String name) {
    return '$name (копія)';
  }

  @override
  String get failedToArchiveItems => 'Не вдалося записати елементи у файл';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запис $count елементів у «$filename».',
      one: 'Запис $count елемента в «$filename».',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Немає елементів, які можна зберегти.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завантаження $count інструментів',
      one: 'Завантаження $count інструмента',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завантаження $count строїв',
      one: 'Завантаження $count строю',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завантаження $count розтягнених строїв',
      one: 'Завантаження $count розтягненого строю',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Замінити поточний список';

  @override
  String get prependCurrentList => 'Додати на початок списку';

  @override
  String get appendCurrentList => 'Додати в кінець списку';

  @override
  String get share => 'Поділитися';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Надсилання $count елементів',
      one: 'Надсилання $count елемента',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Завантажити елементи з файлу';

  @override
  String get saveToDisk => 'Зберегти елементи у файл';

  @override
  String get preferFlat => 'Використовувати ♭ замість ♯';

  @override
  String get violaCgda => 'Альт';

  @override
  String get celloCgda => 'Віолончель';

  @override
  String get doubleBassEadg => 'Контрабас';

  @override
  String get equalTemperament12 => 'Рівномірно-темперований стрій';

  @override
  String equalTemperamentX(int divisions) {
    return '$divisions-ступеневий рівномірно темперований';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ноти на октаву',
      one: '$count нота на октаву',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Піфагорійський стрій';

  @override
  String get pythagoreanTuningAbbr => 'Піфагорійський';

  @override
  String get pureTuning => 'Чистий стрій';

  @override
  String get pureTuningDesc => 'Чистий стрій границі 5, асиметрична гама';

  @override
  String get pureTuningAbbr => 'Чистий';

  @override
  String get quarterCommaMeanTone => 'Чвертькомова серединнотонова';

  @override
  String get quarterCommaMeanToneDesc => 'Чисті великі терції';

  @override
  String get quarterCommaMeanToneAbbr => 'Чвертькомова';

  @override
  String get thirdCommaMeanTone => 'Третиннокомова серединнотонова';

  @override
  String get thirdCommaMeanToneDesc => 'Чисті малі терції';

  @override
  String get thirdCommaMeanToneAbbr => 'Третиннокомова';

  @override
  String get fifthCommaMeanTone => 'П\'ятиннокомова серединнотонова';

  @override
  String get fifthCommaMeanToneDesc => 'Чисті діатонічні півтони';

  @override
  String get fifthCommaMeanToneAbbr => 'П\'ятиннокомова';

  @override
  String get werckmeisterIii => 'Веркмейстер III';

  @override
  String get werckmeisterIiiDesc => 'Поділи на ¼ коми';

  @override
  String get werckmeisterIiiAbbr => 'Веркмейстер III';

  @override
  String get werckmeisterIv => 'Веркмейстер IV';

  @override
  String get werckmeisterIvDesc => 'Поділи на ⅓ коми';

  @override
  String get werckmeisterIvAbbr => 'Веркмейстер IV';

  @override
  String get werckmeisterV => 'Веркмейстер V';

  @override
  String get werckmeisterVDesc => 'Інші поділи на ¼ коми';

  @override
  String get werckmeisterVAbbr => 'Веркмейстер V';

  @override
  String get werckmeisterVi => 'Веркмейстер VI';

  @override
  String get werckmeisterViDesc => 'Септенарій';

  @override
  String get werckmeisterViAbbr => 'Веркмейстер VI';

  @override
  String get kirnberger1 => 'Кірнбергер I';

  @override
  String get kirnberger1Desc => 'Одна синтонічна кома';

  @override
  String get kirnberger1Abbr => 'Кірнбергер I';

  @override
  String get kirnberger2 => 'Кірнбергер II';

  @override
  String get kirnberger2Desc => 'Поділи на ½ синтонічної коми';

  @override
  String get kirnberger2Abbr => 'Кірнбергер II';

  @override
  String get kirnberger3 => 'Кірнбергер III';

  @override
  String get kirnberger3Desc => 'Поділи на ¼ синтонічної коми';

  @override
  String get kirnberger3Abbr => 'Кірнбергер III';

  @override
  String get neidhardt1 => 'Нейдхардт 1';

  @override
  String get neidhardt1Desc => 'Для села, 1732';

  @override
  String get neidhardt1Abbr => 'Нейдхардт 1';

  @override
  String get neidhardt2 => 'Нейдхардт 2';

  @override
  String get neidhardt2Desc => 'Для містечка, 1732';

  @override
  String get neidhardt2Abbr => 'Нейдхардт 2';

  @override
  String get neidhardt3 => 'Нейдхардт 3';

  @override
  String get neidhardt3Desc => 'Для великого міста, 1732';

  @override
  String get neidhardt3Abbr => 'Нейдхардт 3';

  @override
  String get valotti => 'Валлотті';

  @override
  String get valottiAbbr => 'Валлотті';

  @override
  String get young2 => 'Юнг 2';

  @override
  String get young2Abbr => 'Юнг 2';

  @override
  String get referenceFrequency => 'Еталонна частота';

  @override
  String get referenceNote => 'Опорна нота';

  @override
  String get frequency => 'Частота';

  @override
  String get temperament => 'Стрій';

  @override
  String get rootNote => 'Основний тон';

  @override
  String get testTuning => 'Тестовий стрій';

  @override
  String get details => 'Деталі';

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
      'pC — піфагорійська кома, 531441⁄524288\nsC — синтонічна кома, 81⁄80\nsch — схизма, 32805⁄32768';

  @override
  String get circleOfFifths => 'Квінтове коло';

  @override
  String get setDefault => 'Скинути';

  @override
  String get acknowledged => 'Зрозуміло';

  @override
  String get blackNightMode => 'Чорний фон у темній темі';

  @override
  String get systemColorAccents => 'Акцентні кольори з налаштувань системи';

  @override
  String get incorrectTemperament => 'Несумісний стрій!';

  @override
  String get keySignatureSharp =>
      'Ключові знаки: на один дієз більше або на один бемоль менше';

  @override
  String get keySignatureFlat =>
      'Ключові знаки: на один бемоль більше або на один дієз менше';

  @override
  String get staffClef => 'Ключ';

  @override
  String get staffTargetShort => 'Ціль';

  @override
  String get staffCurrentShort => 'Поточна';

  @override
  String get staffDeviationShort => 'Відхилення';

  @override
  String get staffClefGrand => 'Фортепіано (скрипковий і басовий)';

  @override
  String get staffClefTreble => 'Скрипковий ключ';

  @override
  String get staffClefTenor => 'Теноровий ключ (октавний скрипковий)';

  @override
  String get staffClefBass => 'Басовий ключ';

  @override
  String get chromaticAsStaff => 'Хроматичний тюнер на нотоносці';

  @override
  String get chromaticAsStaffSummary =>
      'Показувати цільову ноту на нотоносці замість списку';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Новий стрій вимагає регулювання еталонної ноти!';

  @override
  String get commaSeparator => ',';

  @override
  String get capture => 'Запис';

  @override
  String captureDuration(int seconds) {
    return 'Тривалість запису: $seconds c';
  }

  @override
  String get noCaptureDuration => 'Вимкнути запис';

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
  String get notationCarnatic => 'Карнатична';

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
  String get notationHindustani => 'Гіндустані';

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
  String get notationByzantine => 'Візантійська';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone =>
      'Розширена ¼-комова серединнотонова';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Чисті великі терції, 15 нот';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Розширена ¼-комова';

  @override
  String get sensitivity => 'Чутливість';

  @override
  String get deleteItems => 'Видалити елементи';

  @override
  String get databaseEmptyShare => 'Немає елементів, якими можна поділитися.';

  @override
  String get audioRecordPermissionRationale =>
      'Щоб розпочати настроювання, надайте доступ до мікрофона.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Запис звуку не підтримується з цими налаштуваннями (помилка $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Немає доступу до мікрофона. Можливо, його використовує інший додаток.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Помилка запису з мікрофона (помилка $error). Можливо, його використовує інший додаток.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Запис файлу WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Не записано файл WAV.';

  @override
  String get instruments => 'Інструменти';

  @override
  String get edit => 'Редагувати';

  @override
  String get copy => 'Копіювати';

  @override
  String get delete => 'Видалити';

  @override
  String get temperaments => 'Строї';

  @override
  String get save => 'Зберегти';

  @override
  String get temperamentEditor => 'Редагувати стрій';

  @override
  String get noteNumber => 'Кількість нот';

  @override
  String get centStr => 'цент';

  @override
  String get octaveOffset => 'Зміщення октави';

  @override
  String get ratio => 'відношення';

  @override
  String get temperamentName => 'Назва строю';

  @override
  String get temperamentAbbreviation => 'Скорочення';

  @override
  String get temperamentDescription => 'Опис';

  @override
  String get decreasingValueError =>
      'Значення повинно бути більшим за попереднє.';

  @override
  String get missingNoteName => 'Відсутня назва ноти.';

  @override
  String get missingValue => 'Відсутнє значення цента або відношення.';

  @override
  String get duplicateNoteName => 'Така нота вже використовується.';

  @override
  String get invalidValue => 'Неправильне значення.';

  @override
  String maximumValueExceeded(int max) {
    return 'Перевищено максимальне значення $max.';
  }

  @override
  String get edoTemperaments => 'Рівномірно темперовані';

  @override
  String get otherTemperaments => 'Інші строї';

  @override
  String get customTemperaments => 'Користувацькі строї';

  @override
  String get searchTemperamentsHint =>
      'Пошук строю (наприклад, 19-EDO, Чистий стрій)...';

  @override
  String get notationVietnamese => 'В’єтнамcька';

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
  String get useDefault => 'Викор. стандартний';

  @override
  String get detectFrequency => 'Визначити частоту';

  @override
  String get stretch => 'Розтягування';

  @override
  String get stretchTuning => 'Розтягнений стрій';

  @override
  String get noStretchTuning => 'Без розтягування';

  @override
  String get stretchTuningOff => 'Розтягування вимкнено.';

  @override
  String get railsback => 'Рейлсбек';

  @override
  String get railsbackDescription => 'Дані Рейлсбека (середні)';

  @override
  String get name => 'Назва';

  @override
  String get description => 'Опис';

  @override
  String get stretchTuningEditor => 'Редагувати розтягнений стрій';

  @override
  String get stretchTuningInfo => 'Про розтягнений стрій';

  @override
  String get stretchedFrequency => 'Розтягнута частота';

  @override
  String get inputIsNoNumber => 'Уведене число не є дійсним.';

  @override
  String get valueMustBeLargerZero => 'Значення повинно бути більше нуля.';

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
    return 'Розтягнуті частоти повинні строго зростати (попереднє значення: $prev Гц, поточне: $current Гц).';
  }

  @override
  String get octaveNotationScientific => 'Наукове';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Гельмгольц';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Гельмгольц із цифрами';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Позначення октав';

  @override
  String get language => 'Мова';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Як у системі';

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
  String get advancedAcousticDsp => 'Розширений акустичний DSP';

  @override
  String get pitchAlgorithm => 'Алгоритм визначення висоти тону';

  @override
  String get pitchAlgorithmSummary =>
      'Виберіть алгоритм відстеження частоти (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Автокореляція + Вокодер)';

  @override
  String get pitchAlgoClassicDescription =>
      'Базовий алгоритм: часова автокореляція та фазовий вокодер FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Фазовий вокодер + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Комплексна 3-бінова інтерполяція FFT проти стрибків фази на високих нотах.';

  @override
  String get pitchAlgoMpm => 'MPM (Метод Маклеода)';

  @override
  String get pitchAlgoMpmDescription =>
      'Нормована різницева функція (NSDF) для уникнення октавних помилок.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Двонапрямне узгодження гармонік із компенсацією негармонічності.';

  @override
  String get pitchAlgoPyin => 'pYIN (Імовірнісне неперервне стеження)';

  @override
  String get pitchAlgoPyinDescription =>
      'Імовірнісне багатокритеріальне стеження з часовим згладжуванням.';

  @override
  String get octaveJumpGate => 'Фільтр октавних стрибків при атаці';

  @override
  String get octaveJumpGateSummary =>
      'Пригнічує короткочасні октавні стрибки під час атаки звуку.';

  @override
  String get medianFilter => 'Медіанний фільтр проти дрижання';

  @override
  String get medianFilterSummary =>
      'Застосовує 3-точковий зважений медіанний фільтр перед ковзним середнім.';

  @override
  String get acousticWeighting => 'Акустичне зважування';

  @override
  String get acousticWeightingSummary =>
      'A-зважування послаблює гул мережі 50/60 Гц і фоновий шум.';

  @override
  String get acousticWeightingNone => 'Лінійне (Без зважування)';

  @override
  String get acousticWeightingNoneDescription => 'Лінійна АЧХ без фільтрації.';

  @override
  String get acousticWeightingA => 'A-зважування (Людський слух)';

  @override
  String get acousticWeightingADescription =>
      'Крива IEC 61672 A; сильно пригнічує низькочастотний гул (Рекомендовано).';

  @override
  String get acousticWeightingC => 'C-зважування (Висока гучність)';

  @override
  String get acousticWeightingCDescription =>
      'Стандартна крива C для високого рівня звукового тиску.';

  @override
  String get instrumentTuner => 'Тюнер інструментів';

  @override
  String get scientificTuner => 'Науковий тюнер';

  @override
  String get selectInstrument => 'Вибрати інструмент';

  @override
  String get referencePitchDialogTitle => 'Опорна частота A4 (Гц)';

  @override
  String get unlock => 'Розблокувати';

  @override
  String get retry => 'Повторити';

  @override
  String get dismiss => 'Закрити';

  @override
  String get resetTo440hz => 'Скинути 440 Гц';

  @override
  String get exportWav => 'Експортувати WAV';

  @override
  String recordingExported(String filename) {
    return 'Запис експортовано: $filename';
  }

  @override
  String get noRecordingData => 'Немає даних запису для експорту';

  @override
  String exportFailed(String error) {
    return 'Помилка експорту: $error';
  }

  @override
  String get restoreAutoDetection => 'Відновити автовизначення';

  @override
  String lockedString(String note) {
    return 'Заблокована струна: $note';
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
      'Запобігає вимкненню екрана під час налаштування';

  @override
  String get toleranceDesc => 'Поріг точності для зеленого індикатора';

  @override
  String get preferFlatDesc =>
      'Показувати альтерації як бемолі (♭) замість дієзів';

  @override
  String get chromaticAsStaffDesc =>
      'Показувати нотоносець у хроматичному режимі';

  @override
  String get sensitivityDesc => 'Поріг вхідного сигналу для визначення тону';

  @override
  String get octaveJumpGateDesc =>
      'Усуває перехідні октавні подвоєння при атаці';

  @override
  String get medianFilterDesc => 'Фільтрує аномальні поодинокі сплески кадрів';

  @override
  String get scientificModeDesc =>
      'Увімкнути перегляд спектра FFT та автокореляції';

  @override
  String get numMovingAverageDesc =>
      'Кількість відліків буфера ковзного середнього';

  @override
  String get windowSizeDesc => 'Розмір буфера аналізу у відліках';

  @override
  String get pitchSearchFloor => 'Нижня межа пошуку';

  @override
  String get overlapDesc => 'Перекриття послідовних вікон аналізу';

  @override
  String get pitchHistoryDurationDesc =>
      'Часове вікно на графіку історії висоти тону';

  @override
  String get jumpToNewPitchDirect => 'Миттєво переходити до нової висоти';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Після $count схожих результатів';
  }

  @override
  String get audioCaptureDesc => 'Обсяг буфера WAV (0 с вимикає експорт)';

  @override
  String get audioCaptureDisabled => 'Вимкнено';

  @override
  String get displayOnLockScreenDesc =>
      'Дозволяє роботу тюнера на заблокованому екрані';

  @override
  String get resetAllSettingsDesc => 'Відновити заводські параметри';

  @override
  String get aboutTunerDesc => 'Версія та технічні характеристики';

  @override
  String get resetSettingsConfirmTitle => 'Скинути налаштування';

  @override
  String get resetSettingsConfirmMessage =>
      'Скинути всі налаштування до початкових значень? Цю дію неможливо скасувати.';

  @override
  String get algorithmMpmDesc =>
      'Висока точність і надійне придушення октавних помилок.';

  @override
  String get algorithmTwmDesc =>
      'Гармонічне спектральне узгодження для багатих обертонів.';

  @override
  String get algorithmClassicDesc =>
      'Автокореляція FFT з параболічною апроксимацією піка.';

  @override
  String get algorithmJacobsenDesc =>
      'Комплексна 3-бінова інтерполяція фазового вокодера.';

  @override
  String get algorithmPyinDesc =>
      'Ймовірнісне стеження шляхом Вітербі між кадрами.';

  @override
  String get weightingNone => 'Немає (Лінійна)';

  @override
  String get weightingNoneDesc => 'Незважений лінійний частотний спектр.';

  @override
  String get windowingTophatDesc =>
      'Без згладжувального вікна (максимальна роздільна здатність).';

  @override
  String get windowingHammingDesc =>
      'Помірне придушення бічних пелюсток (-42 дБ).';

  @override
  String get windowingHanningDesc =>
      'Плавне вікно cos² із сильним спадом бічних пелюсток.';

  @override
  String get pureBlackOled => 'Чисто-чорний (OLED)';

  @override
  String get cancel => 'Скасувати';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get actions => 'Дії';

  @override
  String get searchStretchTuningsHint => 'Пошук розтягнутих строїв...';

  @override
  String get deleteStretchTuning => 'Видалити розтягнутий стрій';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Видалити «$name»?';
  }

  @override
  String get newStretchTuning => 'Новий розтягнутий стрій';

  @override
  String get noStretchPointsDefined =>
      'Точок не задано.\nНатисніть +, щоб додати.';

  @override
  String get editStretchPoint => 'Редагувати точку';

  @override
  String get addStretchPoint => 'Додати точку';

  @override
  String get frequencyHz => 'Частота (Гц)';

  @override
  String get stretchCents => 'Розтягнення (Центи)';

  @override
  String get frequencyMustBeIncreasing => 'Має бути > попередньої';

  @override
  String get createNewStretchTuning => 'Створити розтягнутий стрій';

  @override
  String get predefinedSection => 'СТАНДАРТНІ';

  @override
  String get customSection => 'КОРИСТУВАЦЬКІ';

  @override
  String get searchInstruments => 'Пошук інструментів...';

  @override
  String get customInstruments => 'Користувацькі інструменти';

  @override
  String get predefinedInstruments => 'Стандартні інструменти';

  @override
  String get newInstrument => 'Новий інструмент';

  @override
  String get deleteInstrument => 'Видалити інструмент';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Видалити «$name»?';
  }

  @override
  String get instrumentNameEmpty => 'Назва інструмента не може бути порожньою';

  @override
  String get addString => 'Додати струну';

  @override
  String get deleteString => 'Видалити струну';

  @override
  String get selectIcon => 'Вибрати піктограму';

  @override
  String get duplicate => 'Дублювати';

  @override
  String get guitarDropD => '6-струнна гітара (Drop D)';

  @override
  String get guitarDadgad => '6-струнна гітара (DADGAD)';

  @override
  String get guitarOpenD => '6-струнна гітара (Open D)';

  @override
  String get guitarOpenG => '6-струнна гітара (Open G)';

  @override
  String get banjo => '5-струнне банджо';

  @override
  String get mandolin => 'Мандоліна';

  @override
  String get viola => 'Альт';

  @override
  String get uiSection => 'Інтерфейс і вигляд';

  @override
  String get waveformStrokeWidth => 'Товщина лінії хвилі';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Товщина лінії графіка висоти: $width px';
  }

  @override
  String get aboutApp => 'Про програму';

  @override
  String get aboutAppSummary =>
      'Версія, код, ліцензія та сторонні повідомлення';

  @override
  String get appDescription =>
      'Високоточний багатоплатформний хроматичний тюнер із передовими DSP-алгоритмами та історичними строями.';

  @override
  String get version => 'Версія';

  @override
  String get sourceCode => 'Репозиторій коду';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Ліцензія';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Сторонні ліцензії';

  @override
  String get thirdPartyLicensesSummary =>
      'Ліцензії відкритого ПЗ та авторські права';

  @override
  String get viewDetails => 'Детальніше';

  @override
  String get notationSettings => 'Система нотації';

  @override
  String get notationSettingsSummary => 'Конвенції назв нот і стилі октав';

  @override
  String get octaveNotation => 'Нотація октав';

  @override
  String get notationStandard => 'Стандартна (Регіональна)';

  @override
  String get notationStandardDesc =>
      'Регіональні назви нот (C, D, E, F, G, A, H/B залежно від мови)';

  @override
  String get notationInternationalDesc =>
      'Міжнародні латинські назви з B (без H)';

  @override
  String get notationSolfegeDesc =>
      'Фіксоване сольфеджіо (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Класична південноіндійська нотація Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Класична північноіндійська нотація Swara з Komal і Tivra';

  @override
  String get notationByzantineDesc =>
      'Традиційні візантійські літургійні назви (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Традиційні в\'єтнамські назви ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Наукова (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Наукова акустична нотація з цілочисельним індексом октави';

  @override
  String get octaveHelmholtz => 'Гельмгольца (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Класична система Гельмгольца зі штрихами та індексами';

  @override
  String get mpmParams => 'Параметри алгоритму MPM';

  @override
  String get mpmCutoffClarity => 'Поріг чіткості';

  @override
  String get mpmCutoffClaritySummary =>
      'Поріг нормованої квадратичної різниці для періодичності';

  @override
  String get mpmPeakThresholdRatio => 'Співвідношення порога піка';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Частка максимуму для прийняття субгармонічних піків';

  @override
  String get twmParams => 'Параметри алгоритму TWM';

  @override
  String get twmMaxHarmonics => 'Макс. оцінюваних гармонік';

  @override
  String get twmMaxHarmonicsSummary =>
      'Кількість гармонічних піків для порівняння з основним тоном';

  @override
  String get twmInharmonicity => 'Негармонічність струни (B)';

  @override
  String get twmInharmonicitySummary =>
      'Коефіцієнт дисперсії жорстких струн для піаніно та клавесинів';

  @override
  String get twmMaxMismatchError => 'Макс. поріг похибки невідповідності';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Поріг відхилення для невідповідних спектральних зразків';

  @override
  String get staffDisplaySettings => 'Параметри нотоносця';

  @override
  String get showStaffTargetNote => 'Показувати цільову ноту на нотоносці';

  @override
  String get showStaffTargetNoteSummary =>
      'Показувати опорну ноту на класичному нотоносці';

  @override
  String get showStaffCurrentNote => 'Показувати поточну висоту на нотоносці';

  @override
  String get showStaffCurrentNoteSummary =>
      'Показувати виміряну наживо висоту на нотоносці';

  @override
  String get information => 'Інформація';

  @override
  String get importAndAnalyzeAudio => 'Імпортувати та аналізувати аудіо';

  @override
  String get importAudioTitle => 'Імпорт аудіо для аналізу';

  @override
  String get selectAudioSourcePrompt =>
      'Виберіть джерело аудіо для офлайн-аналізу:';

  @override
  String get chooseAudioFileTitle => 'Вибрати аудіофайл із пристрою...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Декодування та аналіз аудіо...';

  @override
  String get audioDecodingNoticeTitle => 'Повідомлення декодування аудіо';

  @override
  String failedToLoadAudio(String error) {
    return 'Не вдалося завантажити аудіо: $error\n\nПідтримувані формати: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Збережено WAV-знімок: $target ($bytes байтів)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Ще немає захопленого аудіо для експорту';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Не вдалося зберегти WAV-знімок: $error';
  }

  @override
  String get audioPitchAnalysis => 'Аналіз висоти тону аудіо';

  @override
  String get reanalyzeAudio => 'Повторно аналізувати аудіо';

  @override
  String get analyze => 'Аналізувати';

  @override
  String get changeAlgorithmWeighting => 'Змінити алгоритм / зважування';

  @override
  String get openAnotherAudioFile => 'Відкрити інший аудіофайл';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Повторний аналіз не вдався: $error';
  }

  @override
  String get playAction => 'Відтворити';

  @override
  String get pauseAction => 'Пауза';

  @override
  String get muteAction => 'Вимкнути звук';

  @override
  String get unmuteAction => 'Увімкнути звук';

  @override
  String framesCount(int count) {
    return '$count кадрів';
  }

  @override
  String samplesCount(int count) {
    return '$count відліків';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Гама: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Високоточний акустичний тюнер';

  @override
  String get scaleIntervals => 'Інтервали гами';

  @override
  String get noteColumn => 'Нота';

  @override
  String get centsColumn => 'Центи';

  @override
  String get ratioColumn => 'Відношення';

  @override
  String get centsOffsetColumn => 'Відхилення (центи)';

  @override
  String get scaleDegreeIntervalsCents => 'Інтервали ступенів гами (Центи)';

  @override
  String get harmonicFrequencyRatios => 'Гармонічні співвідношення частот';

  @override
  String get commaLegend =>
      'PC = Піфагорова кома (531441/524288), SC = Синтонічна кома (81/80), S = Схізма (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Тоніка: $root';
  }

  @override
  String get fifthColumn => 'Квінта';

  @override
  String get modificationColumn => 'Модифікація';

  @override
  String get offsetColumn => 'Зсув';

  @override
  String fifthIndex(int index) {
    return 'Квінта $index';
  }

  @override
  String get closingGap => 'Замикальна різниця';

  @override
  String get closingFifthFC => 'F – C (замикальна)';

  @override
  String get importScl => 'Імпортувати .scl';

  @override
  String get exportScl => 'Експортувати .scl';

  @override
  String get exportSclTitle => 'Експорт Scala (.scl)';

  @override
  String get newCustomTemperament => 'Новий власний стрій';

  @override
  String get invalidSclFile => 'Недійсний файл Scala (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Помилка імпорту .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Помилка експорту .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Видалити власний стрій «$name»?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count кроків на октаву';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Має бути > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Редагувати назву ноти #$index';
  }

  @override
  String get noteNameLabel => 'Назва ноти';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Введіть кількість ступенів на октаву ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Введіть число';

  @override
  String get invalidInteger => 'Недійсне ціле число';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Має бути між $min та $max';
  }

  @override
  String get invalidStretchTuningFile => 'Недійсний файл розтягнутого строю.';

  @override
  String importedStretchName(int index) {
    return 'Імпортований стрій $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Помилка імпорту розтягнутих строїв: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Помилка експорту розтягнутих строїв: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Експортувати власні розтягнуті строї';

  @override
  String get importStretchTunings => 'Імпортувати розтягнуті строї';

  @override
  String get frequencyRequired => 'Частота обов\'язкова';

  @override
  String get mustBePositiveNumber => 'Має бути додатним числом';

  @override
  String get mustBeMax50000Hz => 'Має бути <= 50000 Гц';

  @override
  String get frequencyAlreadyExists => 'Така частота вже існує';

  @override
  String get stretchRequired => 'Розтягнення обов\'язкове';

  @override
  String get mustBeValidNumber => 'Має бути дійсним числом';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Має бути від -1200 до +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Октава $octave';
  }

  @override
  String get standardPresets => 'Стандартні пресети';

  @override
  String get preset440Concert => '440 Гц (Концертний)';

  @override
  String get preset442Symphony => '442 Гц (Симфонічний)';

  @override
  String get preset415Baroque => '415 Гц (Бароко)';

  @override
  String get preset432Verdi => '432 Гц (Верді)';

  @override
  String get invalidNumberFormat => 'Недійсний формат числа';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Частота має бути більшою за нуль';

  @override
  String get invalidInstrumentFile => 'Недійсний файл інструмента.';

  @override
  String failedToImportInstruments(String error) {
    return 'Помилка імпорту інструментів: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Помилка експорту інструментів: $error';
  }

  @override
  String get exportCustomInstruments => 'Експортувати власні інструменти';

  @override
  String get importInstruments => 'Імпортувати інструменти';

  @override
  String get allSemitonesChromatic => 'Усі півтони (Хроматичний)';

  @override
  String get customInstrumentDefaultName => 'Власний інструмент';

  @override
  String stringsPreviewCount(int count) {
    return 'Огляд струн ($count струн)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Висота струни $index: $note';
  }

  @override
  String get accidentalLabel => 'Знак альтерації: ';

  @override
  String get naturalAccidental => 'Бекар (♮)';

  @override
  String get sharpAccidental => 'Дієз (♯)';

  @override
  String get flatAccidental => 'Бемоль (♭)';

  @override
  String get octaveLabel => 'Октава: ';

  @override
  String get selectClef => 'Вибрати ключ';

  @override
  String get microphoneSilentMuted =>
      'Вхід мікрофона мовчить (перевірте апаратний перемикач).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Дозвіл на мікрофон відхилено назавжди. Відкрийте Налаштування.';

  @override
  String get temperamentEditorTitle => 'Редактор строю';

  @override
  String get numberOfNotesTitle => 'Кількість нот';

  @override
  String get deleteLabel => 'Видалити';

  @override
  String get editLabel => 'Редагувати';

  @override
  String get oscilloscope => 'Осцилограф';

  @override
  String get shareFile => 'Поділитися';

  @override
  String failedToShare(String error) {
    return 'Не вдалося поділитися: $error';
  }

  @override
  String get showQuickSettingsBar => 'Показувати нижню панель';

  @override
  String get showQuickSettingsBarDesc =>
      'Показувати внизу швидкий доступ до еталонної ноти, темперації, знаків альтерації та розтягнутого строю';

  @override
  String get scientificSections => 'Розділи наукового тюнера';

  @override
  String get scientificSectionsDesc =>
      'Увімкнення та зміна порядку панелей у науковому тюнері';

  @override
  String get scientificSectionSpectrum => 'Спектр частот (ШПФ)';

  @override
  String get scientificSectionAutocorrelation => 'Автокореляція / Осцилограф';

  @override
  String get scientificSectionPitchHistory => 'Історія висоти тону';

  @override
  String get scientificSectionNoteStaff => 'Нотний стан';

  @override
  String get microphoneAccessTitle => 'Доступ до мікрофона';

  @override
  String get insufficientAudioForPitch =>
      'Недостатньо аудіозразків для аналізу висоти тону.';

  @override
  String get playbackUnavailable =>
      'Відтворення аудіо недоступне. Ви все одно можете переглянути аналіз.';

  @override
  String get scrollStringsToCenter => 'Перемістити список струн до центру';

  @override
  String get scrollToNextMatchingString =>
      'Перейти до наступної відповідної струни';

  @override
  String get pitchHistoryNoteSpacing => 'Інтервал графіка висоти тону';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Налаштувати вертикальний інтервал між нотами на графіку';

  @override
  String get pitchHistoryExponentialScale =>
      'Справжня шкала висоти (експоненційна)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Лінійна вісь частот із експоненційним зростанням інтервалу між нотами';

  @override
  String get metroAppName => 'Метроном';

  @override
  String get metroSpeed => 'Швидкість';

  @override
  String get metroBeatNote => 'Біт-нота';

  @override
  String get metroSixteenth => 'Шістнадцята';

  @override
  String get metroEighth => 'Восьма';

  @override
  String get metroQuarter => 'Четвертна';

  @override
  String get metroBeatsPerMinute => 'Ударів за хвилину';

  @override
  String get metroSound => 'Звук';

  @override
  String get metroNoteValue => 'Тривалість';

  @override
  String get metroRhythm => 'Ритм';

  @override
  String get metroSpeedIncrement => 'Крок швидкості';

  @override
  String get metroSpeedLimits => 'Обмеження швидкості';

  @override
  String get metroMinimumSpeed => 'Мінімальна швидкість';

  @override
  String get metroMaximumSpeed => 'Максимальна швидкість';

  @override
  String get metroSpeedChangingSensitivity => 'Чутливість зміни швидкості';

  @override
  String get metroTapIn => 'Відбити темп';

  @override
  String get metroAlternate => 'Чергування';

  @override
  String get metroBounce => 'Зіткнення';

  @override
  String get metroBlink => 'Блимання';

  @override
  String get metroTickVisualization => 'Візуалізація цокання';

  @override
  String get metroMinimize => 'Згорнути';

  @override
  String get metroMaximize => 'Розгорнути';

  @override
  String get metroOff => 'Вимкнути';

  @override
  String metroLineN(int count) {
    return 'Рядок $count';
  }

  @override
  String get metroAddNoteline => 'Додати рядок';

  @override
  String metroNSelected(int count) {
    return '$count вибрано';
  }

  @override
  String get metroReset => 'Скинути';

  @override
  String get metroVolume => 'Гучність';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Гучність, $percent %';
  }

  @override
  String get metroMoveLeft => 'Перемістити ліворуч';

  @override
  String get metroMoveRight => 'Перемістити праворуч';

  @override
  String get metroMoveDown => 'Перемістити вниз';

  @override
  String get metroMoveUp => 'Перемістити вгору';

  @override
  String get metroBaseDrum => 'Бас-барабан';

  @override
  String get metroSnare => 'Малий барабан';

  @override
  String get metroSticks => 'Палички';

  @override
  String get metroWoodblock => 'Дерев’яна коробочка';

  @override
  String get metroClaves => 'Клавес';

  @override
  String get metroHihat => 'Хай-хет';

  @override
  String get metroNoteRest => 'Пауза';

  @override
  String get metroPlaybackError =>
      'Не вдалося запустити метроном. Спробуйте ще раз.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кроків на см',
      many: '$count кроків на см',
      few: '$count кроки на см',
      one: '$count крок на см',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Вибрати рядок або зняти вибір';

  @override
  String get metroSaveError => 'Не вдалося зберегти налаштування метронома.';

  @override
  String get metroTuning => 'Налаштування';

  @override
  String get metroAddEffect => 'Додати ефект';

  @override
  String get metroRandomMute => 'Випадкове приглушення';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Випадкове приглушення, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Імовірність приглушення: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Ноти завжди приглушуються';

  @override
  String get metroNoNotesMuted => 'Ноти ніколи не приглушуються';

  @override
  String get metroStartAtNthCycle => 'Почати з такту';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Почати з такту: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Значення повинно бути більше нуля.';

  @override
  String get metroModifyBpm => 'Зміна темпу';

  @override
  String get metroChangeBy => 'Змінювати на';

  @override
  String get metroEvery => 'Кожні';

  @override
  String get metroCycles => 'тактів';

  @override
  String get metroStopAt => 'Зупинитися на';

  @override
  String get metroStopPlaybackAtLimit =>
      'Зупинити відтворення при досягненні межі';

  @override
  String get metroPlaybackStopsAtLimit =>
      'Відтворення зупиниться при досягненні межі';

  @override
  String get metroLimitReached => 'Межі досягнуто';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Зупинитися на $limit уд./хв';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta уд./хв кожні $count тактів',
      few: '$delta уд./хв кожні $count такти',
      one: '$delta уд./хв кожен $count такт',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Зміна ($delta уд./хв) не кратна заданому кроку ($step уд./хв). Темп буде округлено.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Межа ($limit уд./хв) поза заданим діапазоном ($minimum–$maximum уд./хв). Її неможливо досягти.';
  }

  @override
  String get metroStopPlayback => 'Зупинити відтворення';

  @override
  String get metroCyclesUntilStop => 'Тактів до зупинки';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Тактів до зупинки: $count';
  }

  @override
  String get metroTapAutoStart => 'Автозапуск';

  @override
  String get metroPlayAfterTaps =>
      'Відтворити після вказаної кількості натискань';

  @override
  String metroTapCount(int count) {
    return 'Відбити темп ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Відтворити після $count натискань',
      one: 'Відтворити після $count натискання',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Натисніть для точності ($count)';
  }

  @override
  String get metroStopwatch => 'Секундомір';

  @override
  String get metroTakeTime => 'Відлік часу';

  @override
  String get metroCountBars => 'Рахувати такти';

  @override
  String get metroCountBeats => 'Рахувати удари';

  @override
  String metroTimeInterval(String seconds) {
    return 'Часовий інтервал: $seconds с';
  }

  @override
  String get metroSecondsWord => 'секунд';

  @override
  String get metroBars => 'тактів';

  @override
  String get metroBeats => 'ударів';

  @override
  String metroSeconds(String seconds) {
    return '$seconds с';
  }

  @override
  String get metroScene => 'Сцена';

  @override
  String get metroScenes => 'Сцени';

  @override
  String get metroSceneName => 'Назва сцени';

  @override
  String get metroSaveScene => 'Зберегти сцену';

  @override
  String get metroSaveAs => 'Зберегти як…';

  @override
  String get metroEditScene => 'Редагувати сцену';

  @override
  String get metroCopyScene => 'Копіювати сцену';

  @override
  String get metroNewScene => 'Нова';

  @override
  String get metroNoScenes => 'Збережених сцен немає.';

  @override
  String get metroCompactView => 'Компактний вигляд';

  @override
  String get metroDetailedView => 'Детальний вигляд';

  @override
  String get metroFollowTheme => 'Дотримуватися основної теми';

  @override
  String get metroPreviousScene => 'Попередня сцена';

  @override
  String get metroNextScene => 'Наступна сцена';

  @override
  String metroLoadScenes(int count) {
    return 'Завантажено сцен: $count';
  }

  @override
  String get metroShareScenes => 'Поділитися';

  @override
  String get metroExportScenes => 'Зберегти елементи у файл';

  @override
  String get metroImportScenes => 'Завантажити елементи з файлу';

  @override
  String get metroNoScenesToSave => 'Немає елементів, які можна зберегти.';

  @override
  String get metroNoScenesToShare => 'Немає елементів, якими можна поділитися.';

  @override
  String get metroSceneWriteFailed => 'Не вдалося записати елементи у файл';

  @override
  String get metroSounds => 'Звуки';

  @override
  String get metroPercussion => 'Перкусія';

  @override
  String get metroSineWaves => 'Синусоїдальні хвилі';

  @override
  String get metroSoundEditor => 'Звуковий редактор';

  @override
  String get metroChooseSound => 'Виберіть звук';

  @override
  String get metroOpenFile => 'Відкрити файл';

  @override
  String get metroBuiltInSound => 'Виберіть вбудований звук';

  @override
  String get metroBankName => 'Назва банку звуків';

  @override
  String get metroCopyNoun => 'Копія';

  @override
  String get metroSine => 'Синусоїда';

  @override
  String get metroDuration => 'Тривалість';

  @override
  String get metroSoundLoading => 'Завантаження…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Скорочено до $seconds с.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Імпортовано $seconds с.';
  }

  @override
  String get metroSoundFailed => 'Не вдалося завантажити файл.';

  @override
  String get metroVibrationDuration => 'Тривалість вібрації';

  @override
  String get metroAudition => 'Прослухати звук';

  @override
  String get metroCreateBank => 'Створити банк звуків';

  @override
  String get metroVisualization => 'Візуалізація';

  @override
  String get metroDelayVisualEffects => 'Затримка візуальних ефектів';

  @override
  String get metroSpeedSelection => 'Вибір темпу';

  @override
  String get metroVibration => 'Вібрація';

  @override
  String get metroVibratingNotes => 'Вібрація на нотах';

  @override
  String get metroVibrationStrength => 'Сила вібрації';

  @override
  String get metroVibrationDelay => 'Затримка вібрації';

  @override
  String metroMilliseconds(int value) {
    return '$value мс';
  }

  @override
  String get metroSampleRate => 'Частота дискретизації';

  @override
  String get metroQueue => 'Буфер звуку';

  @override
  String get metroTranslations => 'Переклади';

  @override
  String get metroAudioApi => 'Аудіо API';
}
