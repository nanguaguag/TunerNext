// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'チューナー';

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
  String get windowingFunction => '窓関数';

  @override
  String get windowHamming => 'ハミング窓';

  @override
  String get windowHann => 'ハン窓';

  @override
  String get noWindow => '窓関数なし';

  @override
  String get appearance => 'テーマ';

  @override
  String get darkAppearance => 'ダーク外観';

  @override
  String get lightAppearance => 'ライト外観';

  @override
  String get systemAppearance => 'システム設定に従う';

  @override
  String get darkAppearanceShort => 'ダーク';

  @override
  String get lightAppearanceShort => 'ライト';

  @override
  String get systemAppearanceShort => 'システムデフォルト';

  @override
  String get settings => '設定';

  @override
  String get overlap => '窓オーバーラップ';

  @override
  String get windowSize => '窓サイズ';

  @override
  String get minimumFrequency => '最小周波数: ';

  @override
  String get pitchHistoryDuration => 'ピッチ履歴の表示時間';

  @override
  String get pitchHistoryNumFaultyValues => '新しい音高への切り替え';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回連続の類似結果後に切り替え',
      one: '直ちに新しい音高へ切り替え',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => '移動平均';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 回の音高結果を平均化',
      one: '平均化なし',
    );
    return '$_temp0';
  }

  @override
  String get about => 'アプリについて';

  @override
  String aboutMessage(String version) {
    return 'Tuner アプリ\nバージョン: $version\nライセンス: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'すべての設定をリセット';

  @override
  String get resetSettingsPrompt => '本当にすべての設定をリセットしますか？';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get autocorrelation => '自己相関';

  @override
  String get pitchHistory => 'ピッチ履歴';

  @override
  String get spectrum => 'スペクトル';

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
  String get keepScreenOn => '画面を常にオン';

  @override
  String get displayOnLockScreen => 'ロック画面に表示';

  @override
  String get samples => 'サンプル';

  @override
  String get scientificMode => '科学モード';

  @override
  String get toleranceInCents => '許容誤差';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'エキスパート';

  @override
  String get basic => '基本';

  @override
  String get others => 'その他';

  @override
  String get chromatic => 'クロマチック';

  @override
  String get guitarEadgbe => '6弦ギター';

  @override
  String get bassEadg => '4弦ベース';

  @override
  String get bassBeadg => '5弦ベース';

  @override
  String get ukuleleGcea => 'ウクレレ';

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
  String get notation => '音名表記';

  @override
  String get notationRegional => '地域標準';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'ソルフェージュ';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => '国際標準';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'バイオリン';

  @override
  String get abort => '中止';

  @override
  String get instrumentName => '楽器名';

  @override
  String get addNote => '音を追加';

  @override
  String get deleteNote => '音を削除';

  @override
  String get latelyDetectedNotes => '最近検出された音';

  @override
  String get done => '完了';

  @override
  String get editInstrument => '楽器を編集';

  @override
  String get predefinedItems => 'デフォルト';

  @override
  String get customItem => 'カスタム';

  @override
  String fileEmpty(String filename) {
    return 'ファイルが空です: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return '無効なファイルです: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件削除されました',
      one: '$count 件削除されました',
    );
    return '$_temp0';
  }

  @override
  String get undo => '元に戻す';

  @override
  String get pickIcon => 'アイコンを選択';

  @override
  String copyExtension(String name) {
    return '$name (コピー)';
  }

  @override
  String get failedToArchiveItems => 'ファイルへの書き込みに失敗しました';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を \"$filename\" に書き込み中。',
      one: '$count 件を \"$filename\" に書き込み中。',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => '保存できる項目がありません。';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の楽器を読み込み中',
      one: '$count 件の楽器を読み込み中',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の音律を読み込み中',
      one: '$count 件の音律を読み込み中',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のストレッチ調律を読み込み中',
      one: '$count 件のストレッチ調律を読み込み中',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => '現在のリストを置換';

  @override
  String get prependCurrentList => '現在のリストの先頭に追加';

  @override
  String get appendCurrentList => '現在のリストの末尾に追加';

  @override
  String get share => '項目を共有';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件を共有中',
      one: '$count 件を共有中',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'ファイルから読み込み';

  @override
  String get saveToDisk => 'ファイルに保存';

  @override
  String get preferFlat => '♯ より ♭ を優先';

  @override
  String get violaCgda => 'ビオラ';

  @override
  String get celloCgda => 'チェロ';

  @override
  String get doubleBassEadg => 'コントラバス';

  @override
  String get equalTemperament12 => '平均律';

  @override
  String equalTemperamentX(int divisions) {
    return '$divisions 平均律';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '1オクターブあたり $count 音',
      one: '1オクターブあたり $count 音',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'ピタゴラス音律';

  @override
  String get pythagoreanTuningAbbr => 'ピタゴラス';

  @override
  String get pureTuning => '純正律';

  @override
  String get pureTuningDesc => '5リミット・非対称音階';

  @override
  String get pureTuningAbbr => '純正律';

  @override
  String get quarterCommaMeanTone => '1/4コンマ中全音律';

  @override
  String get quarterCommaMeanToneDesc => '純正長3度';

  @override
  String get quarterCommaMeanToneAbbr => '1/4コンマ中全音律';

  @override
  String get thirdCommaMeanTone => '1/3コンマ中全音律';

  @override
  String get thirdCommaMeanToneDesc => '純正短3度';

  @override
  String get thirdCommaMeanToneAbbr => '1/3コンマ中全音律';

  @override
  String get fifthCommaMeanTone => '1/5コンマ中全音律';

  @override
  String get fifthCommaMeanToneDesc => '純正全音階的半音';

  @override
  String get fifthCommaMeanToneAbbr => '1/5コンマ中全音律';

  @override
  String get werckmeisterIii => 'ヴェルクマイスター III';

  @override
  String get werckmeisterIiiDesc => '1/4コンマ分割';

  @override
  String get werckmeisterIiiAbbr => 'ヴェルクマイスター III';

  @override
  String get werckmeisterIv => 'ヴェルクマイスター IV';

  @override
  String get werckmeisterIvDesc => '1/3コンマ分割';

  @override
  String get werckmeisterIvAbbr => 'ヴェルクマイスター IV';

  @override
  String get werckmeisterV => 'ヴェルクマイスター V';

  @override
  String get werckmeisterVDesc => '別方式 1/4コンマ分割';

  @override
  String get werckmeisterVAbbr => 'ヴェルクマイスター V';

  @override
  String get werckmeisterVi => 'ヴェルクマイスター VI';

  @override
  String get werckmeisterViDesc => 'セプテナリウス';

  @override
  String get werckmeisterViAbbr => 'ヴェルクマイスター VI';

  @override
  String get kirnberger1 => 'キルンベルガー I';

  @override
  String get kirnberger1Desc => 'シントニックコンマ1個';

  @override
  String get kirnberger1Abbr => 'キルンベルガー I';

  @override
  String get kirnberger2 => 'キルンベルガー II';

  @override
  String get kirnberger2Desc => '1/2シントニックコンマ分割';

  @override
  String get kirnberger2Abbr => 'キルンベルガー II';

  @override
  String get kirnberger3 => 'キルンベルガー III';

  @override
  String get kirnberger3Desc => '1/4シントニックコンマ分割';

  @override
  String get kirnberger3Abbr => 'キルンベルガー III';

  @override
  String get neidhardt1 => 'ナイトハルト 1';

  @override
  String get neidhardt1Desc => '村向け、1732年';

  @override
  String get neidhardt1Abbr => 'ナイトハルト 1';

  @override
  String get neidhardt2 => 'ナイトハルト 2';

  @override
  String get neidhardt2Desc => '小都市向け、1732年';

  @override
  String get neidhardt2Abbr => 'ナイトハルト 2';

  @override
  String get neidhardt3 => 'ナイトハルト 3';

  @override
  String get neidhardt3Desc => '大都市向け、1732年';

  @override
  String get neidhardt3Abbr => 'ナイトハルト 3';

  @override
  String get valotti => 'ヴァロッティ';

  @override
  String get valottiAbbr => 'ヴァロッティ';

  @override
  String get young2 => 'ヤング 2';

  @override
  String get young2Abbr => 'ヤング 2';

  @override
  String get referenceFrequency => '基準周波数';

  @override
  String get referenceNote => '基準音';

  @override
  String get frequency => '周波数';

  @override
  String get temperament => '音律';

  @override
  String get rootNote => '主音';

  @override
  String get testTuning => '調律テスト';

  @override
  String get details => '詳細';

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
      'pC: ピタゴラスコンマ 531441⁄524288\nsC: シントニックコンマ 81⁄80\nsch: スキスマ 32805⁄32768';

  @override
  String get circleOfFifths => '五度圏';

  @override
  String get setDefault => 'デフォルトに戻す';

  @override
  String get acknowledged => '了解';

  @override
  String get blackNightMode => 'ダークモード時の完全な黒背景';

  @override
  String get systemColorAccents => 'システムのアクセントカラーを使用';

  @override
  String get incorrectTemperament => '互換性のない音律です！';

  @override
  String get keySignatureSharp => '調号：シャープを1つ増やす（フラットを1つ減らす）';

  @override
  String get keySignatureFlat => '調号：フラットを1つ増やす（シャープを1つ減らす）';

  @override
  String get staffClef => '音部記号';

  @override
  String get staffTargetShort => '目標';

  @override
  String get staffCurrentShort => '現在';

  @override
  String get staffDeviationShort => '偏差';

  @override
  String get staffClefGrand => 'ピアノ（ト音＋ヘ音記号）';

  @override
  String get staffClefTreble => 'ト音記号';

  @override
  String get staffClefTenor => 'テノール（オクターブ・ト音記号）';

  @override
  String get staffClefBass => 'ヘ音記号';

  @override
  String get chromaticAsStaff => 'クロマチックを五線譜で表示';

  @override
  String get chromaticAsStaffSummary => '音名リストの代わりに目標音を五線譜に表示';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      '新しい音律に合わせて基準音の調整が必要です！';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => '録音キャプチャ';

  @override
  String captureDuration(int seconds) {
    return 'キャプチャ時間: $seconds 秒';
  }

  @override
  String get noCaptureDuration => 'キャプチャ無効';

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
  String get notationCarnatic => 'カルナータカ式';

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
  String get notationHindustani => 'ヒンドゥスターニー式';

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
  String get notationByzantine => 'ビザンチン式';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => '拡張 1/4コンマ中全音律';

  @override
  String get extendedQuarterCommaMeanToneDesc => '純正長3度、15音';

  @override
  String get extendedQuarterCommaMeanToneAbbr => '拡張 1/4コンマ';

  @override
  String get sensitivity => '感度';

  @override
  String get deleteItems => '項目を削除';

  @override
  String get databaseEmptyShare => '共有できる項目がありません。';

  @override
  String get audioRecordPermissionRationale =>
      'チューニングを開始するにはマイクへのアクセスを許可してください。';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return '現在の設定では音声録音がサポートされていません（エラー $error）。';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'マイクにアクセスできません。他のアプリが使用中の可能性があります。';

  @override
  String soundSourceReadFailed(int error) {
    return 'マイクからの録音に失敗しました（エラー $error）。他のアプリが使用中の可能性があります。';
  }

  @override
  String writingWaveFile(String filename) {
    return 'WAVファイル書き込み中: $filename';
  }

  @override
  String get failedWritingWaveFile => 'WAVファイルの書き込みに失敗しました。';

  @override
  String get instruments => '楽器';

  @override
  String get edit => '編集';

  @override
  String get copy => 'コピー';

  @override
  String get delete => '削除';

  @override
  String get temperaments => '音律';

  @override
  String get save => '保存';

  @override
  String get temperamentEditor => '音律を編集';

  @override
  String get noteNumber => '音数';

  @override
  String get centStr => 'セント';

  @override
  String get octaveOffset => 'オクターブ補正';

  @override
  String get ratio => '比率';

  @override
  String get temperamentName => '音律名';

  @override
  String get temperamentAbbreviation => '略称';

  @override
  String get temperamentDescription => '説明';

  @override
  String get decreasingValueError => '前の値より大きくする必要があります。';

  @override
  String get missingNoteName => '音名が入力されていません。';

  @override
  String get missingValue => 'セント値または比率が不足しています。';

  @override
  String get duplicateNoteName => '音名が重複しています。';

  @override
  String get invalidValue => '無効な値です。';

  @override
  String maximumValueExceeded(int max) {
    return '最大値 $max を超えています。';
  }

  @override
  String get edoTemperaments => '平均律（EDO）';

  @override
  String get otherTemperaments => 'その他の音律';

  @override
  String get customTemperaments => 'カスタム音律';

  @override
  String get searchTemperamentsHint => '音律を検索（例: 19-EDO、純正）...';

  @override
  String get notationVietnamese => 'ベトナム式';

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
  String get useDefault => 'デフォルトを使用';

  @override
  String get detectFrequency => '周波数を検出';

  @override
  String get stretch => 'ストレッチ';

  @override
  String get stretchTuning => 'ストレッチ調律';

  @override
  String get noStretchTuning => 'ストレッチ調律なし';

  @override
  String get stretchTuningOff => 'ストレッチ調律はオフです。';

  @override
  String get railsback => 'レイルズバック';

  @override
  String get railsbackDescription => 'レイルズバックデータ（平均）';

  @override
  String get name => '名前';

  @override
  String get description => '説明';

  @override
  String get stretchTuningEditor => 'ストレッチ調律を編集';

  @override
  String get stretchTuningInfo => 'ストレッチ調律情報';

  @override
  String get stretchedFrequency => 'ストレッチ周波数';

  @override
  String get inputIsNoNumber => '有効な数値ではありません。';

  @override
  String get valueMustBeLargerZero => '0より大きい値にしてください。';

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
    return 'ストレッチ周波数は厳密に増加する必要があります（前の値: $prev Hz、現在: $current Hz）。';
  }

  @override
  String get octaveNotationScientific => '科学式';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'ヘルムホルツ式';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => '番号付きヘルムホルツ式';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'オクターブ表記';

  @override
  String get language => '言語';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'システムデフォルト';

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
  String get advancedAcousticDsp => '高度な音響 DSP';

  @override
  String get pitchAlgorithm => '音高検出エンジン';

  @override
  String get pitchAlgorithmSummary =>
      '周波数追跡アルゴリズムを選択（Classic, MPM, TWM, pYIN, Hybrid Jacobsen）。';

  @override
  String get pitchAlgoClassic => 'Classic（自己相関 + ボコーダ）';

  @override
  String get pitchAlgoClassicDescription =>
      '時間領域の自己相関とFFT位相ボコーダを組み合わせた基本アルゴリズム。';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen（位相ボコーダ + Jacobsen）';

  @override
  String get pitchAlgoHybridDescription => '高音域での位相飛びを防ぐ3ビン複素FFT補間アルゴリズム。';

  @override
  String get pitchAlgoMpm => 'MPM（McLeod ピッチ法）';

  @override
  String get pitchAlgoMpmDescription => 'オクターブ誤検出を抑える正規化二乗差分関数（NSDF）方式。';

  @override
  String get pitchAlgoTwm => 'TWM（双方向ミスマッチ）';

  @override
  String get pitchAlgoTwmDescription => '非調和性補正付きの双方向倍音マッチング。基音欠落音に強い。';

  @override
  String get pitchAlgoPyin => 'pYIN（確率的連続追跡）';

  @override
  String get pitchAlgoPyinDescription => '時間的連続性を平滑化する確率的マルチ候補ピッチ追跡。';

  @override
  String get octaveJumpGate => 'アタック時オクターブジャンプ抑制';

  @override
  String get octaveJumpGateSummary => 'アタック直後の一時的なオクターブ飛びを抑えます。';

  @override
  String get medianFilter => 'アンチジッター・メディアンフィルタ';

  @override
  String get medianFilterSummary =>
      '移動平均の前に3タップ重み付きメディアンフィルタを適用して単発のスパイクを除去します。';

  @override
  String get acousticWeighting => '聴覚重み付け';

  @override
  String get acousticWeightingSummary =>
      'A特性により50/60Hzの電源ハムノイズや環境低音を大きく減衰させます。';

  @override
  String get acousticWeightingNone => 'フラット（重み付けなし）';

  @override
  String get acousticWeightingNoneDescription => 'フィルタリングなしの線形周波数応答。';

  @override
  String get acousticWeightingA => 'A特性（聴覚準拠・ハム除去）';

  @override
  String get acousticWeightingADescription =>
      'IEC 61672 A特性カーブ。低周波ハムや空調ノイズを強力に減衰（推奨）。';

  @override
  String get acousticWeightingC => 'C特性（大音量向け）';

  @override
  String get acousticWeightingCDescription => '高音圧レベル向けの標準C特性カーブ。';

  @override
  String get instrumentTuner => '楽器チューナー';

  @override
  String get scientificTuner => 'サイエンティフィックチューナー';

  @override
  String get selectInstrument => '楽器を選択';

  @override
  String get referencePitchDialogTitle => 'A4 基準ピッチ (Hz)';

  @override
  String get unlock => 'ロック解除';

  @override
  String get retry => '再試行';

  @override
  String get dismiss => '閉じる';

  @override
  String get resetTo440hz => '440 Hz にリセット';

  @override
  String get exportWav => 'WAV エクスポート';

  @override
  String recordingExported(String filename) {
    return '録音をエクスポートしました: $filename';
  }

  @override
  String get noRecordingData => 'エクスポートする録音データがありません';

  @override
  String exportFailed(String error) {
    return 'エクスポート失敗: $error';
  }

  @override
  String get restoreAutoDetection => '自動検出に戻す';

  @override
  String lockedString(String note) {
    return 'ロック中の弦: $note';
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
  String get keepScreenOnDesc => '調律中に画面がスリープしないようにします';

  @override
  String get toleranceDesc => '緑色の正調インジケーターの許容範囲';

  @override
  String get preferFlatDesc => '臨時記号をシャープではなくフラット（♭）で表示';

  @override
  String get chromaticAsStaffDesc => 'クロマチックモードで五線譜を表示';

  @override
  String get sensitivityDesc => '音高検出の入力ゲインしきい値';

  @override
  String get octaveJumpGateDesc => 'アタック時の過渡的な倍音オクターブ飛びを除去';

  @override
  String get medianFilterDesc => '単一フレームの異常スパイクを除去';

  @override
  String get scientificModeDesc => 'FFTスペクトルと自己相関ビューを有効化';

  @override
  String get numMovingAverageDesc => '移動平均平滑化バッファのフレーム数';

  @override
  String get windowSizeDesc => '解析バッファのサンプル長';

  @override
  String get pitchSearchFloor => '検索下限';

  @override
  String get overlapDesc => '連続する解析フレームの重複率';

  @override
  String get pitchHistoryDurationDesc => 'ピッチ履歴グラフに表示する時間幅';

  @override
  String get jumpToNewPitchDirect => '新しい音高へ即座に切り替え';

  @override
  String jumpToNewPitchMultiple(int count) {
    return '$count 回の類似検出後に切り替え';
  }

  @override
  String get audioCaptureDesc => 'WAVエクスポート用バッファ長（0秒で無効）';

  @override
  String get audioCaptureDisabled => '無効';

  @override
  String get displayOnLockScreenDesc => 'ロック画面上でもチューナーを使用可能にします';

  @override
  String get resetAllSettingsDesc => '出荷時の初期設定にすべて戻します';

  @override
  String get aboutTunerDesc => 'バージョンと技術仕様';

  @override
  String get resetSettingsConfirmTitle => '設定をリセット';

  @override
  String get resetSettingsConfirmMessage => 'すべての設定を初期値に戻しますか？この操作は取り消せません。';

  @override
  String get algorithmMpmDesc => '高精度で弦楽器のオクターブ誤検出を強力に抑制します。';

  @override
  String get algorithmTwmDesc => '倍音が豊富・非調和な音向けの高調波スペクトル照合。';

  @override
  String get algorithmClassicDesc => 'FFT自己相関と放物線ピーク補間による検出。';

  @override
  String get algorithmJacobsenDesc => '拡張3ビン複素フェーズボコーダ補間。';

  @override
  String get algorithmPyinDesc => '時間フレーム間のビタビ経路による確率的追跡。';

  @override
  String get weightingNone => 'なし（フラット）';

  @override
  String get weightingNoneDesc => '重み付けなしの生の線形周波数スペクトル。';

  @override
  String get windowingTophatDesc => '窓関数による減衰なし（最高周波数分解能）。';

  @override
  String get windowingHammingDesc => '適度なサイドローブ抑制（-42 dB）。';

  @override
  String get windowingHanningDesc => 'サイドローブ減衰の強い滑らかなcos²窓。';

  @override
  String get pureBlackOled => 'ピュアブラック (OLED)';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確定';

  @override
  String get actions => '操作';

  @override
  String get searchStretchTuningsHint => 'ストレッチ調律を検索...';

  @override
  String get deleteStretchTuning => 'ストレッチ調律を削除';

  @override
  String deleteStretchTuningConfirm(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String get newStretchTuning => '新規ストレッチ調律';

  @override
  String get noStretchPointsDefined => '調律点が定義されていません。\n+ をタップして追加してください。';

  @override
  String get editStretchPoint => 'ポイントを編集';

  @override
  String get addStretchPoint => 'ポイントを追加';

  @override
  String get frequencyHz => '周波数 (Hz)';

  @override
  String get stretchCents => 'ストレッチ (セント)';

  @override
  String get frequencyMustBeIncreasing => '前の値より大きくしてください';

  @override
  String get createNewStretchTuning => '新しいストレッチ調律を作成';

  @override
  String get predefinedSection => 'プリセット';

  @override
  String get customSection => 'カスタム';

  @override
  String get searchInstruments => '楽器を検索...';

  @override
  String get customInstruments => 'カスタム楽器';

  @override
  String get predefinedInstruments => 'プリセット楽器';

  @override
  String get newInstrument => '新規楽器';

  @override
  String get deleteInstrument => '楽器を削除';

  @override
  String deleteInstrumentConfirm(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String get instrumentNameEmpty => '楽器名を入力してください';

  @override
  String get addString => '弦を追加';

  @override
  String get deleteString => '弦を削除';

  @override
  String get selectIcon => 'アイコンを選択';

  @override
  String get duplicate => '複製';

  @override
  String get guitarDropD => '6弦ギター (Drop D)';

  @override
  String get guitarDadgad => '6弦ギター (DADGAD)';

  @override
  String get guitarOpenD => '6弦ギター (Open D)';

  @override
  String get guitarOpenG => '6弦ギター (Open G)';

  @override
  String get banjo => '5弦バンジョー';

  @override
  String get mandolin => 'マンドリン';

  @override
  String get viola => 'ビオラ';

  @override
  String get uiSection => 'UI と外観';

  @override
  String get waveformStrokeWidth => '波形の線の太さ';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'ピッチ軌跡グラフの線の太さ: $width px';
  }

  @override
  String get aboutApp => 'アプリについて';

  @override
  String get aboutAppSummary => 'バージョン、リポジトリ、ライセンス、サードパーティ表記';

  @override
  String get appDescription =>
      '高度な音響DSPアルゴリズムと歴史的音律を備えた高精度クロスプラットフォーム・クロマチックチューナー。';

  @override
  String get version => 'バージョン';

  @override
  String get sourceCode => 'ソースコードリポジトリ';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'ライセンス';

  @override
  String get licenseGpl => 'GNU 一般公衆利用許諾書 v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU 一般公衆利用許諾書 v3.0';

  @override
  String get thirdPartyLicenses => 'サードパーティライセンス';

  @override
  String get thirdPartyLicensesSummary => 'オープンソースソフトウェアのライセンスと著作権表示';

  @override
  String get viewDetails => '詳細を表示';

  @override
  String get notationSettings => '音名表記システム';

  @override
  String get notationSettingsSummary => '音名の表記規則とオクターブ表現スタイル';

  @override
  String get octaveNotation => 'オクターブ表記';

  @override
  String get notationStandard => '標準（地域別）';

  @override
  String get notationStandardDesc => '地域標準の音名（言語に応じて C, D, E, F, G, A, B/H）';

  @override
  String get notationInternationalDesc => 'Bを使用する国際ラテン音名（H不使用）';

  @override
  String get notationSolfegeDesc => '固定ド唱法（Do, Re, Mi, Fa, Sol, La, Si）';

  @override
  String get notationCarnaticDesc => '南インド古典スワラ表記（Sa, Ri, Ga, Ma, Pa, Dha, Ni）';

  @override
  String get notationHindustaniDesc => '北インド古典スワラ表記（Komal / Tivra 含む）';

  @override
  String get notationByzantineDesc =>
      '伝統的なビザンチン典礼ネウマ音名（Ni, Pa, Vou, Gha, Dhi, Ke, Zo）';

  @override
  String get notationVietnameseDesc => '伝統的なベトナム五音階音名（Hò, Xự, Xang, Xê, Cống）';

  @override
  String get octaveScientific => '科学表記 (C4, A4)';

  @override
  String get octaveScientificDesc => '整数オクターブ番号を用いる音響科学表記';

  @override
  String get octaveHelmholtz => 'ヘルムホルツ (c\', a\')';

  @override
  String get octaveHelmholtzDesc => 'プライム記号と下付き添字を用いる古典的ヘルムホルツ表記';

  @override
  String get mpmParams => 'MPM アルゴリズムパラメータ';

  @override
  String get mpmCutoffClarity => 'カットオフ明瞭度';

  @override
  String get mpmCutoffClaritySummary => '周期性検出のための正規化二乗差分しきい値';

  @override
  String get mpmPeakThresholdRatio => 'ピークしきい値比';

  @override
  String get mpmPeakThresholdRatioSummary => 'サブハーモニックピーク採用のための最大ピーク比';

  @override
  String get twmParams => 'TWM アルゴリズムパラメータ';

  @override
  String get twmMaxHarmonics => '評価する最大倍音数';

  @override
  String get twmMaxHarmonicsSummary => '基音候補と比較する倍音ピークの数';

  @override
  String get twmInharmonicity => '弦の非調和性 (B)';

  @override
  String get twmInharmonicitySummary => 'アコースティックピアノやチェンバロ向けの剛性弦分散係数';

  @override
  String get twmMaxMismatchError => '最大ミスマッチ誤差しきい値';

  @override
  String get twmMaxMismatchErrorSummary => '不一致スペクトルパターンの棄却しきい値';

  @override
  String get staffDisplaySettings => '五線譜表示オプション';

  @override
  String get showStaffTargetNote => '五線譜に目標音を表示';

  @override
  String get showStaffTargetNoteSummary => 'クラシック五線譜に基準目標音符を表示';

  @override
  String get showStaffCurrentNote => '五線譜に現在の音高を表示';

  @override
  String get showStaffCurrentNoteSummary => 'リアルタイムに測定された音高を五線譜に表示';

  @override
  String get information => '情報';

  @override
  String get importAndAnalyzeAudio => '音声を読み込んで解析';

  @override
  String get importAudioTitle => '解析用オーディオをインポート';

  @override
  String get selectAudioSourcePrompt => 'オフライン解析するオーディオソースを選択してください：';

  @override
  String get chooseAudioFileTitle => '端末からオーディオファイルを選択...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'オーディオをデコードして解析中...';

  @override
  String get audioDecodingNoticeTitle => 'オーディオデコード通知';

  @override
  String failedToLoadAudio(String error) {
    return 'オーディオの読み込みに失敗しました: $error\n\n対応形式: WAV、AAC、M4A、MP3、FLAC、OGG。';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAVスナップショットを保存しました: $target ($bytes バイト)';
  }

  @override
  String get noCapturedAudioToExport => 'エクスポートできる録音済みオーディオがまだありません';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'WAVスナップショットの保存に失敗しました: $error';
  }

  @override
  String get audioPitchAnalysis => 'オーディオ音高解析';

  @override
  String get reanalyzeAudio => 'オーディオを再解析';

  @override
  String get analyze => '解析';

  @override
  String get changeAlgorithmWeighting => 'アルゴリズム / 重み付けを変更';

  @override
  String get openAnotherAudioFile => '別のオーディオファイルを開く';

  @override
  String failedToReanalyzeAudio(String error) {
    return '再解析に失敗しました: $error';
  }

  @override
  String get playAction => '再生';

  @override
  String get pauseAction => '一時停止';

  @override
  String get muteAction => 'ミュート';

  @override
  String get unmuteAction => 'ミュート解除';

  @override
  String framesCount(int count) {
    return '$count フレーム';
  }

  @override
  String samplesCount(int count) {
    return '$count サンプル';
  }

  @override
  String scalePrefix(String sequence) {
    return '音階: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => '高精度音響チューナー';

  @override
  String get scaleIntervals => '音階音程';

  @override
  String get noteColumn => '音名';

  @override
  String get centsColumn => 'セント';

  @override
  String get ratioColumn => '比率';

  @override
  String get centsOffsetColumn => 'セント偏差';

  @override
  String get scaleDegreeIntervalsCents => '音階各音の音程 (セント)';

  @override
  String get harmonicFrequencyRatios => '倍音周波数比';

  @override
  String get commaLegend =>
      'PC = ピタゴラスコンマ (531441/524288), SC = シントニックコンマ (81/80), S = スキスマ (32805/32768)。';

  @override
  String rootWithValue(String root) {
    return '主音: $root';
  }

  @override
  String get fifthColumn => '5度';

  @override
  String get modificationColumn => '補正';

  @override
  String get offsetColumn => '偏差';

  @override
  String fifthIndex(int index) {
    return '第$index 5度';
  }

  @override
  String get closingGap => '閉じ誤差';

  @override
  String get closingFifthFC => 'F – C（閉じ）';

  @override
  String get importScl => '.scl をインポート';

  @override
  String get exportScl => '.scl をエクスポート';

  @override
  String get exportSclTitle => 'Scala (.scl) をエクスポート';

  @override
  String get newCustomTemperament => '新規カスタム音律';

  @override
  String get invalidSclFile => '無効な Scala (.scl) ファイルです。';

  @override
  String failedToImportScl(String error) {
    return '.scl のインポートに失敗しました: $error';
  }

  @override
  String failedToExportScl(String error) {
    return '.scl のエクスポートに失敗しました: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'カスタム音律「$name」を削除しますか？';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '1オクターブあたり $count 音';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return '$cents ¢ より大きくする必要があります';
  }

  @override
  String editNoteIndexName(int index) {
    return '音 #$index の名前を編集';
  }

  @override
  String get noteNameLabel => '音名';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return '1オクターブあたりの音数を入力してください（$min – $max）：';
  }

  @override
  String get pleaseEnterNumber => '数値を入力してください';

  @override
  String get invalidInteger => '無効な整数です';

  @override
  String mustBeBetweenRange(int min, int max) {
    return '$min から $max の間で入力してください';
  }

  @override
  String get invalidStretchTuningFile => '無効なストレッチ調律ファイルです。';

  @override
  String importedStretchName(int index) {
    return 'インポートしたストレッチ $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'ストレッチ調律のインポートに失敗しました: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'ストレッチ調律のエクスポートに失敗しました: $error';
  }

  @override
  String get exportCustomStretchTunings => 'カスタムストレッチ調律をエクスポート';

  @override
  String get importStretchTunings => 'ストレッチ調律をインポート';

  @override
  String get frequencyRequired => '周波数は必須です';

  @override
  String get mustBePositiveNumber => '正の数を入力してください';

  @override
  String get mustBeMax50000Hz => '50000 Hz 以下である必要があります';

  @override
  String get frequencyAlreadyExists => 'その周波数はすでに存在します';

  @override
  String get stretchRequired => 'ストレッチ値は必須です';

  @override
  String get mustBeValidNumber => '有効な数値を入力してください';

  @override
  String get mustBeBetweenPlusMinus1200 => '-1200 〜 +1200 ¢ の範囲で入力してください';

  @override
  String octaveNumber(int octave) {
    return 'オクターブ $octave';
  }

  @override
  String get standardPresets => '標準プリセット';

  @override
  String get preset440Concert => '440 Hz（コンサートピッチ）';

  @override
  String get preset442Symphony => '442 Hz（シンフォニー）';

  @override
  String get preset415Baroque => '415 Hz（バロック）';

  @override
  String get preset432Verdi => '432 Hz（ヴェルディ）';

  @override
  String get invalidNumberFormat => '数値形式が無効です';

  @override
  String get frequencyMustBeGreaterThanZero => '周波数は0より大きくする必要があります';

  @override
  String get invalidInstrumentFile => '無効な楽器ファイルです。';

  @override
  String failedToImportInstruments(String error) {
    return '楽器のインポートに失敗しました: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return '楽器のエクスポートに失敗しました: $error';
  }

  @override
  String get exportCustomInstruments => 'カスタム楽器をエクスポート';

  @override
  String get importInstruments => '楽器をインポート';

  @override
  String get allSemitonesChromatic => '全半音（クロマチック）';

  @override
  String get customInstrumentDefaultName => 'カスタム楽器';

  @override
  String stringsPreviewCount(int count) {
    return '弦のプレビュー（$count 弦）';
  }

  @override
  String pitchForString(int index, String note) {
    return '第 $index 弦の音高: $note';
  }

  @override
  String get accidentalLabel => '臨時記号: ';

  @override
  String get naturalAccidental => 'ナチュラル (♮)';

  @override
  String get sharpAccidental => 'シャープ (♯)';

  @override
  String get flatAccidental => 'フラット (♭)';

  @override
  String get octaveLabel => 'オクターブ: ';

  @override
  String get selectClef => '音部記号を選択';

  @override
  String get microphoneSilentMuted => 'マイク入力が無音です（ハードウェアのミュートスイッチを確認してください）。';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'マイク権限が恒久的に拒否されています。設定から許可してください。';

  @override
  String get temperamentEditorTitle => '音律エディタ';

  @override
  String get numberOfNotesTitle => '音数';

  @override
  String get deleteLabel => '削除';

  @override
  String get editLabel => '編集';

  @override
  String get oscilloscope => 'オシロスコープ';

  @override
  String get shareFile => '共有';

  @override
  String failedToShare(String error) {
    return '共有に失敗しました: $error';
  }

  @override
  String get showQuickSettingsBar => '下部バーを表示';

  @override
  String get showQuickSettingsBarDesc =>
      '基準音、音律、臨時記号、ストレッチチューニングのショートカットを下部に表示';

  @override
  String get scientificSections => '科学チューナーのセクション';

  @override
  String get scientificSectionsDesc => '科学チューナーのパネルの表示切替・並び替え';

  @override
  String get scientificSectionSpectrum => '周波数スペクトル (FFT)';

  @override
  String get scientificSectionAutocorrelation => '自己相関 / オシロスコープ';

  @override
  String get scientificSectionPitchHistory => '音高履歴';

  @override
  String get scientificSectionNoteStaff => '五線譜';

  @override
  String get microphoneAccessTitle => 'マイクへのアクセス';

  @override
  String get insufficientAudioForPitch => '音高解析に必要な音声サンプルが不足しています。';

  @override
  String get playbackUnavailable => '音声を再生できません。解析結果は引き続き確認できます。';

  @override
  String get scrollStringsToCenter => '弦の一覧を中央に移動';

  @override
  String get scrollToNextMatchingString => '次に一致する弦へ移動';

  @override
  String get pitchHistoryNoteSpacing => '音高グラフの間隔';

  @override
  String get pitchHistoryNoteSpacingSummary => '音高グラフ上の音符間の縦方向の間隔を調整します';

  @override
  String get pitchHistoryExponentialScale => '実音高スケール（指数関数的）';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      '線形周波数軸を使用し、音高に応じて間隔が指数関数的に広がります';

  @override
  String get metroAppName => 'メトロノーム';

  @override
  String get metroSpeed => 'テンポ';

  @override
  String get metroBeatNote => '拍の単位';

  @override
  String get metroSixteenth => '16分音符';

  @override
  String get metroEighth => '8分音符';

  @override
  String get metroQuarter => '4分音符';

  @override
  String get metroBeatsPerMinute => '1分あたりの拍数';

  @override
  String get metroSound => '音色';

  @override
  String get metroNoteValue => '音価';

  @override
  String get metroRhythm => 'リズム';

  @override
  String get metroSpeedIncrement => 'テンポの刻み幅';

  @override
  String get metroSpeedLimits => 'テンポの範囲';

  @override
  String get metroMinimumSpeed => '最低テンポ';

  @override
  String get metroMaximumSpeed => '最高テンポ';

  @override
  String get metroSpeedChangingSensitivity => 'テンポ調整の感度';

  @override
  String get metroTapIn => 'タップ入力';

  @override
  String get metroAlternate => '交互';

  @override
  String get metroBounce => 'バウンド';

  @override
  String get metroBlink => '点滅';

  @override
  String get metroTickVisualization => '拍の表示';

  @override
  String get metroMinimize => '折りたたむ';

  @override
  String get metroMaximize => '展開する';

  @override
  String get metroOff => 'オフ';

  @override
  String metroLineN(int count) {
    return '$count 行目';
  }

  @override
  String get metroAddNoteline => '行を追加';

  @override
  String metroNSelected(int count) {
    return '$count 個選択中';
  }

  @override
  String get metroReset => 'リセット';

  @override
  String get metroVolume => '音量';

  @override
  String metroPercent(int percent) {
    return '$percent%';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return '音量、$percent%';
  }

  @override
  String get metroMoveLeft => '左に移動';

  @override
  String get metroMoveRight => '右に移動';

  @override
  String get metroMoveDown => '下へ移動';

  @override
  String get metroMoveUp => '上へ移動';

  @override
  String get metroBaseDrum => 'バスドラム';

  @override
  String get metroSnare => 'スネア';

  @override
  String get metroSticks => 'スティック';

  @override
  String get metroWoodblock => 'ウッドブロック';

  @override
  String get metroClaves => 'クラベス';

  @override
  String get metroHihat => 'ハイハット';

  @override
  String get metroNoteRest => '休符';

  @override
  String get metroPlaybackError => 'メトロノームを再生できません。もう一度お試しください。';

  @override
  String metroStepsPerCm(int count) {
    return '1 cm あたり $count ステップ';
  }

  @override
  String get metroSelection => '行を選択または選択解除';

  @override
  String get metroSaveError => 'メトロノームの設定を保存できませんでした。';

  @override
  String get metroTuning => 'チューニング';

  @override
  String get metroAddEffect => 'エフェクトを追加';

  @override
  String get metroRandomMute => 'ランダムミュート';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'ランダムミュート、$percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'ミュートする確率 $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'すべての音符をミュート';

  @override
  String get metroNoNotesMuted => '音符をミュートしない';

  @override
  String get metroStartAtNthCycle => '開始するサイクル';

  @override
  String metroStartAtNthCycleValue(int count) {
    return '$count 周目から開始';
  }

  @override
  String get metroValueMustBeGreaterThanZero => '0 より大きい値を入力してください。';

  @override
  String get metroModifyBpm => 'テンポ変更';

  @override
  String get metroChangeBy => '変化量';

  @override
  String get metroEvery => '変更間隔';

  @override
  String get metroCycles => '周期';

  @override
  String get metroStopAt => '目標テンポ';

  @override
  String get metroStopPlaybackAtLimit => '目標に達したら再生を停止';

  @override
  String get metroPlaybackStopsAtLimit => '目標に達すると再生が停止します';

  @override
  String get metroLimitReached => '目標に到達';

  @override
  String metroModifyBpmLimit(String limit) {
    return '$limit bpm まで';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    return '$count 周期ごとに $delta bpm';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return '変化量（$delta bpm）は設定された刻み幅（$step bpm）の倍数ではないため、テンポは丸められます。';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return '目標（$limit bpm）は設定範囲（$minimum～$maximum bpm）外のため到達できません。';
  }

  @override
  String get metroStopPlayback => '再生を停止';

  @override
  String get metroCyclesUntilStop => '停止までの周期数';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return '$count 周期後に停止';
  }

  @override
  String get metroTapAutoStart => '自動開始';

  @override
  String get metroPlayAfterTaps => '再生開始までのタップ回数';

  @override
  String metroTapCount(int count) {
    return 'タップ入力（$count）';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    return '$count 回タップして再生';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'タップを続けて精度を上げる（$count）';
  }

  @override
  String get metroStopwatch => 'ストップウォッチ';

  @override
  String get metroTakeTime => '時間を計測';

  @override
  String get metroCountBars => '小節を数える';

  @override
  String get metroCountBeats => '拍を数える';

  @override
  String metroTimeInterval(String seconds) {
    return '時間間隔：$seconds 秒';
  }

  @override
  String get metroSecondsWord => '秒';

  @override
  String get metroBars => '小節';

  @override
  String get metroBeats => '拍';

  @override
  String metroSeconds(String seconds) {
    return '$seconds 秒';
  }

  @override
  String get metroScene => 'シーン';

  @override
  String get metroScenes => 'シーン';

  @override
  String get metroSceneName => 'シーン名';

  @override
  String get metroSaveScene => 'シーンを保存';

  @override
  String get metroSaveAs => '名前を付けて保存…';

  @override
  String get metroEditScene => 'シーンを編集';

  @override
  String get metroCopyScene => 'シーンをコピー';

  @override
  String get metroNewScene => '新規';

  @override
  String get metroNoScenes => '保存されたシーンはありません。';

  @override
  String get metroCompactView => 'コンパクト表示';

  @override
  String get metroDetailedView => '詳細表示';

  @override
  String get metroFollowTheme => 'メインテーマに合わせる';

  @override
  String get metroPreviousScene => '前のシーン';

  @override
  String get metroNextScene => '次のシーン';

  @override
  String metroLoadScenes(int count) {
    return '$count 件のシーンを読み込みました。';
  }

  @override
  String get metroShareScenes => '項目を共有';

  @override
  String get metroExportScenes => 'ファイルに保存';

  @override
  String get metroImportScenes => 'ファイルから読み込み';

  @override
  String get metroNoScenesToSave => '保存できる項目がありません。';

  @override
  String get metroNoScenesToShare => '共有できる項目がありません。';

  @override
  String get metroSceneWriteFailed => 'ファイルへの書き込みに失敗しました';

  @override
  String get metroSounds => '音色';

  @override
  String get metroPercussion => '打楽器';

  @override
  String get metroSineWaves => '正弦波';

  @override
  String get metroSoundEditor => '音色エディタ';

  @override
  String get metroChooseSound => '音色を選択';

  @override
  String get metroOpenFile => 'ファイルを開く';

  @override
  String get metroBuiltInSound => '内蔵音色を選択';

  @override
  String get metroBankName => '音色バンク名';

  @override
  String get metroCopyNoun => 'コピー';

  @override
  String get metroSine => '正弦波';

  @override
  String get metroDuration => '長さ';

  @override
  String get metroSoundLoading => '読み込み中…';

  @override
  String metroSoundShortened(String seconds) {
    return '$seconds 秒に短縮しました。';
  }

  @override
  String metroSoundImported(String seconds) {
    return '$seconds 秒を読み込みました。';
  }

  @override
  String get metroSoundFailed => 'ファイルを読み込めませんでした。';

  @override
  String get metroVibrationDuration => '振動時間';

  @override
  String get metroAudition => '試聴';

  @override
  String get metroCreateBank => '音色バンクを作成';

  @override
  String get metroVisualization => '視覚効果';

  @override
  String get metroDelayVisualEffects => '視覚効果の遅延';

  @override
  String get metroSpeedSelection => 'テンポの選択';

  @override
  String get metroVibration => '振動';

  @override
  String get metroVibratingNotes => '音符に合わせて振動';

  @override
  String get metroVibrationStrength => '振動の強さ';

  @override
  String get metroVibrationDelay => '振動の遅延';

  @override
  String metroMilliseconds(int value) {
    return '$value ミリ秒';
  }

  @override
  String get metroSampleRate => 'サンプリング周波数';

  @override
  String get metroQueue => '音声バッファ';

  @override
  String get metroTranslations => '翻訳';

  @override
  String get metroAudioApi => 'オーディオ API';
}
