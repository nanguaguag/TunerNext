// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => '调音器';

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
  String get windowingFunction => '窗函数';

  @override
  String get windowHamming => '汉明窗';

  @override
  String get windowHann => '汉恩窗';

  @override
  String get noWindow => '不使用窗函数';

  @override
  String get appearance => '主题';

  @override
  String get darkAppearance => '暗色外观';

  @override
  String get lightAppearance => '亮色外观';

  @override
  String get systemAppearance => '跟随系统设置';

  @override
  String get darkAppearanceShort => '深色';

  @override
  String get lightAppearanceShort => '浅色';

  @override
  String get systemAppearanceShort => '跟随系统';

  @override
  String get settings => '设置';

  @override
  String get overlap => '窗重叠';

  @override
  String get windowSize => '窗大小';

  @override
  String get minimumFrequency => '最低频率：';

  @override
  String get pitchHistoryDuration => '音高历史持续时间';

  @override
  String get pitchHistoryNumFaultyValues => '跳转到新的音高';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '连续检测到 $count 次相似音高后跳转',
      one: '直接跳转到新音高结果',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => '移动平均';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '对连续 $count 次音高结果取移动平均',
      one: '不进行平滑平均',
    );
    return '$_temp0';
  }

  @override
  String get about => '关于';

  @override
  String aboutMessage(String version) {
    return 'Tuner app\n版本：$version\n许可证：GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => '重置所有设置';

  @override
  String get resetSettingsPrompt => '你确定要重置所有设置吗？';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get autocorrelation => '自相关';

  @override
  String get pitchHistory => '音高历史记录';

  @override
  String get spectrum => '频谱';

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
  String get keepScreenOn => '保持屏幕打开';

  @override
  String get displayOnLockScreen => '锁屏上显示';

  @override
  String get samples => '采样';

  @override
  String get scientificMode => '科学模式';

  @override
  String get toleranceInCents => '容限';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => '专家';

  @override
  String get basic => '基础';

  @override
  String get others => '其它';

  @override
  String get chromatic => '半音阶';

  @override
  String get guitarEadgbe => '六弦吉他';

  @override
  String get bassEadg => '四弦贝斯';

  @override
  String get bassBeadg => '五弦贝斯';

  @override
  String get ukuleleGcea => '尤克里里';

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
  String get notation => '记谱法';

  @override
  String get notationRegional => '默认';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => '唱名法';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => '国际标准';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => '小提琴';

  @override
  String get abort => '中止';

  @override
  String get instrumentName => '乐器名称';

  @override
  String get addNote => '添加音符';

  @override
  String get deleteNote => '删除音符';

  @override
  String get latelyDetectedNotes => '最近检测的音调';

  @override
  String get done => '完成';

  @override
  String get editInstrument => '编辑乐器';

  @override
  String get predefinedItems => '默认';

  @override
  String get customItem => '自定义';

  @override
  String fileEmpty(String filename) {
    return '文件为空：$filename';
  }

  @override
  String fileInvalid(String filename) {
    return '文件无效：$filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已删除 $count 个项目',
      one: '已删除 $count 个项目',
    );
    return '$_temp0';
  }

  @override
  String get undo => '撤销';

  @override
  String get pickIcon => '选取图标';

  @override
  String copyExtension(String name) {
    return '$name（副本）';
  }

  @override
  String get failedToArchiveItems => '无法将乐器写入文件';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在将 $count 个项目保存至 \"$filename\"',
      one: '正在将 $count 个项目保存至 \"$filename\"',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => '没有可以保存的乐器。';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在加载 $count 种乐器',
      one: '正在加载 $count 种乐器',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在加载 $count 个律制',
      one: '',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在加载 $count 个延展调音预设',
      one: '正在加载 $count 个延展调音预设',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => '替换当前列表';

  @override
  String get prependCurrentList => '在当前列表之前添加';

  @override
  String get appendCurrentList => '在当前列表之后添加';

  @override
  String get share => '分享乐器';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在分享 $count 个项目',
      one: '',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => '从文件加载乐器';

  @override
  String get saveToDisk => '保存乐器到文件';

  @override
  String get preferFlat => '倾向使用 \\u266D 而非 \\u266F';

  @override
  String get violaCgda => '中提琴';

  @override
  String get celloCgda => '大提琴';

  @override
  String get doubleBassEadg => '低音提琴';

  @override
  String get equalTemperament12 => '十二平均律';

  @override
  String equalTemperamentX(int divisions) {
    return '$divisions 平均律';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每个八度包含 $count 个音符',
      one: '每个八度包含 $count 个音符',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => '毕达哥拉斯音律 (五度相生律)';

  @override
  String get pythagoreanTuningAbbr => '毕达哥拉斯律';

  @override
  String get pureTuning => '纯律 (五极限自然纯律)';

  @override
  String get pureTuningDesc => '五极限非对称纯律，纯正纯三度与纯五度';

  @override
  String get pureTuningAbbr => '纯律';

  @override
  String get quarterCommaMeanTone => '¼ 常见中庸全音律';

  @override
  String get quarterCommaMeanToneDesc => '纯大三度音程调律';

  @override
  String get quarterCommaMeanToneAbbr => '¼ 中庸全音律';

  @override
  String get thirdCommaMeanTone => '⅓ 常见中庸全音律';

  @override
  String get thirdCommaMeanToneDesc => '纯小三度音程调律';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ 中庸全音律';

  @override
  String get fifthCommaMeanTone => '⅕ 常见中庸全音律';

  @override
  String get fifthCommaMeanToneDesc => '纯自然半音调律';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ 中庸全音律';

  @override
  String get werckmeisterIii => '韦克迈斯特第 III 律制';

  @override
  String get werckmeisterIiiDesc => '¼ 音差分割良律';

  @override
  String get werckmeisterIiiAbbr => '韦克迈斯特 III';

  @override
  String get werckmeisterIv => '韦克迈斯特第 IV 律制';

  @override
  String get werckmeisterIvDesc => '⅓ 音差分割良律';

  @override
  String get werckmeisterIvAbbr => '韦克迈斯特 IV';

  @override
  String get werckmeisterV => '韦克迈斯特第 V 律制';

  @override
  String get werckmeisterVDesc => '其他 ¼ 音差分割良律';

  @override
  String get werckmeisterVAbbr => '韦克迈斯特 V';

  @override
  String get werckmeisterVi => '韦克迈斯特第 VI 律制 (七分律)';

  @override
  String get werckmeisterViDesc => '七分等分分割律';

  @override
  String get werckmeisterViAbbr => '韦克迈斯特 VI';

  @override
  String get kirnberger1 => '柯恩伯格第 I 律制';

  @override
  String get kirnberger1Desc => '含一个单音差调律';

  @override
  String get kirnberger1Abbr => '柯恩伯格 I';

  @override
  String get kirnberger2 => '柯恩伯格第 II 律制';

  @override
  String get kirnberger2Desc => '½ 双音差分割调律';

  @override
  String get kirnberger2Abbr => '柯恩伯格 II';

  @override
  String get kirnberger3 => '柯恩伯格第 III 律制';

  @override
  String get kirnberger3Desc => '¼ 常见音差分割调律';

  @override
  String get kirnberger3Abbr => '柯恩伯格 III';

  @override
  String get neidhardt1 => '诺伊哈特第 1 律制';

  @override
  String get neidhardt1Desc => '乡村环境调律，1732';

  @override
  String get neidhardt1Abbr => '诺伊哈特 1';

  @override
  String get neidhardt2 => '诺伊哈特第 2 律制';

  @override
  String get neidhardt2Desc => '城镇环境调律，1732';

  @override
  String get neidhardt2Abbr => '诺伊哈特 2';

  @override
  String get neidhardt3 => '诺伊哈特第 3 律制';

  @override
  String get neidhardt3Desc => '大都市环境调律，1732';

  @override
  String get neidhardt3Abbr => '诺伊哈特 3';

  @override
  String get valotti => '瓦洛蒂律制';

  @override
  String get valottiAbbr => '瓦洛蒂';

  @override
  String get young2 => '杨氏第 2 律制';

  @override
  String get young2Abbr => '杨氏 2';

  @override
  String get referenceFrequency => '基准频率';

  @override
  String get referenceNote => '基准音符';

  @override
  String get frequency => '频率';

  @override
  String get temperament => '调律';

  @override
  String get rootNote => '主音';

  @override
  String get testTuning => '测试调音';

  @override
  String get details => '详细信息';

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
      'pC: 毕氏音差 (Pythagorean Comma), 531441⁄524288\nsC: 联音音差 (Syntonic Comma), 81⁄80\nsch: 缓音差 (Schisma), 32805⁄32768';

  @override
  String get circleOfFifths => '五度圈';

  @override
  String get setDefault => '重置为默认';

  @override
  String get acknowledged => '知道了';

  @override
  String get blackNightMode => '深色模式下启用纯黑背景';

  @override
  String get systemColorAccents => '来自系统的强调色';

  @override
  String get incorrectTemperament => '不兼容的音律！';

  @override
  String get keySignatureSharp => '调号：增加一个升号或减少一个降号';

  @override
  String get keySignatureFlat => '调号：增加一个降号或减少一个升号';

  @override
  String get staffClef => '谱号';

  @override
  String get staffTargetShort => '目标';

  @override
  String get staffCurrentShort => '当前';

  @override
  String get staffDeviationShort => '偏差';

  @override
  String get staffClefGrand => '大谱表 (高低音谱表)';

  @override
  String get staffClefTreble => '高音谱号 (G 谱号)';

  @override
  String get staffClefTenor => '次中音谱号 (C 谱号)';

  @override
  String get staffClefBass => '低音谱号 (F 谱号)';

  @override
  String get chromaticAsStaff => '半音阶调音器五线谱显示';

  @override
  String get chromaticAsStaffSummary => '在五线谱上显示目标音符，而非展示所有音符列表';

  @override
  String get ok => '确定';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote => '新的音调需要调整基准音符！';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => '捕捉';

  @override
  String captureDuration(int seconds) {
    return '捕捉时长：$seconds 秒';
  }

  @override
  String get noCaptureDuration => '禁用捕捉';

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
  String get notationCarnatic => '卡纳提克记谱法';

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
  String get notationHindustani => '印度斯坦记谱法';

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
  String get notationByzantine => '拜占庭记谱法';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => '扩展 ¼ 常见中庸全音律';

  @override
  String get extendedQuarterCommaMeanToneDesc => '纯大三度音程，包含 15 个音级';

  @override
  String get extendedQuarterCommaMeanToneAbbr => '¼ 半音音程';

  @override
  String get sensitivity => '灵敏度';

  @override
  String get deleteItems => '删除项目';

  @override
  String get databaseEmptyShare => '暂无可以分享的乐器项目。';

  @override
  String get audioRecordPermissionRationale => '请授予麦克风录音权限以启动调音分析。';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return '当前设置不支持当前音频缓冲区大小 (错误代码 $error)。';
  }

  @override
  String get soundSourceMicrophoneUnavailable => '无法访问麦克风设备，可能正被其他应用程序独占占用。';

  @override
  String soundSourceReadFailed(int error) {
    return '从麦克风读取音频数据失败 (错误代码 $error)，可能已被系统中断或被其他应用占用。';
  }

  @override
  String writingWaveFile(String filename) {
    return '正在保存音频文件：$filename';
  }

  @override
  String get failedWritingWaveFile => '音频文件保存失败。';

  @override
  String get instruments => '乐器管理';

  @override
  String get edit => '编辑';

  @override
  String get copy => '复制';

  @override
  String get delete => '删除';

  @override
  String get temperaments => '历史与现代律制';

  @override
  String get save => '保存';

  @override
  String get temperamentEditor => '编辑音律';

  @override
  String get noteNumber => '音符数量';

  @override
  String get centStr => '音分';

  @override
  String get octaveOffset => '八度偏移';

  @override
  String get ratio => '音程比率';

  @override
  String get temperamentName => '律制名称';

  @override
  String get temperamentAbbreviation => '律制缩写';

  @override
  String get temperamentDescription => '律制描述';

  @override
  String get decreasingValueError => '数值必须严格大于前一个音级值。';

  @override
  String get missingNoteName => '缺少音符名称。';

  @override
  String get missingValue => '缺少音分或比率数值。';

  @override
  String get duplicateNoteName => '音符名称重复。';

  @override
  String get invalidValue => '无效的数值格式。';

  @override
  String maximumValueExceeded(int max) {
    return '超出最大允许值 $max。';
  }

  @override
  String get edoTemperaments => '平均律体系 (EDO)';

  @override
  String get otherTemperaments => '历史名律与其他律制';

  @override
  String get customTemperaments => '自定义律制';

  @override
  String get searchTemperamentsHint => '搜索律制（例如 19-EDO、纯律）...';

  @override
  String get notationVietnamese => '越南记谱法';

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
  String get useDefault => '恢复默认';

  @override
  String get detectFrequency => '检测基频';

  @override
  String get stretch => '延展';

  @override
  String get stretchTuning => '延展调音';

  @override
  String get noStretchTuning => '无延展调音';

  @override
  String get stretchTuningOff => '延展调音已关闭。';

  @override
  String get railsback => '雷尔斯贝克曲线 (Railsback)';

  @override
  String get railsbackDescription => '雷尔斯贝克钢琴声学校准曲线 (平均统计值)';

  @override
  String get name => '名称';

  @override
  String get description => '说明描述';

  @override
  String get stretchTuningEditor => '延展调音编辑器';

  @override
  String get stretchTuningInfo => '延展调音信息';

  @override
  String get stretchedFrequency => '延展后频率';

  @override
  String get inputIsNoNumber => '输入内容非有效数字格式。';

  @override
  String get valueMustBeLargerZero => '数值必须大于零。';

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
    return '拉伸频率必须严格递增（上一个值：$prev Hz，当前值：$current Hz）。';
  }

  @override
  String get octaveNotationScientific => '科学记谱法 (C4, A4)';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => '亥姆霍兹记谱法 (c\'\'\', a\'\')';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => '亥姆霍兹数字记谱法 (c1, a1)';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => '八度记谱符号体系';

  @override
  String get language => '语言';

  @override
  String get english => 'English (英文)';

  @override
  String get german => 'Deutsch (德文)';

  @override
  String get systemDefault => '跟随系统默认';

  @override
  String get french => 'Français (法文)';

  @override
  String get hungarian => 'Magyar (匈牙利文)';

  @override
  String get polish => 'Polski (波兰文)';

  @override
  String get ukrainian => 'Українська';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get romanian => 'Română (罗马尼亚文)';

  @override
  String get advancedAcousticDsp => '进阶声学实验室 (DSP)';

  @override
  String get pitchAlgorithm => '音高检测核心算法';

  @override
  String get pitchAlgorithmSummary =>
      '选择底层基频检测与追踪引擎（经典算法、MPM、TWM、pYIN、Jacobsen 混合）';

  @override
  String get pitchAlgoClassic => '经典算法 (自相关 + 相位声码器)';

  @override
  String get pitchAlgoClassicDescription =>
      '原版基线算法。结合时域自相关与频域 FFT 相位插值，适合平稳周期信号。';

  @override
  String get pitchAlgoHybrid => 'Jacobsen 混合算法 (复数谱插值)';

  @override
  String get pitchAlgoHybridDescription =>
      '基于 Jacobsen 3 点复数谱插值优化频域峰值，彻底消除高频整数谱峰切换时的相位震荡。';

  @override
  String get pitchAlgoMpm => 'MPM 算法 (McLeod Pitch Method)';

  @override
  String get pitchAlgoMpmDescription =>
      '归一化差分函数 (NSDF) 配合首峰门限裁决。专克小提琴与笛管的八度倍频翻转，清晰度极高。';

  @override
  String get pitchAlgoTwm => 'TWM 算法 (双向失配谐波匹配)';

  @override
  String get pitchAlgoTwmDescription =>
      '频域谐波双向误差评估并内置弦刚度非谐波性补偿。擅长基频缺失、低音厚弦及共鸣箱丰富乐器。';

  @override
  String get pitchAlgoPyin => 'pYIN 算法 (概率时序连续性追踪)';

  @override
  String get pitchAlgoPyinDescription =>
      '多候选概率采样与 HMM 状态平滑。小提琴快速运弓与弱信号下轨迹极为平顺稳定。';

  @override
  String get octaveJumpGate => '起音八度防飞门限';

  @override
  String get octaveJumpGateSummary => '抑制小提琴等运弓接触瞬间摩擦杂音导致的音高倍频跳跃，杜绝指示圆点飞出屏幕';

  @override
  String get medianFilter => '高把位加权中值防抖';

  @override
  String get medianFilterSummary => '拉奏高音时滤除因采样点离散误差引起的上下剧烈抖动，零时延保持跟手度';

  @override
  String get acousticWeighting => '人耳声学计权滤波';

  @override
  String get acousticWeightingSummary =>
      '启用 A 计权模拟人耳听觉特性，大幅衰减 50Hz 市电工频与环境低频底噪，静音更稳定';

  @override
  String get acousticWeightingNone => '平直（无计权）';

  @override
  String get acousticWeightingNoneDescription => '平直频响，不对各频段做声学校准。';

  @override
  String get acousticWeightingA => 'A 计权（推荐：模拟人耳，滤除底噪）';

  @override
  String get acousticWeightingADescription =>
      '遵循 IEC 61672 标准模拟人耳听觉特性，大幅衰减 50/60Hz 工频底噪与风噪（推荐）。';

  @override
  String get acousticWeightingC => 'C 计权';

  @override
  String get acousticWeightingCDescription => '标准 C 计权曲线，适用于较高声压级的大音量声学环境。';

  @override
  String get instrumentTuner => '乐器调音';

  @override
  String get scientificTuner => '科学调音';

  @override
  String get selectInstrument => '选择乐器定弦';

  @override
  String get referencePitchDialogTitle => 'A4 基准参考音高 (Hz)';

  @override
  String get unlock => '解锁';

  @override
  String get retry => '重试';

  @override
  String get dismiss => '忽略';

  @override
  String get resetTo440hz => '重置 440 Hz';

  @override
  String get exportWav => '导出 WAV';

  @override
  String recordingExported(String filename) {
    return '录音已导出: $filename';
  }

  @override
  String get noRecordingData => '暂无可导出的录音数据';

  @override
  String exportFailed(String error) {
    return '导出失败: $error';
  }

  @override
  String get restoreAutoDetection => '恢复自动识别';

  @override
  String lockedString(String note) {
    return '已锁定琴弦: $note';
  }

  @override
  String get italian => '意大利语';

  @override
  String get russian => '俄语';

  @override
  String get japanese => '日语';

  @override
  String get portuguese => '葡萄牙语';

  @override
  String get czech => '捷克语';

  @override
  String get swedish => '瑞典语';

  @override
  String get spanish => '西班牙语';

  @override
  String get vietnamese => '越南语';

  @override
  String get keepScreenOnDesc => '调音过程中保持屏幕常亮';

  @override
  String get toleranceDesc => '指示调准状态的绿色音分容差阈值';

  @override
  String get preferFlatDesc => '变音记号优先显示为降号 (♭) 而非升号 (♯)';

  @override
  String get chromaticAsStaffDesc => '在十二平均律半音模式下显示五线谱';

  @override
  String get sensitivityDesc => '音高检测的声音输入灵敏度门限';

  @override
  String get octaveJumpGateDesc => '抑制弦乐起奏摩擦导致的瞬态八度跳变';

  @override
  String get medianFilterDesc => '滤除单帧瞬态异常毛刺';

  @override
  String get scientificModeDesc => '开启 FFT 频谱与自相关曲线分析视图';

  @override
  String get numMovingAverageDesc => '多缓冲离群点平滑器的移动平均抽头数';

  @override
  String get windowSizeDesc => '音频分析时窗样本长度';

  @override
  String get pitchSearchFloor => '搜索下限';

  @override
  String get overlapDesc => '连续音频分析帧之间的重叠率';

  @override
  String get pitchHistoryDurationDesc => '音高历史波形图展示的时间窗口';

  @override
  String get jumpToNewPitchDirect => '直接跳转到新识别的音高';

  @override
  String jumpToNewPitchMultiple(int count) {
    return '连续出现 $count 次相同音高后才切换';
  }

  @override
  String get audioCaptureDesc => 'WAV 音频导出缓冲时长（0秒关闭导出按钮）';

  @override
  String get audioCaptureDisabled => '已禁用';

  @override
  String get displayOnLockScreenDesc => '允许调音器在锁屏界面上方显示';

  @override
  String get resetAllSettingsDesc => '恢复出厂默认设置参数';

  @override
  String get aboutTunerDesc => '版本信息与软件说明';

  @override
  String get resetSettingsConfirmTitle => '重置设置';

  @override
  String get resetSettingsConfirmMessage => '确定要将所有设置恢复为出厂默认值吗？此操作无法撤销。';

  @override
  String get algorithmMpmDesc => '高精度，针对琴弦起奏八度跳变具备强鲁棒性抑制。';

  @override
  String get algorithmTwmDesc => '双向失配频谱谐波匹配，攻克琴弦非谐性与缺失基频。';

  @override
  String get algorithmClassicDesc => '基于 FFT 的经典自相关与抛物线极值拟合。';

  @override
  String get algorithmJacobsenDesc => '复数 3-bin Jacobsen 二次插值与相位声码器展开。';

  @override
  String get algorithmPyinDesc => '隐马尔可夫模型维特比跨帧多候选路径概率追踪。';

  @override
  String get weightingNone => '无（平直响应）';

  @override
  String get weightingNoneDesc => '未经加权的线性原始音频频谱。';

  @override
  String get windowingTophatDesc => '无窗函数衰减（最高频率分辨率，有旁瓣泄漏）。';

  @override
  String get windowingHammingDesc => '中度旁瓣抑制（-42 dB 衰减）。';

  @override
  String get windowingHanningDesc => '平滑余弦平方窗，具有极强的旁瓣衰减能力。';

  @override
  String get pureBlackOled => '纯黑 (OLED 省电)';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get actions => '操作';

  @override
  String get searchStretchTuningsHint => '搜索延展调音...';

  @override
  String get deleteStretchTuning => '删除延展调音';

  @override
  String deleteStretchTuningConfirm(String name) {
    return '确定要删除“$name”吗？';
  }

  @override
  String get newStretchTuning => '新建延展调音';

  @override
  String get noStretchPointsDefined => '尚未定义延展点。\n点击 + 添加点。';

  @override
  String get editStretchPoint => '编辑延展点';

  @override
  String get addStretchPoint => '添加延展点';

  @override
  String get frequencyHz => '频率 (Hz)';

  @override
  String get stretchCents => '延展 (音分)';

  @override
  String get frequencyMustBeIncreasing => '必须大于前一个频率';

  @override
  String get createNewStretchTuning => '新建延展调音';

  @override
  String get predefinedSection => '预设';

  @override
  String get customSection => '自定义';

  @override
  String get searchInstruments => '搜索乐器...';

  @override
  String get customInstruments => '自定义乐器';

  @override
  String get predefinedInstruments => '预设乐器';

  @override
  String get newInstrument => '新建乐器';

  @override
  String get deleteInstrument => '删除乐器';

  @override
  String deleteInstrumentConfirm(String name) {
    return '确定要删除乐器 \"$name\" 吗？';
  }

  @override
  String get instrumentNameEmpty => '乐器名称不能为空';

  @override
  String get addString => '添加琴弦';

  @override
  String get deleteString => '删除琴弦';

  @override
  String get selectIcon => '选择乐器图标';

  @override
  String get duplicate => '复制副本';

  @override
  String get guitarDropD => '6弦吉他 (Drop D)';

  @override
  String get guitarDadgad => '6弦吉他 (DADGAD)';

  @override
  String get guitarOpenD => '6弦吉他 (Open D)';

  @override
  String get guitarOpenG => '6弦吉他 (Open G)';

  @override
  String get banjo => '5弦班卓琴';

  @override
  String get mandolin => '曼陀林';

  @override
  String get viola => '中提琴';

  @override
  String get uiSection => 'UI 与界面设置';

  @override
  String get waveformStrokeWidth => '波形图线条粗细';

  @override
  String waveformStrokeWidthSummary(String width) {
    return '音高轨迹曲线绘制粗细: $width 像素';
  }

  @override
  String get aboutApp => '关于';

  @override
  String get aboutAppSummary => '版本信息、开源仓库与软件许可';

  @override
  String get appDescription => '采用先进声学数字信号处理（DSP）多算法引擎与历史律制的专业跨平台高精度音乐调音器。';

  @override
  String get version => '版本号';

  @override
  String get sourceCode => '开源项目仓库';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => '开源协议';

  @override
  String get licenseGpl => 'GNU 通用公共许可证第 3 版 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU 通用公共许可证 v3.0';

  @override
  String get thirdPartyLicenses => '完整第三方依赖许可';

  @override
  String get thirdPartyLicensesSummary => '查看应用包含的所有第三方开源依赖库与版权协议';

  @override
  String get viewDetails => '查看详情';

  @override
  String get notationSettings => '记谱法系统';

  @override
  String get notationSettingsSummary => '音名命名规范与八度记法设置';

  @override
  String get octaveNotation => '八度记谱法';

  @override
  String get notationStandard => '默认标准记谱法 (Regional)';

  @override
  String get notationStandardDesc => '根据当前语言区域采用传统音名 (如德语使用 H, 英语使用 B)';

  @override
  String get notationInternationalDesc => '标准拉丁音名 (C, D, E, F, G, A, B)，不使用 H';

  @override
  String get notationSolfegeDesc => '固定唱名体系 (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      '印度南宗古典音乐 Swara 体系 (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc => '印度北宗古典音乐体系，包含 Komal（降）与 Tivra（升）变化音';

  @override
  String get notationByzantineDesc =>
      '东正教传统纽姆记谱名 (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc => '越南传统五声音阶工尺记谱 (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => '科学记谱法 (Scientific, 如 C4, A4)';

  @override
  String get octaveScientificDesc => '国际通用的声学科学记谱法，以整数指示八度编号';

  @override
  String get octaveHelmholtz => '亥姆霍兹记谱法 (Helmholtz, 如 c\', a\')';

  @override
  String get octaveHelmholtzDesc => '古典声学记谱法，使用大写、小写、上标逗号与撇号表示八度';

  @override
  String get mpmParams => 'MPM 算法高级参数';

  @override
  String get mpmCutoffClarity => '截止周期清晰度 (Cutoff Clarity)';

  @override
  String get mpmCutoffClaritySummary => '自相关归一化平方差截断阈值，越高质量过滤越严格';

  @override
  String get mpmPeakThresholdRatio => '峰值选择比例 (Peak Threshold Ratio)';

  @override
  String get mpmPeakThresholdRatioSummary => '次谐波峰值选择比率，用于甄别周期峰与泛音';

  @override
  String get twmParams => 'TWM 算法高级参数';

  @override
  String get twmMaxHarmonics => '最大谐波评估阶数';

  @override
  String get twmMaxHarmonicsSummary => '基频候选池中用于匹配的谐波峰数量';

  @override
  String get twmInharmonicity => '弦乐非谐性系数 (B)';

  @override
  String get twmInharmonicitySummary => '琴弦刚度引起的泛音频偏补偿系数（钢琴/大键琴常用）';

  @override
  String get twmMaxMismatchError => '最大失配容许阈值';

  @override
  String get twmMaxMismatchErrorSummary => '当谱峰失配误差超过此门限时拒绝该候选基频';

  @override
  String get staffDisplaySettings => '五线谱显示选项';

  @override
  String get showStaffTargetNote => '在五线谱上显示目标音';

  @override
  String get showStaffTargetNoteSummary => '在五线谱左侧固定标示当前待校准的目标基准音符';

  @override
  String get showStaffCurrentNote => '在五线谱上显示当前实时音';

  @override
  String get showStaffCurrentNoteSummary => '在五线谱右侧以浮动连续音分偏移实时标示演奏/演唱音符';

  @override
  String get information => '信息';

  @override
  String get importAndAnalyzeAudio => '导入并分析音频';

  @override
  String get importAudioTitle => '导入音频进行分析';

  @override
  String get selectAudioSourcePrompt => '选择要离线分析的音频源：';

  @override
  String get chooseAudioFileTitle => '从设备选择音频文件...';

  @override
  String get chooseAudioFileSubtitle => '支持 WAV、AAC、M4A、MP3、FLAC、OGG';

  @override
  String get decodingAnalyzingAudio => '正在解码并分析音频...';

  @override
  String get audioDecodingNoticeTitle => '音频解码提示';

  @override
  String failedToLoadAudio(String error) {
    return '加载音频失败：$error\n\n支持格式：WAV、AAC、M4A、MP3、FLAC、OGG 等常见音频。';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return '已保存 WAV 快照：$target（$bytes 字节）';
  }

  @override
  String get noCapturedAudioToExport => '暂无已捕获的可导出音频';

  @override
  String failedToSaveWavSnapshot(String error) {
    return '保存 WAV 快照失败：$error';
  }

  @override
  String get audioPitchAnalysis => '音频音高分析';

  @override
  String get reanalyzeAudio => '重新分析音频';

  @override
  String get analyze => '分析';

  @override
  String get changeAlgorithmWeighting => '更改算法 / 计权';

  @override
  String get openAnotherAudioFile => '打开其他音频文件';

  @override
  String failedToReanalyzeAudio(String error) {
    return '重新分析音频失败：$error';
  }

  @override
  String get playAction => '播放';

  @override
  String get pauseAction => '暂停';

  @override
  String get muteAction => '静音';

  @override
  String get unmuteAction => '取消静音';

  @override
  String framesCount(int count) {
    return '$count 帧';
  }

  @override
  String samplesCount(int count) {
    return '$count 采样点';
  }

  @override
  String scalePrefix(String sequence) {
    return '音阶：$sequence';
  }

  @override
  String get highPrecisionAcousticTuner => '高精度声学调音器';

  @override
  String get scaleIntervals => '音阶音程';

  @override
  String get noteColumn => '音符';

  @override
  String get centsColumn => '音分';

  @override
  String get ratioColumn => '音程比';

  @override
  String get centsOffsetColumn => '音分偏移';

  @override
  String get scaleDegreeIntervalsCents => '音阶各级音程（音分）';

  @override
  String get harmonicFrequencyRatios => '谐波频率比';

  @override
  String get commaLegend =>
      'PC = 毕达哥拉斯音差 (531441/524288)，SC = 谐音音差 (81/80)，S = 裂音差 (32805/32768)。';

  @override
  String rootWithValue(String root) {
    return '主音：$root';
  }

  @override
  String get fifthColumn => '五度';

  @override
  String get modificationColumn => '微调';

  @override
  String get offsetColumn => '偏移';

  @override
  String fifthIndex(int index) {
    return '第 $index 个五度';
  }

  @override
  String get closingGap => '闭合差';

  @override
  String get closingFifthFC => 'F – C（闭合）';

  @override
  String get importScl => '导入 .scl';

  @override
  String get exportScl => '导出 .scl';

  @override
  String get exportSclTitle => '导出 Scala (.scl)';

  @override
  String get newCustomTemperament => '新建自定义律制';

  @override
  String get invalidSclFile => '无效的 Scala (.scl) 文件。';

  @override
  String failedToImportScl(String error) {
    return '导入 .scl 失败：$error';
  }

  @override
  String failedToExportScl(String error) {
    return '导出 .scl 失败：$error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return '确定要删除自定义律制“$name”吗？';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '每八度 $count 阶';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return '必须大于 $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return '编辑第 #$index 音名称';
  }

  @override
  String get noteNameLabel => '音符名称';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return '请输入每八度的音阶阶数（$min – $max）：';
  }

  @override
  String get pleaseEnterNumber => '请输入数字';

  @override
  String get invalidInteger => '无效整数';

  @override
  String mustBeBetweenRange(int min, int max) {
    return '必须介于 $min 与 $max 之间';
  }

  @override
  String get invalidStretchTuningFile => '无效的延展调音文件。';

  @override
  String importedStretchName(int index) {
    return '导入的延展调音 $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return '导入延展调音失败：$error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return '导出延展调音失败：$error';
  }

  @override
  String get exportCustomStretchTunings => '导出自定义延展调音';

  @override
  String get importStretchTunings => '导入延展调音';

  @override
  String get frequencyRequired => '必须填写频率';

  @override
  String get mustBePositiveNumber => '必须为正数';

  @override
  String get mustBeMax50000Hz => '必须 <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => '该频率已存在';

  @override
  String get stretchRequired => '必须填写延展值';

  @override
  String get mustBeValidNumber => '必须是有效数字';

  @override
  String get mustBeBetweenPlusMinus1200 => '必须介于 -1200 与 +1200 ¢ 之间';

  @override
  String octaveNumber(int octave) {
    return '第 $octave 八度';
  }

  @override
  String get standardPresets => '标准预设';

  @override
  String get preset440Concert => '440 Hz（音乐会标准）';

  @override
  String get preset442Symphony => '442 Hz（交响乐标准）';

  @override
  String get preset415Baroque => '415 Hz（巴洛克）';

  @override
  String get preset432Verdi => '432 Hz（威尔第）';

  @override
  String get invalidNumberFormat => '无效的数字格式';

  @override
  String get frequencyMustBeGreaterThanZero => '频率必须大于零';

  @override
  String get invalidInstrumentFile => '无效的乐器文件。';

  @override
  String failedToImportInstruments(String error) {
    return '导入乐器失败：$error';
  }

  @override
  String failedToExportInstruments(String error) {
    return '导出乐器失败：$error';
  }

  @override
  String get exportCustomInstruments => '导出自定义乐器';

  @override
  String get importInstruments => '导入乐器';

  @override
  String get allSemitonesChromatic => '全半音阶（十二平均/半音模式）';

  @override
  String get customInstrumentDefaultName => '自定义乐器';

  @override
  String stringsPreviewCount(int count) {
    return '弦音预览（$count 根弦）';
  }

  @override
  String pitchForString(int index, String note) {
    return '第 $index 弦音高：$note';
  }

  @override
  String get accidentalLabel => '变音记号：';

  @override
  String get naturalAccidental => '还原 (♮)';

  @override
  String get sharpAccidental => '升号 (♯)';

  @override
  String get flatAccidental => '降号 (♭)';

  @override
  String get octaveLabel => '八度：';

  @override
  String get selectClef => '选择谱号';

  @override
  String get microphoneSilentMuted => '麦克风输入静音（请检查硬件静音开关）。';

  @override
  String get audioRecordPermissionPermanentRationale =>
      '麦克风权限已被永久拒绝，请在系统设置中开启权限。';

  @override
  String get temperamentEditorTitle => '律制编辑器';

  @override
  String get numberOfNotesTitle => '音符数量';

  @override
  String get deleteLabel => '删除';

  @override
  String get editLabel => '编辑';

  @override
  String get oscilloscope => '时域示波器';

  @override
  String get shareFile => '分享';

  @override
  String failedToShare(String error) {
    return '分享失败：$error';
  }

  @override
  String get showQuickSettingsBar => '显示底栏';

  @override
  String get showQuickSettingsBarDesc => '在底部显示基准音、律制、升降号与延展调音快捷栏';

  @override
  String get scientificSections => '科学调音板块';

  @override
  String get scientificSectionsDesc => '启用/禁用并拖动调整科学调音页面的板块顺序';

  @override
  String get scientificSectionSpectrum => '频谱图 (FFT)';

  @override
  String get scientificSectionAutocorrelation => '自相关 / 时域示波器';

  @override
  String get scientificSectionPitchHistory => '音高历史';

  @override
  String get scientificSectionNoteStaff => '五线谱';

  @override
  String get microphoneAccessTitle => '麦克风访问';

  @override
  String get insufficientAudioForPitch => '音频采样不足，无法分析音高。';

  @override
  String get playbackUnavailable => '无法播放音频，但仍可查看分析结果。';

  @override
  String get scrollStringsToCenter => '将琴弦列表移至中央';

  @override
  String get scrollToNextMatchingString => '移至下一个匹配的琴弦';

  @override
  String get pitchHistoryNoteSpacing => '音高图间距大小';

  @override
  String get pitchHistoryNoteSpacingSummary => '调整音高图中相邻音符之间的垂直间距大小';

  @override
  String get pitchHistoryExponentialScale => '按真实音高显示（指数级）';

  @override
  String get pitchHistoryExponentialScaleSummary => '使用线性频率坐标轴，使音符间距随音高呈指数级变化';

  @override
  String get metroAppName => '节拍器';

  @override
  String get metroSpeed => '速度';

  @override
  String get metroBeatNote => '节拍音符';

  @override
  String get metroSixteenth => '十六分';

  @override
  String get metroEighth => '八分';

  @override
  String get metroQuarter => '四分';

  @override
  String get metroBeatsPerMinute => '每分钟节拍数';

  @override
  String get metroSound => '音色';

  @override
  String get metroNoteValue => '音符时值';

  @override
  String get metroRhythm => '节奏';

  @override
  String get metroSpeedIncrement => '速度增减量';

  @override
  String get metroSpeedLimits => '速度阈值';

  @override
  String get metroMinimumSpeed => '最低速度';

  @override
  String get metroMaximumSpeed => '最高速度';

  @override
  String get metroSpeedChangingSensitivity => '速度调节灵敏度';

  @override
  String get metroTapIn => '点按定速';

  @override
  String get metroAlternate => '交替';

  @override
  String get metroBounce => '弹跳';

  @override
  String get metroBlink => '闪烁';

  @override
  String get metroTickVisualization => '拍点可视化';

  @override
  String get metroMinimize => '最小化';

  @override
  String get metroMaximize => '最大化';

  @override
  String get metroOff => '关闭';

  @override
  String metroLineN(int count) {
    return '第 $count 行';
  }

  @override
  String get metroAddNoteline => '添加音符行';

  @override
  String metroNSelected(int count) {
    return '已选中 $count 个';
  }

  @override
  String get metroReset => '重置';

  @override
  String get metroVolume => '音量';

  @override
  String metroPercent(int percent) {
    return '$percent %';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return '音量，$percent %';
  }

  @override
  String get metroMoveLeft => '向左移动';

  @override
  String get metroMoveRight => '向右移动';

  @override
  String get metroMoveDown => '向下移动';

  @override
  String get metroMoveUp => '向上移动';

  @override
  String get metroBaseDrum => '底鼓';

  @override
  String get metroSnare => '军鼓';

  @override
  String get metroSticks => '鼓棒';

  @override
  String get metroWoodblock => '木块';

  @override
  String get metroClaves => '响棒';

  @override
  String get metroHihat => '踩镲';

  @override
  String get metroNoteRest => '休止';

  @override
  String get metroPlaybackError => '节拍器播放失败，请重试。';

  @override
  String metroStepsPerCm(int count) {
    return '每厘米增减 $count 步';
  }

  @override
  String get metroSelection => '选择整行或取消选择';

  @override
  String get metroSaveError => '无法保存节拍器设置。';

  @override
  String get metroTuning => '调音';

  @override
  String get metroAddEffect => '添加效果';

  @override
  String get metroRandomMute => '随机静音';

  @override
  String metroRandomMuteProbability(int percent) {
    return '随机静音，$percent %';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return '静音概率：$percent %';
  }

  @override
  String get metroNotesAlwaysMuted => '音符始终被静音';

  @override
  String get metroNoNotesMuted => '音符从不被静音';

  @override
  String get metroStartAtNthCycle => '起始循环';

  @override
  String metroStartAtNthCycleValue(int count) {
    return '在第 $count 次循环开始';
  }

  @override
  String get metroValueMustBeGreaterThanZero => '数值必须大于零。';

  @override
  String get metroModifyBpm => '更改 bpm';

  @override
  String get metroChangeBy => '调节量';

  @override
  String get metroEvery => '每';

  @override
  String get metroCycles => '次循环';

  @override
  String get metroStopAt => '停止调节值';

  @override
  String get metroStopPlaybackAtLimit => '到达限制后停止播放';

  @override
  String get metroPlaybackStopsAtLimit => '到达限制后将停止播放';

  @override
  String get metroLimitReached => '已达到目标速度';

  @override
  String metroModifyBpmLimit(String limit) {
    return '终止于 $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    return '每 $count 次循环 $delta bpm';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return '调节量（$delta bpm）不是设置中步长（$step bpm）的整数倍，实际速度会按步长取整。';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return '目标速度（$limit bpm）超出设置范围（$minimum–$maximum bpm），无法达到该值。';
  }

  @override
  String get metroStopPlayback => '停止播放';

  @override
  String get metroCyclesUntilStop => '停止前的循环数';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return '$count 次循环后停止';
  }

  @override
  String get metroTapAutoStart => '自动开始';

  @override
  String get metroPlayAfterTaps => '在指定点击次数后播放';

  @override
  String metroTapCount(int count) {
    return '点按定速 ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    return '在 $count 次点击后播放';
  }

  @override
  String metroTapAccuracy(int count) {
    return '继续点击以提高准确性 ($count)';
  }

  @override
  String get metroStopwatch => '秒表';

  @override
  String get metroTakeTime => '显示时间';

  @override
  String get metroCountBars => '以小节计数';

  @override
  String get metroCountBeats => '以节拍计数';

  @override
  String metroTimeInterval(String seconds) {
    return '时间间隔：$seconds 秒';
  }

  @override
  String get metroSecondsWord => '秒';

  @override
  String get metroBars => '小节';

  @override
  String get metroBeats => '拍';

  @override
  String metroSeconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String get metroScene => '场景';

  @override
  String get metroScenes => '场景';

  @override
  String get metroSceneName => '场景名称';

  @override
  String get metroSaveScene => '保存场景';

  @override
  String get metroSaveAs => '另存为…';

  @override
  String get metroEditScene => '编辑场景';

  @override
  String get metroCopyScene => '复制场景';

  @override
  String get metroNewScene => '新建';

  @override
  String get metroNoScenes => '暂无已保存的场景。';

  @override
  String get metroCompactView => '紧凑视图';

  @override
  String get metroDetailedView => '详细视图';

  @override
  String get metroFollowTheme => '跟随主主题';

  @override
  String get metroPreviousScene => '上一个场景';

  @override
  String get metroNextScene => '下一个场景';

  @override
  String metroLoadScenes(int count) {
    return '已加载 $count 个场景。';
  }

  @override
  String get metroShareScenes => '分享场景';

  @override
  String get metroExportScenes => '保存场景到文件';

  @override
  String get metroImportScenes => '从文件加载场景';

  @override
  String get metroNoScenesToSave => '没有可以保存的场景。';

  @override
  String get metroNoScenesToShare => '没有可以分享的场景。';

  @override
  String get metroSceneWriteFailed => '无法将场景写入文件。';

  @override
  String get metroSounds => '音色';

  @override
  String get metroPercussion => '打击乐器';

  @override
  String get metroSineWaves => '正弦波';

  @override
  String get metroSoundEditor => '音色编辑器';

  @override
  String get metroChooseSound => '选择音色';

  @override
  String get metroOpenFile => '打开文件';

  @override
  String get metroBuiltInSound => '选择内置音色';

  @override
  String get metroBankName => '音色库名称';

  @override
  String get metroCopyNoun => '复制';

  @override
  String get metroSine => '正弦波';

  @override
  String get metroDuration => '时长';

  @override
  String get metroSoundLoading => '正在加载…';

  @override
  String metroSoundShortened(String seconds) {
    return '已缩短至 $seconds 秒。';
  }

  @override
  String metroSoundImported(String seconds) {
    return '已导入 $seconds 秒。';
  }

  @override
  String get metroSoundFailed => '文件加载失败。';

  @override
  String get metroVibrationDuration => '振动时长';

  @override
  String get metroAudition => '试听';

  @override
  String get metroCreateBank => '新建音色库';

  @override
  String get metroVisualization => '可视化';

  @override
  String get metroDelayVisualEffects => '视觉效果延迟';

  @override
  String get metroSpeedSelection => '速度选择';

  @override
  String get metroVibration => '振动';

  @override
  String get metroVibratingNotes => '播放音符时振动';

  @override
  String get metroVibrationStrength => '振动力度';

  @override
  String get metroVibrationDelay => '振动延迟';

  @override
  String metroMilliseconds(int value) {
    return '$value 毫秒';
  }

  @override
  String get metroSampleRate => '采样率';

  @override
  String get metroQueue => '音频缓冲时长';

  @override
  String get metroTranslations => '翻译';

  @override
  String get metroAudioApi => '音频 API';
}
