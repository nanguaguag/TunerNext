// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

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
  String get windowingFunction => 'Оконная функция';

  @override
  String get windowHamming => 'Окно Хэмминга';

  @override
  String get windowHann => 'Окно Ханна';

  @override
  String get noWindow => 'Без оконной функции';

  @override
  String get appearance => 'Тема';

  @override
  String get darkAppearance => 'Тёмная тема';

  @override
  String get lightAppearance => 'Светлая тема';

  @override
  String get systemAppearance => 'Как в системе';

  @override
  String get darkAppearanceShort => 'Тёмная';

  @override
  String get lightAppearanceShort => 'Светлая';

  @override
  String get systemAppearanceShort => 'По умолчанию системы';

  @override
  String get settings => 'Настройки';

  @override
  String get overlap => 'Перекрытие окон';

  @override
  String get windowSize => 'Размер окна';

  @override
  String get minimumFrequency => 'Минимальная частота: ';

  @override
  String get pitchHistoryDuration => 'Длительность истории высоты';

  @override
  String get pitchHistoryNumFaultyValues => 'Переход к новой ноте';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'После $count схожих результатов',
      one: 'Сразу переходить к новому результату',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Скользящее среднее';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Усреднение по $count замерам',
      one: 'Без усреднения',
    );
    return '$_temp0';
  }

  @override
  String get about => 'О приложении';

  @override
  String aboutMessage(String version) {
    return 'Приложение Тюнер\nВерсия: $version\nЛицензия: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Сбросить все настройки';

  @override
  String get resetSettingsPrompt => 'Действительно сбросить все настройки?';

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get autocorrelation => 'автокорреляция';

  @override
  String get pitchHistory => 'история высоты';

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
  String get keepScreenOn => 'Не выключать экран';

  @override
  String get displayOnLockScreen => 'Показывать на экране блокировки';

  @override
  String get samples => 'отсчётов';

  @override
  String get scientificMode => 'Научный режим';

  @override
  String get toleranceInCents => 'Допуск';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Эксперт';

  @override
  String get basic => 'Основные';

  @override
  String get others => 'Прочее';

  @override
  String get chromatic => 'Хроматический';

  @override
  String get guitarEadgbe => '6-струнная гитара';

  @override
  String get bassEadg => '4-струнный бас';

  @override
  String get bassBeadg => '5-струнный бас';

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
  String get notation => 'Нотация';

  @override
  String get notationRegional => 'Региональная';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Сольфеджио';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Международная';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Скрипка';

  @override
  String get abort => 'Отмена';

  @override
  String get instrumentName => 'Название инструмента';

  @override
  String get addNote => 'Добавить ноту';

  @override
  String get deleteNote => 'Удалить ноту';

  @override
  String get latelyDetectedNotes => 'Недавно распознанные тоны';

  @override
  String get done => 'Готово';

  @override
  String get editInstrument => 'Редактировать инструмент';

  @override
  String get predefinedItems => 'По умолчанию';

  @override
  String get customItem => 'Свой';

  @override
  String fileEmpty(String filename) {
    return 'Файл пуст: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Недопустимый файл: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено элементов: $count',
      one: 'Удалён $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get pickIcon => 'Выбрать значок';

  @override
  String copyExtension(String name) {
    return '$name (копия)';
  }

  @override
  String get failedToArchiveItems => 'Не удалось записать элементы в файл';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запись элементов ($count) в \"$filename\".',
      one: 'Запись $count элемента в \"$filename\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Нет элементов для сохранения.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка инструментов: $count',
      one: 'Загрузка $count инструмента',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка темпераций: $count',
      one: 'Загрузка $count темперации',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка растянутых строев: $count',
      one: 'Загрузка $count растянутого строя',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Заменить текущий список';

  @override
  String get prependCurrentList => 'Добавить в начало списка';

  @override
  String get appendCurrentList => 'Добавить в конец списка';

  @override
  String get share => 'Поделиться';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправка элементов: $count',
      one: 'Отправка $count элемента',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Загрузить из файла';

  @override
  String get saveToDisk => 'Сохранить в файл';

  @override
  String get preferFlat => 'Предпочитать ♭ вместо ♯';

  @override
  String get violaCgda => 'Альт';

  @override
  String get celloCgda => 'Виолончель';

  @override
  String get doubleBassEadg => 'Контрабас';

  @override
  String get equalTemperament12 => 'Равномерная темперация';

  @override
  String equalTemperamentX(int divisions) {
    return 'Равномерная темперация $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нот на октаву',
      one: '$count нота на октаву',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Пифагоров строй';

  @override
  String get pythagoreanTuningAbbr => 'Пифагоров';

  @override
  String get pureTuning => 'Чистый строй';

  @override
  String get pureTuningDesc => 'Асимметричная 5-лимитная гамма';

  @override
  String get pureTuningAbbr => 'Чистый';

  @override
  String get quarterCommaMeanTone => 'Четвертькоммовый среднетоновый';

  @override
  String get quarterCommaMeanToneDesc => 'Чистые большие терции';

  @override
  String get quarterCommaMeanToneAbbr => '¼ коммы';

  @override
  String get thirdCommaMeanTone => 'Третькоммовый среднетоновый';

  @override
  String get thirdCommaMeanToneDesc => 'Чистые малые терции';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ коммы';

  @override
  String get fifthCommaMeanTone => 'Пятикоммовый среднетоновый';

  @override
  String get fifthCommaMeanToneDesc => 'Чистые диатонические полутоны';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ коммы';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Деления ¼ коммы';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Деления ⅓ коммы';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Иные деления ¼ коммы';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Септенарий';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Одна синтоническая комма';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Деления ½ синтонической коммы';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Деления ¼ синтонической коммы';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Для деревни, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Для малого города, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Для большого города, 1732';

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
  String get referenceFrequency => 'Опорная частота';

  @override
  String get referenceNote => 'Опорная нота';

  @override
  String get frequency => 'Частота';

  @override
  String get temperament => 'Темперация';

  @override
  String get rootNote => 'Основной тон';

  @override
  String get testTuning => 'Проверка строя';

  @override
  String get details => 'Подробности';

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
      'pC: Пифагорова комма, 531441⁄524288\nsC: Синтоническая комма, 81⁄80\nsch: Схизма, 32805⁄32768';

  @override
  String get circleOfFifths => 'Квинтовый круг';

  @override
  String get setDefault => 'Сбросить по умолчанию';

  @override
  String get acknowledged => 'Понятно';

  @override
  String get blackNightMode => 'Чисто чёрный фон в тёмной теме';

  @override
  String get systemColorAccents => 'Цветовые акценты системы';

  @override
  String get incorrectTemperament => 'Несовместимая темперация!';

  @override
  String get keySignatureSharp =>
      'Знаки при ключе: на один диез больше или на один бемоль меньше';

  @override
  String get keySignatureFlat =>
      'Знаки при ключе: на один бемоль больше или на один диез меньше';

  @override
  String get staffClef => 'Ключ';

  @override
  String get staffTargetShort => 'Цель';

  @override
  String get staffCurrentShort => 'Текущая';

  @override
  String get staffDeviationShort => 'Отклонение';

  @override
  String get staffClefGrand => 'Фортепиано (скрипичный и басовый)';

  @override
  String get staffClefTreble => 'Скрипичный ключ';

  @override
  String get staffClefTenor => 'Теноровый (октавный скрипичный)';

  @override
  String get staffClefBass => 'Басовый ключ';

  @override
  String get chromaticAsStaff => 'Хроматический тюнер на нотоносце';

  @override
  String get chromaticAsStaffSummary =>
      'Показывать целевую ноту на нотоносце вместо списка';

  @override
  String get ok => 'ОК';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Новая темперация требует корректировки опорной ноты!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Захват';

  @override
  String captureDuration(int seconds) {
    return 'Длительность захвата: $seconds с';
  }

  @override
  String get noCaptureDuration => 'Отключить захват';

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
  String get notationCarnatic => 'Карнатическая';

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
  String get notationHindustani => 'Хиндустани';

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
  String get notationByzantine => 'Византийская';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone =>
      'Расширенный ¼-коммовый среднетоновый';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Чистые большие терции, 15 нот';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Расш. ¼ коммы';

  @override
  String get sensitivity => 'Чувствительность';

  @override
  String get deleteItems => 'Удалить элементы';

  @override
  String get databaseEmptyShare => 'Нет элементов для отправки.';

  @override
  String get audioRecordPermissionRationale =>
      'Предоставьте доступ к микрофону для начала настройки.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Запись звука не поддерживается при текущих настройках (ошибка $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Нет доступа к микрофону. Возможно, он используется другим приложением.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Ошибка записи с микрофона (ошибка $error). Возможно, он используется другим приложением.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Запись WAV-файла: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Не удалось записать WAV-файл.';

  @override
  String get instruments => 'Инструменты';

  @override
  String get edit => 'Изменить';

  @override
  String get copy => 'Копировать';

  @override
  String get delete => 'Удалить';

  @override
  String get temperaments => 'Темперации';

  @override
  String get save => 'Сохранить';

  @override
  String get temperamentEditor => 'Изменить темперацию';

  @override
  String get noteNumber => 'Количество нот';

  @override
  String get centStr => 'цент';

  @override
  String get octaveOffset => 'Октавный сдвиг';

  @override
  String get ratio => 'отношение';

  @override
  String get temperamentName => 'Название темперации';

  @override
  String get temperamentAbbreviation => 'Сокращение';

  @override
  String get temperamentDescription => 'Описание';

  @override
  String get decreasingValueError => 'Значение должно быть больше предыдущего.';

  @override
  String get missingNoteName => 'Отсутствует название ноты.';

  @override
  String get missingValue => 'Отсутствует значение в центах или отношение.';

  @override
  String get duplicateNoteName => 'Повторяющееся название ноты.';

  @override
  String get invalidValue => 'Недопустимое значение.';

  @override
  String maximumValueExceeded(int max) {
    return 'Превышено максимальное значение $max.';
  }

  @override
  String get edoTemperaments => 'Равномерные темперации';

  @override
  String get otherTemperaments => 'Прочие темперации';

  @override
  String get customTemperaments => 'Пользовательские темперации';

  @override
  String get searchTemperamentsHint =>
      'Поиск темпераций (напр. 19-EDO, Чистый)...';

  @override
  String get notationVietnamese => 'Вьетнамская';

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
  String get useDefault => 'По умолчанию';

  @override
  String get detectFrequency => 'Определить частоту';

  @override
  String get stretch => 'Растяжение';

  @override
  String get stretchTuning => 'Растянутый строй';

  @override
  String get noStretchTuning => 'Без растянутого строя';

  @override
  String get stretchTuningOff => 'Растянутый строй отключён.';

  @override
  String get railsback => 'Рейлсбэк';

  @override
  String get railsbackDescription => 'Данные Рейлсбэка (среднее)';

  @override
  String get name => 'Название';

  @override
  String get description => 'Описание';

  @override
  String get stretchTuningEditor => 'Редактировать растянутый строй';

  @override
  String get stretchTuningInfo => 'Сведения о растянутом строе';

  @override
  String get stretchedFrequency => 'Растянутая частота';

  @override
  String get inputIsNoNumber => 'Ввод не является допустимым числом.';

  @override
  String get valueMustBeLargerZero => 'Значение должно быть больше нуля.';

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
    return 'Растянутые частоты должны строго возрастать (предыдущая: $prev Гц, текущая: $current Гц).';
  }

  @override
  String get octaveNotationScientific => 'Научная';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Гельмгольца';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Гельмгольца с цифрами';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Обозначение октав';

  @override
  String get language => 'Язык';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Системный по умолчанию';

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
  String get advancedAcousticDsp => 'Расширенный акустический DSP';

  @override
  String get pitchAlgorithm => 'Алгоритм определения высоты';

  @override
  String get pitchAlgorithmSummary =>
      'Выберите основной алгоритм отслеживания частоты (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Автокорреляция + Вокодер)';

  @override
  String get pitchAlgoClassicDescription =>
      'Базовый алгоритм, сочетающий временную автокорреляцию и фазовый вокодер БПФ.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Вокодер + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Комплексная 3-биновая интерполяция БПФ против фазовых скачков на высоких нотах.';

  @override
  String get pitchAlgoMpm => 'MPM (Метод Маклеода)';

  @override
  String get pitchAlgoMpmDescription =>
      'Нормированная функция квадрата разности (NSDF) для исключения октавных ошибок.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Двустороннее сопоставление гармоник с компенсацией негармоничности.';

  @override
  String get pitchAlgoPyin => 'pYIN (Вероятностное слежение)';

  @override
  String get pitchAlgoPyinDescription =>
      'Вероятностное многокандидатное слежение со сглаживанием во времени.';

  @override
  String get octaveJumpGate => 'Подавление октавных скачков при атаке';

  @override
  String get octaveJumpGateSummary =>
      'Подавляет кратковременные скачки на октаву в момент атаки.';

  @override
  String get medianFilter => 'Антиджиттерный медианный фильтр';

  @override
  String get medianFilterSummary =>
      'Применяет 3-точечный взвешенный медианный фильтр перед скользящим средним.';

  @override
  String get acousticWeighting => 'Акустическое взвешивание';

  @override
  String get acousticWeightingSummary =>
      'A-взвешивание ослабляет сетевой фон 50/60 Гц и низкочастотный шум.';

  @override
  String get acousticWeightingNone => 'Плоская (Без взвешивания)';

  @override
  String get acousticWeightingNoneDescription => 'Линейная АЧХ без фильтрации.';

  @override
  String get acousticWeightingA => 'A-взвешивание (Человеческий слух)';

  @override
  String get acousticWeightingADescription =>
      'Кривая МЭК 61672 A; сильно подавляет низкий гул и шум (Рекомендуется).';

  @override
  String get acousticWeightingC => 'C-взвешивание (Высокая громкость)';

  @override
  String get acousticWeightingCDescription =>
      'Стандартная кривая C для высоких уровней звукового давления.';

  @override
  String get instrumentTuner => 'Тюнер инструментов';

  @override
  String get scientificTuner => 'Научный тюнер';

  @override
  String get selectInstrument => 'Выбрать инструмент';

  @override
  String get referencePitchDialogTitle => 'Опорная частота A4 (Гц)';

  @override
  String get unlock => 'Разблокировать';

  @override
  String get retry => 'Повторить';

  @override
  String get dismiss => 'Закрыть';

  @override
  String get resetTo440hz => 'Сбросить на 440 Гц';

  @override
  String get exportWav => 'Экспорт WAV';

  @override
  String recordingExported(String filename) {
    return 'Запись экспортирована: $filename';
  }

  @override
  String get noRecordingData => 'Нет данных записи для экспорта';

  @override
  String exportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get restoreAutoDetection => 'Восстановить автоопределение';

  @override
  String lockedString(String note) {
    return 'Закреплённая струна: $note';
  }

  @override
  String get italian => 'Итальянский';

  @override
  String get russian => 'Русский';

  @override
  String get japanese => 'Японский';

  @override
  String get portuguese => 'Португальский';

  @override
  String get czech => 'Чешский';

  @override
  String get swedish => 'Шведский';

  @override
  String get spanish => 'Испанский';

  @override
  String get vietnamese => 'Вьетнамский';

  @override
  String get keepScreenOnDesc =>
      'Предотвращает отключение экрана во время настройки';

  @override
  String get toleranceDesc => 'Порог точности для зелёного индикатора';

  @override
  String get preferFlatDesc =>
      'Отображать знаки альтерации как бемоли (♭) вместо диезов';

  @override
  String get chromaticAsStaffDesc =>
      'Показывать нотный стан в хроматическом режиме';

  @override
  String get sensitivityDesc =>
      'Порог входного усиления для распознавания тона';

  @override
  String get octaveJumpGateDesc =>
      'Устраняет переходные удвоения гармоник при атаке';

  @override
  String get medianFilterDesc => 'Отфильтровывает одиночные аномальные выбросы';

  @override
  String get scientificModeDesc =>
      'Включить просмотр спектра БПФ и автокорреляции';

  @override
  String get numMovingAverageDesc =>
      'Количество кадров в буфере скользящего среднего';

  @override
  String get windowSizeDesc => 'Длина буфера анализа в отсчётах';

  @override
  String get pitchSearchFloor => 'Нижняя граница поиска';

  @override
  String get overlapDesc => 'Перекрытие последовательных окон анализа';

  @override
  String get pitchHistoryDurationDesc =>
      'Временной интервал на графике истории высоты';

  @override
  String get jumpToNewPitchDirect => 'Переключаться на новый тон мгновенно';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'После $count схожих результатов';
  }

  @override
  String get audioCaptureDesc => 'Объём буфера WAV (0 с отключает экспорт)';

  @override
  String get audioCaptureDisabled => 'Отключено';

  @override
  String get displayOnLockScreenDesc =>
      'Позволяет работать с тюнером на экране блокировки';

  @override
  String get resetAllSettingsDesc => 'Восстановить заводские параметры';

  @override
  String get aboutTunerDesc => 'Версия и технические характеристики';

  @override
  String get resetSettingsConfirmTitle => 'Сбросить настройки';

  @override
  String get resetSettingsConfirmMessage =>
      'Вы уверены, что хотите вернуть все настройки к значениям по умолчанию? Это действие необратимо.';

  @override
  String get algorithmMpmDesc =>
      'Высокая точность и надёжное подавление октавных сбоев.';

  @override
  String get algorithmTwmDesc =>
      'Гармоническое спектральное сопоставление для богатых обертонов.';

  @override
  String get algorithmClassicDesc =>
      'Автокорреляция БПФ с параболической аппроксимацией пика.';

  @override
  String get algorithmJacobsenDesc =>
      'Комплексная 3-биновая интерполяция фазового вокодера.';

  @override
  String get algorithmPyinDesc =>
      'Вероятностное отслеживание пути Витерби между кадрами.';

  @override
  String get weightingNone => 'Нет (Плоская)';

  @override
  String get weightingNoneDesc => 'Невзвешенный линейный частотный спектр.';

  @override
  String get windowingTophatDesc =>
      'Без оконного затухания (максимальное разрешение).';

  @override
  String get windowingHammingDesc =>
      'Умеренное подавление боковых лепестков (-42 дБ).';

  @override
  String get windowingHanningDesc =>
      'Плавное окно cos² с сильным затуханием боковых лепестков.';

  @override
  String get pureBlackOled => 'Чистый чёрный (OLED)';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get actions => 'Действия';

  @override
  String get searchStretchTuningsHint => 'Поиск растянутых строев...';

  @override
  String get deleteStretchTuning => 'Удалить растянутый строй';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get newStretchTuning => 'Новый растянутый строй';

  @override
  String get noStretchPointsDefined =>
      'Точки не заданы.\nНажмите +, чтобы добавить.';

  @override
  String get editStretchPoint => 'Изменить точку';

  @override
  String get addStretchPoint => 'Добавить точку';

  @override
  String get frequencyHz => 'Частота (Гц)';

  @override
  String get stretchCents => 'Растяжение (Центы)';

  @override
  String get frequencyMustBeIncreasing => 'Должно быть > предыдущей';

  @override
  String get createNewStretchTuning => 'Создать растянутый строй';

  @override
  String get predefinedSection => 'СТАНДАРТНЫЕ';

  @override
  String get customSection => 'ПОЛЬЗОВАТЕЛЬСКИЕ';

  @override
  String get searchInstruments => 'Поиск инструментов...';

  @override
  String get customInstruments => 'Пользовательские инструменты';

  @override
  String get predefinedInstruments => 'Стандартные инструменты';

  @override
  String get newInstrument => 'Новый инструмент';

  @override
  String get deleteInstrument => 'Удалить инструмент';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get instrumentNameEmpty => 'Название инструмента не может быть пустым';

  @override
  String get addString => 'Добавить струну';

  @override
  String get deleteString => 'Удалить струну';

  @override
  String get selectIcon => 'Выбрать значок';

  @override
  String get duplicate => 'Дублировать';

  @override
  String get guitarDropD => '6-струнная гитара (Drop D)';

  @override
  String get guitarDadgad => '6-струнная гитара (DADGAD)';

  @override
  String get guitarOpenD => '6-струнная гитара (Open D)';

  @override
  String get guitarOpenG => '6-струнная гитара (Open G)';

  @override
  String get banjo => '5-струнное банджо';

  @override
  String get mandolin => 'Мандолина';

  @override
  String get viola => 'Альт';

  @override
  String get uiSection => 'Интерфейс и внешний вид';

  @override
  String get waveformStrokeWidth => 'Толщина линии волны';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Толщина кривой высоты тона: $width px';
  }

  @override
  String get aboutApp => 'О программе';

  @override
  String get aboutAppSummary => 'Версия, репозиторий, лицензия и уведомления';

  @override
  String get appDescription =>
      'Высокоточный кроссплатформенный хроматический тюнер с современными DSP-алгоритмами и историческими темперациями.';

  @override
  String get version => 'Версия';

  @override
  String get sourceCode => 'Репозиторий исходного кода';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Лицензия';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Сторонние лицензии';

  @override
  String get thirdPartyLicensesSummary =>
      'Лицензии открытого ПО и уведомления об авторских правах';

  @override
  String get viewDetails => 'Подробнее';

  @override
  String get notationSettings => 'Система нотации';

  @override
  String get notationSettingsSummary =>
      'Соглашения об именах нот и стили октав';

  @override
  String get octaveNotation => 'Нотация октав';

  @override
  String get notationStandard => 'Стандартная (Региональная)';

  @override
  String get notationStandardDesc =>
      'Региональные названия (C, D, E, F, G, A, B/H в зависимости от языка)';

  @override
  String get notationInternationalDesc =>
      'Международные латинские названия с B (без H)';

  @override
  String get notationSolfegeDesc =>
      'Фиксированное сольфеджио (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Классическая южноиндийская нотация Свара (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Классическая североиндийская нотация Свара с Komal и Tivra';

  @override
  String get notationByzantineDesc =>
      'Традиционные византийские богослужебные названия (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Традиционные вьетнамские названия ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Научная (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Научная акустическая запись с целым номером октавы';

  @override
  String get octaveHelmholtz => 'Гельмгольца (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Классическая система Гельмгольца со штрихами и индексами';

  @override
  String get mpmParams => 'Параметры алгоритма MPM';

  @override
  String get mpmCutoffClarity => 'Порог чёткости';

  @override
  String get mpmCutoffClaritySummary =>
      'Порог нормированной квадратичной разности для периодичности';

  @override
  String get mpmPeakThresholdRatio => 'Отношение порога пика';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Доля максимума для принятия субгармонических пиков';

  @override
  String get twmParams => 'Параметры алгоритма TWM';

  @override
  String get twmMaxHarmonics => 'Макс. оцениваемых гармоник';

  @override
  String get twmMaxHarmonicsSummary =>
      'Количество гармонических пиков для сравнения с основным тоном';

  @override
  String get twmInharmonicity => 'Негармоничность струны (B)';

  @override
  String get twmInharmonicitySummary =>
      'Коэффициент дисперсии жёстких струн для фортепиано и клавесинов';

  @override
  String get twmMaxMismatchError => 'Макс. порог ошибки несоответствия';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Порог отклонения несовпадающих спектральных профилей';

  @override
  String get staffDisplaySettings => 'Параметры нотного стана';

  @override
  String get showStaffTargetNote => 'Показывать целевую ноту на стане';

  @override
  String get showStaffTargetNoteSummary =>
      'Отображать опорную ноту на классическом нотном стане';

  @override
  String get showStaffCurrentNote => 'Показывать текущую высоту на стане';

  @override
  String get showStaffCurrentNoteSummary =>
      'Отображать измеренную в реальном времени высоту на стане';

  @override
  String get information => 'Информация';

  @override
  String get importAndAnalyzeAudio => 'Импорт и анализ аудио';

  @override
  String get importAudioTitle => 'Импорт аудио для анализа';

  @override
  String get selectAudioSourcePrompt =>
      'Выберите источник аудио для офлайн-анализа:';

  @override
  String get chooseAudioFileTitle => 'Выбрать аудиофайл на устройстве...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Декодирование и анализ аудио...';

  @override
  String get audioDecodingNoticeTitle => 'Уведомление о декодировании аудио';

  @override
  String failedToLoadAudio(String error) {
    return 'Не удалось загрузить аудио: $error\n\nПоддерживаемые форматы: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Снимок WAV сохранён: $target ($bytes байт)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Пока нет записанного аудио для экспорта';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Не удалось сохранить снимок WAV: $error';
  }

  @override
  String get audioPitchAnalysis => 'Анализ высоты аудио';

  @override
  String get reanalyzeAudio => 'Повторный анализ аудио';

  @override
  String get analyze => 'Анализировать';

  @override
  String get changeAlgorithmWeighting => 'Сменить алгоритм / взвешивание';

  @override
  String get openAnotherAudioFile => 'Открыть другой аудиофайл';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Не удалось повторно проанализировать аудио: $error';
  }

  @override
  String get playAction => 'Воспроизвести';

  @override
  String get pauseAction => 'Пауза';

  @override
  String get muteAction => 'Без звука';

  @override
  String get unmuteAction => 'Включить звук';

  @override
  String framesCount(int count) {
    return '$count кадров';
  }

  @override
  String samplesCount(int count) {
    return '$count отсчётов';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Гамма: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Высокоточный акустический тюнер';

  @override
  String get scaleIntervals => 'Интервалы гаммы';

  @override
  String get noteColumn => 'Нота';

  @override
  String get centsColumn => 'Центы';

  @override
  String get ratioColumn => 'Отношение';

  @override
  String get centsOffsetColumn => 'Отклонение (центы)';

  @override
  String get scaleDegreeIntervalsCents => 'Интервалы ступеней гаммы (Центы)';

  @override
  String get harmonicFrequencyRatios => 'Гармонические отношения частот';

  @override
  String get commaLegend =>
      'PC = Пифагорова комма (531441/524288), SC = Синтоническая комма (81/80), S = Схизма (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Тоника: $root';
  }

  @override
  String get fifthColumn => 'Квинта';

  @override
  String get modificationColumn => 'Изменение';

  @override
  String get offsetColumn => 'Смещение';

  @override
  String fifthIndex(int index) {
    return 'Квинта $index';
  }

  @override
  String get closingGap => 'Замыкающий зазор';

  @override
  String get closingFifthFC => 'F – C (замыкающая)';

  @override
  String get importScl => 'Импорт .scl';

  @override
  String get exportScl => 'Экспорт .scl';

  @override
  String get exportSclTitle => 'Экспорт Scala (.scl)';

  @override
  String get newCustomTemperament => 'Новая пользовательская темперация';

  @override
  String get invalidSclFile => 'Недопустимый файл Scala (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Ошибка импорта .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Ошибка экспорта .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Удалить пользовательскую темперацию «$name»?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count ступеней на октаву';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Должно быть > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Изменить имя ноты #$index';
  }

  @override
  String get noteNameLabel => 'Название ноты';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Введите количество ступеней на октаву ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Введите число';

  @override
  String get invalidInteger => 'Недопустимое целое число';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Должно быть между $min и $max';
  }

  @override
  String get invalidStretchTuningFile => 'Недопустимый файл растянутого строя.';

  @override
  String importedStretchName(int index) {
    return 'Импортированный строй $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Ошибка импорта растянутых строев: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Ошибка экспорта растянутых строев: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Экспорт пользовательских растянутых строев';

  @override
  String get importStretchTunings => 'Импорт растянутых строев';

  @override
  String get frequencyRequired => 'Требуется частота';

  @override
  String get mustBePositiveNumber => 'Должно быть положительным числом';

  @override
  String get mustBeMax50000Hz => 'Должно быть <= 50000 Гц';

  @override
  String get frequencyAlreadyExists => 'Такая частота уже существует';

  @override
  String get stretchRequired => 'Требуется растяжение';

  @override
  String get mustBeValidNumber => 'Должно быть допустимым числом';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Должно быть от -1200 до +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Октава $octave';
  }

  @override
  String get standardPresets => 'Стандартные пресеты';

  @override
  String get preset440Concert => '440 Гц (Концертный)';

  @override
  String get preset442Symphony => '442 Гц (Симфонический)';

  @override
  String get preset415Baroque => '415 Гц (Барокко)';

  @override
  String get preset432Verdi => '432 Гц (Верди)';

  @override
  String get invalidNumberFormat => 'Недопустимый формат числа';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Частота должна быть больше нуля';

  @override
  String get invalidInstrumentFile => 'Недопустимый файл инструмента.';

  @override
  String failedToImportInstruments(String error) {
    return 'Ошибка импорта инструментов: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Ошибка экспорта инструментов: $error';
  }

  @override
  String get exportCustomInstruments => 'Экспорт пользовательских инструментов';

  @override
  String get importInstruments => 'Импорт инструментов';

  @override
  String get allSemitonesChromatic => 'Все полутоны (Хроматический)';

  @override
  String get customInstrumentDefaultName => 'Свой инструмент';

  @override
  String stringsPreviewCount(int count) {
    return 'Просмотр струн ($count струн)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Высота струны $index: $note';
  }

  @override
  String get accidentalLabel => 'Знак альтерации: ';

  @override
  String get naturalAccidental => 'Бекар (♮)';

  @override
  String get sharpAccidental => 'Диез (♯)';

  @override
  String get flatAccidental => 'Бемоль (♭)';

  @override
  String get octaveLabel => 'Октава: ';

  @override
  String get selectClef => 'Выбрать ключ';

  @override
  String get microphoneSilentMuted =>
      'Микрофонный вход без звука (проверьте переключатель).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Доступ к микрофону отклонён навсегда. Откройте Настройки.';

  @override
  String get temperamentEditorTitle => 'Редактор темперации';

  @override
  String get numberOfNotesTitle => 'Количество нот';

  @override
  String get deleteLabel => 'Удалить';

  @override
  String get editLabel => 'Изменить';

  @override
  String get oscilloscope => 'Осциллограф';

  @override
  String get shareFile => 'Поделиться';

  @override
  String failedToShare(String error) {
    return 'Не удалось поделиться: $error';
  }

  @override
  String get showQuickSettingsBar => 'Показывать нижнюю панель';

  @override
  String get showQuickSettingsBarDesc =>
      'Показывать внизу быстрый доступ к эталонной ноте, темперации, знакам альтерации и растянутому строю';

  @override
  String get scientificSections => 'Разделы научного тюнера';

  @override
  String get scientificSectionsDesc =>
      'Включение и изменение порядка панелей в научном тюнере';

  @override
  String get scientificSectionSpectrum => 'Спектр частот (БПФ)';

  @override
  String get scientificSectionAutocorrelation => 'Автокорреляция / Осциллограф';

  @override
  String get scientificSectionPitchHistory => 'История высоты тона';

  @override
  String get scientificSectionNoteStaff => 'Нотный стан';

  @override
  String get microphoneAccessTitle => 'Доступ к микрофону';

  @override
  String get insufficientAudioForPitch =>
      'Недостаточно аудиоданных для анализа высоты тона.';

  @override
  String get playbackUnavailable =>
      'Воспроизведение недоступно. Вы по-прежнему можете просмотреть анализ.';

  @override
  String get scrollStringsToCenter => 'Переместить список струн к центру';

  @override
  String get scrollToNextMatchingString =>
      'Перейти к следующей подходящей струне';

  @override
  String get pitchHistoryNoteSpacing => 'Интервал графика высоты тона';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Настроить вертикальный интервал между нотами на графике';

  @override
  String get pitchHistoryExponentialScale =>
      'Истинная шкала высоты (экспоненциальная)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Линейная ось частот, при которой интервал между нотами растет экспоненциально';

  @override
  String get metroAppName => 'Метроном';

  @override
  String get metroSpeed => 'Скорость';

  @override
  String get metroBeatNote => 'Единица счёта';

  @override
  String get metroSixteenth => 'Шестнадцатая';

  @override
  String get metroEighth => 'Восьмая';

  @override
  String get metroQuarter => 'Четверть';

  @override
  String get metroBeatsPerMinute => 'Ударов в минуту';

  @override
  String get metroSound => 'Звук';

  @override
  String get metroNoteValue => 'Длительность ноты';

  @override
  String get metroRhythm => 'Ритм';

  @override
  String get metroSpeedIncrement => 'Увеличение скорости';

  @override
  String get metroSpeedLimits => 'Ограничение скорости';

  @override
  String get metroMinimumSpeed => 'Минимальная скорость';

  @override
  String get metroMaximumSpeed => 'Максимальная скорость';

  @override
  String get metroSpeedChangingSensitivity =>
      'Чувствительность к изменению скорости';

  @override
  String get metroTapIn => 'Задать темп';

  @override
  String get metroAlternate => 'Чередование';

  @override
  String get metroBounce => 'Отскок';

  @override
  String get metroBlink => 'Мерцание';

  @override
  String get metroTickVisualization => 'Визуализация тиканья';

  @override
  String get metroMinimize => 'Минимизировать';

  @override
  String get metroMaximize => 'Максимизировать';

  @override
  String get metroOff => 'Выкл';

  @override
  String metroLineN(int count) {
    return 'Линия $count';
  }

  @override
  String get metroAddNoteline => 'Добавить нотную строку';

  @override
  String metroNSelected(int count) {
    return '$count выбраны';
  }

  @override
  String get metroReset => 'Сброс';

  @override
  String get metroVolume => 'Громкость';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Громкость, $percent %';
  }

  @override
  String get metroMoveLeft => 'Переместить влево';

  @override
  String get metroMoveRight => 'Переместить вправо';

  @override
  String get metroMoveDown => 'Переместить вниз';

  @override
  String get metroMoveUp => 'Переместить вверх';

  @override
  String get metroBaseDrum => 'Бас-барабан';

  @override
  String get metroSnare => 'Малый барабан';

  @override
  String get metroSticks => 'Палочки';

  @override
  String get metroWoodblock => 'Вудблок';

  @override
  String get metroClaves => 'Клавес';

  @override
  String get metroHihat => 'Хай-хэт';

  @override
  String get metroNoteRest => 'Пауза';

  @override
  String get metroPlaybackError =>
      'Не удалось запустить метроном. Повторите попытку.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шагов на см',
      many: '$count шагов на см',
      few: '$count шага на см',
      one: '$count шаг на см',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Выбрать строку или снять выделение';

  @override
  String get metroSaveError => 'Не удалось сохранить настройки метронома.';

  @override
  String get metroTuning => 'Настройка';

  @override
  String get metroAddEffect => 'Добавить эффект';

  @override
  String get metroRandomMute => 'Случайное приглушение';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Случайное приглушение, $percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Вероятность приглушения звука: $percent %';
  }

  @override
  String get metroNotesAlwaysMuted => 'Ноты всегда приглушены';

  @override
  String get metroNoNotesMuted => 'Ноты никогда не приглушаются';

  @override
  String get metroStartAtNthCycle => 'Начать с цикла';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Начать с цикла: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Значение должно быть больше нуля.';

  @override
  String get metroModifyBpm => 'Изменить темп';

  @override
  String get metroChangeBy => 'Изменить на';

  @override
  String get metroEvery => 'Каждые';

  @override
  String get metroCycles => 'циклов';

  @override
  String get metroStopAt => 'Остановиться на';

  @override
  String get metroStopPlaybackAtLimit => 'Остановить при достижении предела';

  @override
  String get metroPlaybackStopsAtLimit =>
      'Воспроизведение остановится при достижении предела';

  @override
  String get metroLimitReached => 'Предел достигнут';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Остановиться на $limit уд/мин';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta уд/мин каждые $count циклов',
      few: '$delta уд/мин каждые $count цикла',
      one: '$delta уд/мин каждый $count цикл',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Изменение ($delta уд/мин) не кратно заданному шагу ($step уд/мин). Темп будет округлён.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Предел ($limit уд/мин) вне заданного диапазона ($minimum–$maximum уд/мин) и не будет достигнут.';
  }

  @override
  String get metroStopPlayback => 'Остановка воспроизведения';

  @override
  String get metroCyclesUntilStop => 'Циклы до остановки';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Циклы до остановки: $count';
  }

  @override
  String get metroTapAutoStart => 'Автозапуск';

  @override
  String get metroPlayAfterTaps => 'Число нажатий до запуска';

  @override
  String metroTapCount(int count) {
    return 'Задать темп ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запуск после $count нажатий',
      one: 'Запуск после $count нажатия',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Для точности нажимайте дальше ($count)';
  }

  @override
  String get metroStopwatch => 'Секундомер';

  @override
  String get metroTakeTime => 'Засекать время';

  @override
  String get metroCountBars => 'Считать такты';

  @override
  String get metroCountBeats => 'Считать доли';

  @override
  String metroTimeInterval(String seconds) {
    return 'Интервал: $seconds с';
  }

  @override
  String get metroSecondsWord => 'секунд';

  @override
  String get metroBars => 'тактов';

  @override
  String get metroBeats => 'долей';

  @override
  String metroSeconds(String seconds) {
    return '$seconds с';
  }

  @override
  String get metroScene => 'Сцена';

  @override
  String get metroScenes => 'Сцены';

  @override
  String get metroSceneName => 'Имя сцены';

  @override
  String get metroSaveScene => 'Сохранить сцену';

  @override
  String get metroSaveAs => 'Сохранить как …';

  @override
  String get metroEditScene => 'Редактировать сцену';

  @override
  String get metroCopyScene => 'Копировать сцену';

  @override
  String get metroNewScene => 'Новая';

  @override
  String get metroNoScenes => 'В настоящее время сохраненных сцен нет.';

  @override
  String get metroCompactView => 'Компактный вид';

  @override
  String get metroDetailedView => 'Детальный просмотр';

  @override
  String get metroFollowTheme => 'Как на главном экране';

  @override
  String get metroPreviousScene => 'Предыдущая сцена';

  @override
  String get metroNextScene => 'Следующая сцена';

  @override
  String metroLoadScenes(int count) {
    return 'Загружено сцен: $count';
  }

  @override
  String get metroShareScenes => 'Поделиться';

  @override
  String get metroExportScenes => 'Сохранить в файл';

  @override
  String get metroImportScenes => 'Загрузить из файла';

  @override
  String get metroNoScenesToSave => 'Нет элементов для сохранения.';

  @override
  String get metroNoScenesToShare => 'Нет элементов для отправки.';

  @override
  String get metroSceneWriteFailed => 'Не удалось записать элементы в файл';

  @override
  String get metroSounds => 'Звуки';

  @override
  String get metroPercussion => 'Ударные';

  @override
  String get metroSineWaves => 'Синусоидальные волны';

  @override
  String get metroSoundEditor => 'Редактор звуков';

  @override
  String get metroChooseSound => 'Выбрать звук';

  @override
  String get metroOpenFile => 'Открыть файл';

  @override
  String get metroBuiltInSound => 'Выбрать встроенный звук';

  @override
  String get metroBankName => 'Название банка звуков';

  @override
  String get metroCopyNoun => 'Копия';

  @override
  String get metroSine => 'Синусоида';

  @override
  String get metroDuration => 'Длительность';

  @override
  String get metroSoundLoading => 'Загрузка…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Сокращено до $seconds с.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Импортировано $seconds с.';
  }

  @override
  String get metroSoundFailed => 'Не удалось загрузить файл.';

  @override
  String get metroVibrationDuration => 'Длительность вибрации';

  @override
  String get metroAudition => 'Прослушать звук';

  @override
  String get metroCreateBank => 'Создать банк звуков';

  @override
  String get metroVisualization => 'Визуализация';

  @override
  String get metroDelayVisualEffects => 'Задержка визуальных эффектов';

  @override
  String get metroSpeedSelection => 'Выбор темпа';

  @override
  String get metroVibration => 'Вибрация';

  @override
  String get metroVibratingNotes => 'Вибрация на нотах';

  @override
  String get metroVibrationStrength => 'Сила вибрации';

  @override
  String get metroVibrationDelay => 'Задержка вибрации';

  @override
  String metroMilliseconds(int value) {
    return '$value мс';
  }

  @override
  String get metroSampleRate => 'Частота дискретизации';

  @override
  String get metroQueue => 'Буфер звука';

  @override
  String get metroTranslations => 'Переводы';

  @override
  String get metroAudioApi => 'Аудио API';
}
