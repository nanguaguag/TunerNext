// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'Máy lên dây';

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
  String get windowingFunction => 'Hàm cửa sổ';

  @override
  String get windowHamming => 'Cửa sổ Hamming';

  @override
  String get windowHann => 'Cửa sổ Hann';

  @override
  String get noWindow => 'Không dùng hàm cửa sổ';

  @override
  String get appearance => 'Chủ đề';

  @override
  String get darkAppearance => 'Giao diện tối';

  @override
  String get lightAppearance => 'Giao diện sáng';

  @override
  String get systemAppearance => 'Theo cài đặt hệ thống';

  @override
  String get darkAppearanceShort => 'Tối';

  @override
  String get lightAppearanceShort => 'Sáng';

  @override
  String get systemAppearanceShort => 'Mặc định hệ thống';

  @override
  String get settings => 'Cài đặt';

  @override
  String get overlap => 'Chồng lấp cửa sổ';

  @override
  String get windowSize => 'Kích thước cửa sổ';

  @override
  String get minimumFrequency => 'Tần số tối thiểu: ';

  @override
  String get pitchHistoryDuration => 'Thời lượng lịch sử cao độ';

  @override
  String get pitchHistoryNumFaultyValues => 'Chuyển sang nốt mới';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sau $count kết quả tương tự',
      one: 'Chuyển ngay sang cao độ mới',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Trung bình trượt';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trung bình $count kết quả cao độ',
      one: 'Không lấy trung bình',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Giới thiệu';

  @override
  String aboutMessage(String version) {
    return 'Ứng dụng Tuner\nPhiên bản: $version\nGiấy phép: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Đặt lại tất cả cài đặt';

  @override
  String get resetSettingsPrompt =>
      'Bạn có chắc chắn muốn đặt lại tất cả cài đặt không?';

  @override
  String get yes => 'Có';

  @override
  String get no => 'Không';

  @override
  String get autocorrelation => 'tự tương quan';

  @override
  String get pitchHistory => 'lịch sử cao độ';

  @override
  String get spectrum => 'phổ tần số';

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
  String get keepScreenOn => 'Luôn bật màn hình';

  @override
  String get displayOnLockScreen => 'Hiển thị trên màn hình khóa';

  @override
  String get samples => 'mẫu';

  @override
  String get scientificMode => 'Chế độ khoa học';

  @override
  String get toleranceInCents => 'Độ dung sai';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Chuyên gia';

  @override
  String get basic => 'Cơ bản';

  @override
  String get others => 'Khác';

  @override
  String get chromatic => 'Bán âm (Chromatic)';

  @override
  String get guitarEadgbe => 'Guitar 6 dây';

  @override
  String get bassEadg => 'Bass 4 dây';

  @override
  String get bassBeadg => 'Bass 5 dây';

  @override
  String get ukuleleGcea => 'Đàn Ukulele';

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
  String get notation => 'Ký hiệu nốt';

  @override
  String get notationRegional => 'Theo khu vực';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Xướng âm (Solfège)';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Quốc tế';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Violin';

  @override
  String get abort => 'Hủy bỏ';

  @override
  String get instrumentName => 'Tên nhạc cụ';

  @override
  String get addNote => 'Thêm nốt';

  @override
  String get deleteNote => 'Xóa nốt';

  @override
  String get latelyDetectedNotes => 'Các nốt phát hiện gần đây';

  @override
  String get done => 'Xong';

  @override
  String get editInstrument => 'Chỉnh sửa nhạc cụ';

  @override
  String get predefinedItems => 'Mặc định';

  @override
  String get customItem => 'Tùy chỉnh';

  @override
  String fileEmpty(String filename) {
    return 'Tệp trống: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Tệp không hợp lệ: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã xóa $count mục',
      one: 'Đã xóa $count mục',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Hoàn tác';

  @override
  String get pickIcon => 'Chọn biểu tượng';

  @override
  String copyExtension(String name) {
    return '$name (bản sao)';
  }

  @override
  String get failedToArchiveItems => 'Không thể ghi các mục vào tệp';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang ghi $count mục vào \"$filename\".',
      one: 'Đang ghi $count mục vào \"$filename\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Không có mục nào để lưu.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang tải $count nhạc cụ',
      one: 'Đang tải $count nhạc cụ',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang tải $count luật điệu',
      one: 'Đang tải $count luật điệu',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang tải $count thang giãn',
      one: 'Đang tải $count thang giãn',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Thay thế danh sách hiện tại';

  @override
  String get prependCurrentList => 'Thêm vào đầu danh sách';

  @override
  String get appendCurrentList => 'Thêm vào cuối danh sách';

  @override
  String get share => 'Chia sẻ mục';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang chia sẻ $count mục',
      one: 'Đang chia sẻ $count mục',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Tải từ tệp';

  @override
  String get saveToDisk => 'Lưu vào tệp';

  @override
  String get preferFlat => 'Ưu tiên ♭ thay cho ♯';

  @override
  String get violaCgda => 'Đàn Viola';

  @override
  String get celloCgda => 'Đàn Cello';

  @override
  String get doubleBassEadg => 'Đàn Contrabass';

  @override
  String get equalTemperament12 => 'Bình quân luật';

  @override
  String equalTemperamentX(int divisions) {
    return 'Bình quân luật $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nốt mỗi quãng tám',
      one: '$count nốt mỗi quãng tám',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Luật Pythagoras';

  @override
  String get pythagoreanTuningAbbr => 'Pythagoras';

  @override
  String get pureTuning => 'Luật thuần khiết';

  @override
  String get pureTuningDesc => 'Âm giai bất đối xứng giới hạn 5';

  @override
  String get pureTuningAbbr => 'Thuần khiết';

  @override
  String get quarterCommaMeanTone => 'Luật trung âm ¼ comma';

  @override
  String get quarterCommaMeanToneDesc => 'Quãng 3 trưởng thuần khiết';

  @override
  String get quarterCommaMeanToneAbbr => 'Trung âm ¼ comma';

  @override
  String get thirdCommaMeanTone => 'Luật trung âm ⅓ comma';

  @override
  String get thirdCommaMeanToneDesc => 'Quãng 3 thứ thuần khiết';

  @override
  String get thirdCommaMeanToneAbbr => 'Trung âm ⅓ comma';

  @override
  String get fifthCommaMeanTone => 'Luật trung âm ⅕ comma';

  @override
  String get fifthCommaMeanToneDesc => 'Nửa cung tự nhiên thuần khiết';

  @override
  String get fifthCommaMeanToneAbbr => 'Trung âm ⅕ comma';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Chia ¼ comma';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Chia ⅓ comma';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Cách chia ¼ comma khác';

  @override
  String get werckmeisterVAbbr => 'Werckmeister V';

  @override
  String get werckmeisterVi => 'Werckmeister VI';

  @override
  String get werckmeisterViDesc => 'Hệ bảy bậc';

  @override
  String get werckmeisterViAbbr => 'Werckmeister VI';

  @override
  String get kirnberger1 => 'Kirnberger I';

  @override
  String get kirnberger1Desc => 'Một comma đồng âm';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Chia ½ comma đồng âm';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Chia ¼ comma đồng âm';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Cho làng quê, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Cho thị trấn nhỏ, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Cho thành phố lớn, 1732';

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
  String get referenceFrequency => 'Tần số chuẩn';

  @override
  String get referenceNote => 'Nốt chuẩn';

  @override
  String get frequency => 'Tần số';

  @override
  String get temperament => 'Luật điệu';

  @override
  String get rootNote => 'Nốt chủ';

  @override
  String get testTuning => 'Thử lên dây';

  @override
  String get details => 'Chi tiết';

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
      'pC: Comma Pythagoras, 531441⁄524288\nsC: Comma đồng âm, 81⁄80\nsch: Schisma, 32805⁄32768';

  @override
  String get circleOfFifths => 'Vòng quãng năm';

  @override
  String get setDefault => 'Đặt lại mặc định';

  @override
  String get acknowledged => 'Đã hiểu';

  @override
  String get blackNightMode => 'Nền đen tuyền ở chế độ tối';

  @override
  String get systemColorAccents => 'Màu nhấn theo hệ thống';

  @override
  String get incorrectTemperament => 'Luật điệu không tương thích!';

  @override
  String get keySignatureSharp =>
      'Hóa biểu: thêm một dấu thăng hoặc bớt một dấu giáng';

  @override
  String get keySignatureFlat =>
      'Hóa biểu: thêm một dấu giáng hoặc bớt một dấu thăng';

  @override
  String get staffClef => 'Khóa nhạc';

  @override
  String get staffTargetShort => 'Mục tiêu';

  @override
  String get staffCurrentShort => 'Hiện tại';

  @override
  String get staffDeviationShort => 'Độ lệch';

  @override
  String get staffClefGrand => 'Piano (khóa Sol và Fa)';

  @override
  String get staffClefTreble => 'Khóa Sol';

  @override
  String get staffClefTenor => 'Khóa Tenor (Sol quãng tám)';

  @override
  String get staffClefBass => 'Khóa Fa';

  @override
  String get chromaticAsStaff => 'Hiển thị khuông nhạc ở chế độ bán âm';

  @override
  String get chromaticAsStaffSummary =>
      'Hiển thị nốt mục tiêu trên khuông nhạc thay cho danh sách';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Luật điệu mới cần điều chỉnh nốt chuẩn!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Thu mẫu';

  @override
  String captureDuration(int seconds) {
    return 'Thời lượng thu: $seconds giây';
  }

  @override
  String get noCaptureDuration => 'Tắt thu mẫu';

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
  String get extendedQuarterCommaMeanTone => 'Trung âm ¼ comma mở rộng';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Quãng 3 trưởng thuần khiết, 15 nốt';

  @override
  String get extendedQuarterCommaMeanToneAbbr => 'Mở rộng ¼ comma';

  @override
  String get sensitivity => 'Độ nhạy';

  @override
  String get deleteItems => 'Xóa các mục';

  @override
  String get databaseEmptyShare => 'Không có mục nào để chia sẻ.';

  @override
  String get audioRecordPermissionRationale =>
      'Cấp quyền micro để bắt đầu lên dây.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Không hỗ trợ ghi âm với cài đặt hiện tại (lỗi $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Không thể truy cập micro. Ứng dụng khác có thể đang dùng.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Ghi âm từ micro thất bại (lỗi $error). Ứng dụng khác có thể đang dùng.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Đang ghi tệp WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Không thể ghi tệp WAV.';

  @override
  String get instruments => 'Nhạc cụ';

  @override
  String get edit => 'Sửa';

  @override
  String get copy => 'Sao chép';

  @override
  String get delete => 'Xóa';

  @override
  String get temperaments => 'Luật điệu';

  @override
  String get save => 'Lưu';

  @override
  String get temperamentEditor => 'Chỉnh sửa luật điệu';

  @override
  String get noteNumber => 'Số lượng nốt';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Dịch quãng tám';

  @override
  String get ratio => 'tỉ lệ';

  @override
  String get temperamentName => 'Tên luật điệu';

  @override
  String get temperamentAbbreviation => 'Tên viết tắt';

  @override
  String get temperamentDescription => 'Mô tả';

  @override
  String get decreasingValueError => 'Giá trị phải lớn hơn giá trị trước đó.';

  @override
  String get missingNoteName => 'Thiếu tên nốt.';

  @override
  String get missingValue => 'Thiếu giá trị cent hoặc tỉ lệ.';

  @override
  String get duplicateNoteName => 'Tên nốt bị trùng.';

  @override
  String get invalidValue => 'Giá trị không hợp lệ.';

  @override
  String maximumValueExceeded(int max) {
    return 'Vượt quá giá trị tối đa $max.';
  }

  @override
  String get edoTemperaments => 'Luật điệu chia đều';

  @override
  String get otherTemperaments => 'Luật điệu khác';

  @override
  String get customTemperaments => 'Luật điệu tùy chỉnh';

  @override
  String get searchTemperamentsHint => 'Tìm luật điệu (ví dụ: 19-EDO, Pure)...';

  @override
  String get notationVietnamese => 'Việt Nam';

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
  String get useDefault => 'Dùng mặc định';

  @override
  String get detectFrequency => 'Nhận diện tần số';

  @override
  String get stretch => 'Độ giãn';

  @override
  String get stretchTuning => 'Lên dây giãn (Stretch tuning)';

  @override
  String get noStretchTuning => 'Không giãn';

  @override
  String get stretchTuningOff => 'Đã tắt lên dây giãn.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Dữ liệu Railsback (trung bình)';

  @override
  String get name => 'Tên';

  @override
  String get description => 'Mô tả';

  @override
  String get stretchTuningEditor => 'Chỉnh sửa độ giãn';

  @override
  String get stretchTuningInfo => 'Thông tin độ giãn';

  @override
  String get stretchedFrequency => 'Tần số đã giãn';

  @override
  String get inputIsNoNumber => 'Giá trị nhập không phải số hợp lệ.';

  @override
  String get valueMustBeLargerZero => 'Giá trị phải lớn hơn 0.';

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
    return 'Tần số giãn phải tăng nghiêm ngặt (trước: $prev Hz, hiện tại: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Khoa học';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtz đánh số';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Cách ghi quãng tám';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Mặc định hệ thống';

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
  String get advancedAcousticDsp => 'DSP âm học nâng cao';

  @override
  String get pitchAlgorithm => 'Thuật toán nhận diện cao độ';

  @override
  String get pitchAlgorithmSummary =>
      'Chọn thuật toán theo dõi tần số (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Tự tương quan + Vocoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Thuật toán nền tảng kết hợp tự tương quan miền thời gian và vocoder pha FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Vocoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Nội suy FFT phức 3 điểm để tránh nhảy pha ở nốt cao.';

  @override
  String get pitchAlgoMpm => 'MPM (Phương pháp McLeod)';

  @override
  String get pitchAlgoMpmDescription =>
      'Hàm hiệu bình phương chuẩn hóa (NSDF) giúp loại bỏ lỗi nhảy quãng tám.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Khớp họa âm hai chiều kèm bù phi điều hòa, rất tốt khi thiếu âm cơ bản.';

  @override
  String get pitchAlgoPyin => 'pYIN (Theo dõi xác suất liên tục)';

  @override
  String get pitchAlgoPyinDescription =>
      'Theo dõi đa ứng viên xác suất với làm mượt liên tục theo thời gian.';

  @override
  String get octaveJumpGate => 'Cổng chặn nhảy quãng tám khi gảy';

  @override
  String get octaveJumpGateSummary =>
      'Loại bỏ hiện tượng nhảy quãng tám nhất thời lúc mới phát âm.';

  @override
  String get medianFilter => 'Bộ lọc trung vị chống rung';

  @override
  String get medianFilterSummary =>
      'Áp dụng bộ lọc trung vị 3 mẫu trước trung bình trượt để loại bỏ nhiễu đơn lẻ.';

  @override
  String get acousticWeighting => 'Trọng số âm học';

  @override
  String get acousticWeightingSummary =>
      'Áp dụng đường cong A để giảm nhiễu ù điện lưới 50/60 Hz và tiếng ồn nền.';

  @override
  String get acousticWeightingNone => 'Phẳng (Không trọng số)';

  @override
  String get acousticWeightingNoneDescription =>
      'Đáp ứng tần số tuyến tính không lọc.';

  @override
  String get acousticWeightingA => 'Trọng số A (Thính giác người)';

  @override
  String get acousticWeightingADescription =>
      'Đường cong IEC 61672 A; giảm mạnh tiếng ù trầm và ồn nền (Khuyên dùng).';

  @override
  String get acousticWeightingC => 'Trọng số C (Âm lượng lớn)';

  @override
  String get acousticWeightingCDescription =>
      'Đường cong C tiêu chuẩn cho mức áp suất âm thanh lớn.';

  @override
  String get instrumentTuner => 'Lên dây nhạc cụ';

  @override
  String get scientificTuner => 'Máy đo khoa học';

  @override
  String get selectInstrument => 'Chọn nhạc cụ';

  @override
  String get referencePitchDialogTitle => 'Tần số chuẩn A4 (Hz)';

  @override
  String get unlock => 'Mở khóa';

  @override
  String get retry => 'Thử lại';

  @override
  String get dismiss => 'Đóng';

  @override
  String get resetTo440hz => 'Đặt lại 440 Hz';

  @override
  String get exportWav => 'Xuất WAV';

  @override
  String recordingExported(String filename) {
    return 'Đã xuất bản ghi: $filename';
  }

  @override
  String get noRecordingData => 'Không có dữ liệu ghi âm để xuất';

  @override
  String exportFailed(String error) {
    return 'Xuất thất bại: $error';
  }

  @override
  String get restoreAutoDetection => 'Khôi phục tự động nhận diện';

  @override
  String lockedString(String note) {
    return 'Dây đang khóa: $note';
  }

  @override
  String get italian => 'Tiếng Ý';

  @override
  String get russian => 'Tiếng Nga';

  @override
  String get japanese => 'Tiếng Nhật';

  @override
  String get portuguese => 'Tiếng Bồ Đào Nha';

  @override
  String get czech => 'Tiếng Séc';

  @override
  String get swedish => 'Tiếng Thụy Điển';

  @override
  String get spanish => 'Tiếng Tây Ban Nha';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get keepScreenOnDesc => 'Ngăn màn hình tắt trong khi lên dây';

  @override
  String get toleranceDesc => 'Ngưỡng sai số cho đèn báo chính xác màu xanh';

  @override
  String get preferFlatDesc => 'Hiển thị dấu hóa dạng giáng (♭) thay vì thăng';

  @override
  String get chromaticAsStaffDesc => 'Hiển thị khuông nhạc trong chế độ bán âm';

  @override
  String get sensitivityDesc => 'Ngưỡng khuếch đại đầu vào để phát hiện cao độ';

  @override
  String get octaveJumpGateDesc =>
      'Loại bỏ nhân đôi họa âm tạm thời khi tấn công âm';

  @override
  String get medianFilterDesc =>
      'Lọc các đỉnh bất thường của khung hình đơn lẻ';

  @override
  String get scientificModeDesc => 'Bật chế độ xem phổ FFT và tự tương quan';

  @override
  String get numMovingAverageDesc =>
      'Số khung trong bộ đệm làm mượt trung bình trượt';

  @override
  String get windowSizeDesc => 'Độ dài bộ đệm phân tích tính theo mẫu';

  @override
  String get pitchSearchFloor => 'Giới hạn tìm kiếm dưới';

  @override
  String get overlapDesc => 'Độ chồng lấp giữa các cửa sổ phân tích liên tiếp';

  @override
  String get pitchHistoryDurationDesc =>
      'Khung thời gian hiển thị trên biểu đồ lịch sử cao độ';

  @override
  String get jumpToNewPitchDirect => 'Chuyển thẳng sang cao độ mới';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Sau $count kết quả tương đồng';
  }

  @override
  String get audioCaptureDesc => 'Dung lượng bộ đệm WAV (0 giây tắt nút xuất)';

  @override
  String get audioCaptureDisabled => 'Đã tắt';

  @override
  String get displayOnLockScreenDesc =>
      'Cho phép máy lên dây hoạt động trên màn hình khóa';

  @override
  String get resetAllSettingsDesc => 'Khôi phục toàn bộ thông số mặc định';

  @override
  String get aboutTunerDesc => 'Phiên bản và thông số kiến trúc';

  @override
  String get resetSettingsConfirmTitle => 'Đặt lại cài đặt';

  @override
  String get resetSettingsConfirmMessage =>
      'Bạn có chắc chắn muốn khôi phục mọi cài đặt về mặc định không? Hành động này không thể hoàn tác.';

  @override
  String get algorithmMpmDesc =>
      'Độ chính xác cao, chống lỗi nhảy quãng tám mạnh mẽ.';

  @override
  String get algorithmTwmDesc =>
      'Khớp phổ họa âm cho âm sắc giàu hoặc phi điều hòa.';

  @override
  String get algorithmClassicDesc => 'Tự tương quan FFT với khớp đỉnh parabol.';

  @override
  String get algorithmJacobsenDesc =>
      'Nội suy phase vocoder phức 3 điểm cải tiến.';

  @override
  String get algorithmPyinDesc =>
      'Theo dõi đường đi xác suất Viterbi qua các khung.';

  @override
  String get weightingNone => 'Không (Phẳng)';

  @override
  String get weightingNoneDesc => 'Phổ tần số tuyến tính thô không trọng số.';

  @override
  String get windowingTophatDesc =>
      'Không suy giảm cửa sổ (độ phân giải tần số cao nhất).';

  @override
  String get windowingHammingDesc => 'Suy giảm búp phụ vừa phải (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Cửa sổ cos² mượt với độ dốc búp phụ mạnh.';

  @override
  String get pureBlackOled => 'Đen thuần (OLED)';

  @override
  String get cancel => 'Hủy';

  @override
  String get confirm => 'Xác nhận';

  @override
  String get actions => 'Thao tác';

  @override
  String get searchStretchTuningsHint => 'Tìm thang giãn...';

  @override
  String get deleteStretchTuning => 'Xóa thang giãn';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Bạn có chắc muốn xóa \"$name\"?';
  }

  @override
  String get newStretchTuning => 'Thang giãn mới';

  @override
  String get noStretchPointsDefined =>
      'Chưa có điểm giãn nào.\nNhấn + để thêm.';

  @override
  String get editStretchPoint => 'Sửa điểm giãn';

  @override
  String get addStretchPoint => 'Thêm điểm giãn';

  @override
  String get frequencyHz => 'Tần số (Hz)';

  @override
  String get stretchCents => 'Độ giãn (Cent)';

  @override
  String get frequencyMustBeIncreasing => 'Phải lớn hơn điểm trước';

  @override
  String get createNewStretchTuning => 'Tạo thang giãn mới';

  @override
  String get predefinedSection => 'MẶC ĐỊNH';

  @override
  String get customSection => 'TÙY CHỈNH';

  @override
  String get searchInstruments => 'Tìm nhạc cụ...';

  @override
  String get customInstruments => 'Nhạc cụ tùy chỉnh';

  @override
  String get predefinedInstruments => 'Nhạc cụ mặc định';

  @override
  String get newInstrument => 'Nhạc cụ mới';

  @override
  String get deleteInstrument => 'Xóa nhạc cụ';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Bạn có chắc muốn xóa \"$name\"?';
  }

  @override
  String get instrumentNameEmpty => 'Tên nhạc cụ không được để trống';

  @override
  String get addString => 'Thêm dây';

  @override
  String get deleteString => 'Xóa dây';

  @override
  String get selectIcon => 'Chọn biểu tượng';

  @override
  String get duplicate => 'Nhân bản';

  @override
  String get guitarDropD => 'Guitar 6 dây (Drop D)';

  @override
  String get guitarDadgad => 'Guitar 6 dây (DADGAD)';

  @override
  String get guitarOpenD => 'Guitar 6 dây (Open D)';

  @override
  String get guitarOpenG => 'Guitar 6 dây (Open G)';

  @override
  String get banjo => 'Đàn Banjo 5 dây';

  @override
  String get mandolin => 'Đàn Mandolin';

  @override
  String get viola => 'Đàn Viola';

  @override
  String get uiSection => 'Giao diện & Hiển thị';

  @override
  String get waveformStrokeWidth => 'Độ dày nét sóng';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Độ dày nét đồ thị cao độ: $width px';
  }

  @override
  String get aboutApp => 'Giới thiệu';

  @override
  String get aboutAppSummary =>
      'Phiên bản, mã nguồn, giấy phép và thông báo bên thứ ba';

  @override
  String get appDescription =>
      'Máy lên dây đa nền tảng độ chính xác cao với thuật toán DSP âm học tiên tiến và luật điệu lịch sử.';

  @override
  String get version => 'Phiên bản';

  @override
  String get sourceCode => 'Kho mã nguồn';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Giấy phép';

  @override
  String get licenseGpl => 'Giấy phép Công cộng GNU v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'Giấy phép Công cộng GNU v3.0';

  @override
  String get thirdPartyLicenses => 'Giấy phép bên thứ ba';

  @override
  String get thirdPartyLicensesSummary =>
      'Giấy phép phần mềm mã nguồn mở và thông báo bản quyền';

  @override
  String get viewDetails => 'Xem chi tiết';

  @override
  String get notationSettings => 'Hệ thống ký hiệu';

  @override
  String get notationSettingsSummary =>
      'Quy ước tên nốt và kiểu hiển thị quãng tám';

  @override
  String get octaveNotation => 'Ký hiệu quãng tám';

  @override
  String get notationStandard => 'Tiêu chuẩn (Khu vực)';

  @override
  String get notationStandardDesc =>
      'Tên nốt theo khu vực (C, D, E, F, G, A, B/H tùy ngôn ngữ)';

  @override
  String get notationInternationalDesc =>
      'Tên Latinh quốc tế dùng B (không dùng H)';

  @override
  String get notationSolfegeDesc =>
      'Âm tiết Do cố định (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Ký hiệu Swara cổ điển Nam Ấn Độ (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Ký hiệu Swara cổ điển Bắc Ấn Độ với biến thể Komal và Tivra';

  @override
  String get notationByzantineDesc =>
      'Tên nốt phụng vụ Byzantine truyền thống (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Tên nốt ngũ cung truyền thống Việt Nam (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Khoa học (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Ký hiệu âm học khoa học dùng chỉ số nguyên';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Ký hiệu Helmholtz cổ điển dùng dấu phẩy trên và dưới';

  @override
  String get mpmParams => 'Thông số thuật toán MPM';

  @override
  String get mpmCutoffClarity => 'Ngưỡng độ rõ';

  @override
  String get mpmCutoffClaritySummary =>
      'Ngưỡng hiệu bình phương chuẩn hóa cho phát hiện tuần hoàn';

  @override
  String get mpmPeakThresholdRatio => 'Tỉ lệ ngưỡng đỉnh';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Tỉ lệ đỉnh tối đa để chấp nhận đỉnh hạ hòa âm';

  @override
  String get twmParams => 'Thông số thuật toán TWM';

  @override
  String get twmMaxHarmonics => 'Số họa âm đánh giá tối đa';

  @override
  String get twmMaxHarmonicsSummary =>
      'Số đỉnh họa âm so sánh với âm cơ bản ứng viên';

  @override
  String get twmInharmonicity => 'Độ phi điều hòa dây (B)';

  @override
  String get twmInharmonicitySummary =>
      'Hệ số tán sắc dây cứng cho đàn piano và harpsichord';

  @override
  String get twmMaxMismatchError => 'Ngưỡng lỗi sai lệch tối đa';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Ngưỡng loại bỏ mẫu đỉnh phổ không khớp';

  @override
  String get staffDisplaySettings => 'Tùy chọn hiển thị khuông nhạc';

  @override
  String get showStaffTargetNote => 'Hiện nốt mục tiêu trên khuông nhạc';

  @override
  String get showStaffTargetNoteSummary =>
      'Hiển thị nốt chuẩn trên khuông nhạc cổ điển';

  @override
  String get showStaffCurrentNote => 'Hiện cao độ hiện tại trên khuông nhạc';

  @override
  String get showStaffCurrentNoteSummary =>
      'Hiển thị cao độ đo được theo thời gian thực trên khuông nhạc';

  @override
  String get information => 'Thông tin';

  @override
  String get importAndAnalyzeAudio => 'Nhập & Phân tích âm thanh';

  @override
  String get importAudioTitle => 'Nhập âm thanh để phân tích';

  @override
  String get selectAudioSourcePrompt =>
      'Chọn nguồn âm thanh để phân tích ngoại tuyến:';

  @override
  String get chooseAudioFileTitle => 'Chọn tệp âm thanh từ thiết bị...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Đang giải mã và phân tích âm thanh...';

  @override
  String get audioDecodingNoticeTitle => 'Thông báo giải mã âm thanh';

  @override
  String failedToLoadAudio(String error) {
    return 'Không thể tải âm thanh: $error\n\nĐịnh dạng hỗ trợ: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Đã lưu ảnh chụp WAV: $target ($bytes byte)';
  }

  @override
  String get noCapturedAudioToExport => 'Chưa có âm thanh ghi được để xuất';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Không thể lưu WAV: $error';
  }

  @override
  String get audioPitchAnalysis => 'Phân tích cao độ âm thanh';

  @override
  String get reanalyzeAudio => 'Phân tích lại âm thanh';

  @override
  String get analyze => 'Phân tích';

  @override
  String get changeAlgorithmWeighting => 'Đổi thuật toán / trọng số';

  @override
  String get openAnotherAudioFile => 'Mở tệp âm thanh khác';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Phân tích lại thất bại: $error';
  }

  @override
  String get playAction => 'Phát';

  @override
  String get pauseAction => 'Tạm dừng';

  @override
  String get muteAction => 'Tắt tiếng';

  @override
  String get unmuteAction => 'Bật tiếng';

  @override
  String framesCount(int count) {
    return '$count khung';
  }

  @override
  String samplesCount(int count) {
    return '$count mẫu';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Âm giai: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Máy lên dây âm học chính xác cao';

  @override
  String get scaleIntervals => 'Quãng âm giai';

  @override
  String get noteColumn => 'Nốt';

  @override
  String get centsColumn => 'Cent';

  @override
  String get ratioColumn => 'Tỉ lệ';

  @override
  String get centsOffsetColumn => 'Độ lệch (cent)';

  @override
  String get scaleDegreeIntervalsCents => 'Quãng các bậc âm giai (Cent)';

  @override
  String get harmonicFrequencyRatios => 'Tỉ lệ tần số họa âm';

  @override
  String get commaLegend =>
      'PC = Comma Pythagoras (531441/524288), SC = Comma đồng âm (81/80), S = Schisma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Âm chủ: $root';
  }

  @override
  String get fifthColumn => 'Quãng năm';

  @override
  String get modificationColumn => 'Điều chỉnh';

  @override
  String get offsetColumn => 'Độ lệch';

  @override
  String fifthIndex(int index) {
    return 'Quãng năm $index';
  }

  @override
  String get closingGap => 'Độ hở khép vòng';

  @override
  String get closingFifthFC => 'F – C (khép vòng)';

  @override
  String get importScl => 'Nhập .scl';

  @override
  String get exportScl => 'Xuất .scl';

  @override
  String get exportSclTitle => 'Xuất Scala (.scl)';

  @override
  String get newCustomTemperament => 'Luật điệu tùy chỉnh mới';

  @override
  String get invalidSclFile => 'Tệp Scala (.scl) không hợp lệ.';

  @override
  String failedToImportScl(String error) {
    return 'Nhập .scl thất bại: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Xuất .scl thất bại: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Xóa luật điệu tùy chỉnh \"$name\"?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count bậc mỗi quãng tám';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Phải > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Sửa tên nốt #$index';
  }

  @override
  String get noteNameLabel => 'Tên nốt';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Nhập số bậc âm giai mỗi quãng tám ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Vui lòng nhập một số';

  @override
  String get invalidInteger => 'Số nguyên không hợp lệ';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Phải nằm trong khoảng $min đến $max';
  }

  @override
  String get invalidStretchTuningFile => 'Tệp thang giãn không hợp lệ.';

  @override
  String importedStretchName(int index) {
    return 'Thang giãn đã nhập $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Nhập thang giãn thất bại: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Xuất thang giãn thất bại: $error';
  }

  @override
  String get exportCustomStretchTunings => 'Xuất thang giãn tùy chỉnh';

  @override
  String get importStretchTunings => 'Nhập thang giãn';

  @override
  String get frequencyRequired => 'Cần nhập tần số';

  @override
  String get mustBePositiveNumber => 'Phải là số dương';

  @override
  String get mustBeMax50000Hz => 'Phải <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Tần số đã tồn tại';

  @override
  String get stretchRequired => 'Cần nhập độ giãn';

  @override
  String get mustBeValidNumber => 'Phải là một số hợp lệ';

  @override
  String get mustBeBetweenPlusMinus1200 => 'Phải nằm giữa -1200 và +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Quãng tám $octave';
  }

  @override
  String get standardPresets => 'Giá trị chuẩn';

  @override
  String get preset440Concert => '440 Hz (Hòa nhạc)';

  @override
  String get preset442Symphony => '442 Hz (Giao hưởng)';

  @override
  String get preset415Baroque => '415 Hz (Baroque)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Định dạng số không hợp lệ';

  @override
  String get frequencyMustBeGreaterThanZero => 'Tần số phải lớn hơn 0';

  @override
  String get invalidInstrumentFile => 'Tệp nhạc cụ không hợp lệ.';

  @override
  String failedToImportInstruments(String error) {
    return 'Nhập nhạc cụ thất bại: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Xuất nhạc cụ thất bại: $error';
  }

  @override
  String get exportCustomInstruments => 'Xuất nhạc cụ tùy chỉnh';

  @override
  String get importInstruments => 'Nhập nhạc cụ';

  @override
  String get allSemitonesChromatic => 'Tất cả nửa cung (Bán âm)';

  @override
  String get customInstrumentDefaultName => 'Nhạc cụ tùy chỉnh';

  @override
  String stringsPreviewCount(int count) {
    return 'Xem trước dây ($count dây)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Cao độ dây $index: $note';
  }

  @override
  String get accidentalLabel => 'Dấu hóa: ';

  @override
  String get naturalAccidental => 'Bình (♮)';

  @override
  String get sharpAccidental => 'Thăng (♯)';

  @override
  String get flatAccidental => 'Giáng (♭)';

  @override
  String get octaveLabel => 'Quãng tám: ';

  @override
  String get selectClef => 'Chọn khóa nhạc';

  @override
  String get microphoneSilentMuted =>
      'Đầu vào micro đang im lặng (kiểm tra công tắc tắt tiếng).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Quyền micro bị từ chối vĩnh viễn. Mở Cài đặt để cấp quyền.';

  @override
  String get temperamentEditorTitle => 'Trình chỉnh sửa luật điệu';

  @override
  String get numberOfNotesTitle => 'Số lượng nốt';

  @override
  String get deleteLabel => 'Xóa';

  @override
  String get editLabel => 'Sửa';

  @override
  String get oscilloscope => 'Dao động ký';

  @override
  String get shareFile => 'Chia sẻ';

  @override
  String failedToShare(String error) {
    return 'Chia sẻ thất bại: $error';
  }

  @override
  String get showQuickSettingsBar => 'Hiển thị thanh dưới';

  @override
  String get showQuickSettingsBarDesc =>
      'Hiển thị lối tắt cao độ chuẩn, hệ điều âm, dấu hóa và lên dây giãn nở ở phía dưới';

  @override
  String get scientificSections => 'Các mục máy đo khoa học';

  @override
  String get scientificSectionsDesc =>
      'Bật/tắt hoặc sắp xếp lại các bảng trong máy đo khoa học';

  @override
  String get scientificSectionSpectrum => 'Phổ tần số (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Tự tương quan / Dao động ký';

  @override
  String get scientificSectionPitchHistory => 'Lịch sử cao độ';

  @override
  String get scientificSectionNoteStaff => 'Khuông nhạc';

  @override
  String get microphoneAccessTitle => 'Quyền truy cập micrô';

  @override
  String get insufficientAudioForPitch =>
      'Không đủ mẫu âm thanh để phân tích cao độ.';

  @override
  String get playbackUnavailable =>
      'Không thể phát âm thanh. Bạn vẫn có thể xem kết quả phân tích.';

  @override
  String get scrollStringsToCenter => 'Căn giữa danh sách dây';

  @override
  String get scrollToNextMatchingString => 'Chuyển đến dây phù hợp tiếp theo';

  @override
  String get pitchHistoryNoteSpacing => 'Khoảng cách biểu đồ cao độ';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Điều chỉnh khoảng cách dọc giữa các nốt trên biểu đồ';

  @override
  String get pitchHistoryExponentialScale => 'Thang cao độ thực (hàm mũ)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Dùng trục tần số tuyến tính để khoảng cách nốt tăng theo hàm mũ';

  @override
  String get metroAppName => 'Máy đếm nhịp';

  @override
  String get metroSpeed => 'Tốc độ';

  @override
  String get metroBeatNote => 'Đơn vị phách';

  @override
  String get metroSixteenth => 'Nốt móc kép';

  @override
  String get metroEighth => 'Nốt móc đơn';

  @override
  String get metroQuarter => 'Nốt đen';

  @override
  String get metroBeatsPerMinute => 'Số phách mỗi phút';

  @override
  String get metroSound => 'Âm sắc';

  @override
  String get metroNoteValue => 'Trường độ';

  @override
  String get metroRhythm => 'Tiết tấu';

  @override
  String get metroSpeedIncrement => 'Bước tốc độ';

  @override
  String get metroSpeedLimits => 'Giới hạn tốc độ';

  @override
  String get metroMinimumSpeed => 'Tốc độ tối thiểu';

  @override
  String get metroMaximumSpeed => 'Tốc độ tối đa';

  @override
  String get metroSpeedChangingSensitivity => 'Độ nhạy khi đổi tốc độ';

  @override
  String get metroTapIn => 'Gõ nhịp';

  @override
  String get metroAlternate => 'Luân phiên';

  @override
  String get metroBounce => 'Nảy';

  @override
  String get metroBlink => 'Nhấp nháy';

  @override
  String get metroTickVisualization => 'Hiển thị phách';

  @override
  String get metroMinimize => 'Thu gọn';

  @override
  String get metroMaximize => 'Mở rộng';

  @override
  String get metroOff => 'Tắt';

  @override
  String metroLineN(int count) {
    return 'Dòng $count';
  }

  @override
  String get metroAddNoteline => 'Thêm dòng nhạc';

  @override
  String metroNSelected(int count) {
    return 'Đã chọn $count';
  }

  @override
  String get metroReset => 'Đặt lại';

  @override
  String get metroVolume => 'Âm lượng';

  @override
  String metroPercent(int percent) {
    return '$percent%';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Âm lượng, $percent%';
  }

  @override
  String get metroMoveLeft => 'Di chuyển sang trái';

  @override
  String get metroMoveRight => 'Di chuyển sang phải';

  @override
  String get metroMoveDown => 'Di chuyển xuống';

  @override
  String get metroMoveUp => 'Di chuyển lên';

  @override
  String get metroBaseDrum => 'Trống trầm';

  @override
  String get metroSnare => 'Trống lẫy';

  @override
  String get metroSticks => 'Dùi trống';

  @override
  String get metroWoodblock => 'Mõ gỗ';

  @override
  String get metroClaves => 'Thanh phách';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Dấu lặng';

  @override
  String get metroPlaybackError =>
      'Không thể phát máy đếm nhịp. Vui lòng thử lại.';

  @override
  String metroStepsPerCm(int count) {
    return '$count bước mỗi cm';
  }

  @override
  String get metroSelection => 'Chọn hoặc bỏ chọn dòng';

  @override
  String get metroSaveError => 'Không thể lưu cài đặt máy đếm nhịp.';

  @override
  String get metroTuning => 'Lên dây';

  @override
  String get metroAddEffect => 'Thêm hiệu ứng';

  @override
  String get metroRandomMute => 'Tắt tiếng ngẫu nhiên';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Tắt tiếng ngẫu nhiên, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Xác suất tắt tiếng $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Luôn tắt tiếng các nốt';

  @override
  String get metroNoNotesMuted => 'Không tắt tiếng nốt nào';

  @override
  String get metroStartAtNthCycle => 'Chu kỳ bắt đầu';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Bắt đầu từ chu kỳ $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero => 'Giá trị phải lớn hơn 0.';

  @override
  String get metroModifyBpm => 'Thay đổi tốc độ';

  @override
  String get metroChangeBy => 'Thay đổi';

  @override
  String get metroEvery => 'Mỗi';

  @override
  String get metroCycles => 'chu kỳ';

  @override
  String get metroStopAt => 'Dừng ở';

  @override
  String get metroStopPlaybackAtLimit => 'Dừng phát khi đạt giới hạn';

  @override
  String get metroPlaybackStopsAtLimit => 'Sẽ dừng phát khi đạt giới hạn';

  @override
  String get metroLimitReached => 'Đã đạt giới hạn';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Dừng ở $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    return '$delta bpm mỗi $count chu kỳ';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Mức thay đổi ($delta bpm) không phải là bội số của bước đã đặt ($step bpm). Tốc độ sẽ được làm tròn.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Giới hạn ($limit bpm) nằm ngoài phạm vi đã đặt ($minimum–$maximum bpm) nên không thể đạt được.';
  }

  @override
  String get metroStopPlayback => 'Dừng phát';

  @override
  String get metroCyclesUntilStop => 'Số chu kỳ trước khi dừng';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Dừng sau $count chu kỳ';
  }

  @override
  String get metroTapAutoStart => 'Tự động bắt đầu';

  @override
  String get metroPlayAfterTaps => 'Số lần chạm trước khi phát';

  @override
  String metroTapCount(int count) {
    return 'Gõ nhịp ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    return 'Phát sau $count lần chạm';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Tiếp tục chạm để tăng độ chính xác ($count)';
  }

  @override
  String get metroStopwatch => 'Đồng hồ bấm giờ';

  @override
  String get metroTakeTime => 'Đo thời gian';

  @override
  String get metroCountBars => 'Đếm ô nhịp';

  @override
  String get metroCountBeats => 'Đếm phách';

  @override
  String metroTimeInterval(String seconds) {
    return 'Khoảng thời gian: $seconds giây';
  }

  @override
  String get metroSecondsWord => 'giây';

  @override
  String get metroBars => 'ô nhịp';

  @override
  String get metroBeats => 'phách';

  @override
  String metroSeconds(String seconds) {
    return '$seconds giây';
  }

  @override
  String get metroScene => 'Cảnh';

  @override
  String get metroScenes => 'Các cảnh';

  @override
  String get metroSceneName => 'Tên cảnh';

  @override
  String get metroSaveScene => 'Lưu cảnh';

  @override
  String get metroSaveAs => 'Lưu thành…';

  @override
  String get metroEditScene => 'Chỉnh sửa cảnh';

  @override
  String get metroCopyScene => 'Sao chép cảnh';

  @override
  String get metroNewScene => 'Mới';

  @override
  String get metroNoScenes => 'Chưa có cảnh nào được lưu.';

  @override
  String get metroCompactView => 'Chế độ thu gọn';

  @override
  String get metroDetailedView => 'Chế độ chi tiết';

  @override
  String get metroFollowTheme => 'Theo chủ đề chính';

  @override
  String get metroPreviousScene => 'Cảnh trước';

  @override
  String get metroNextScene => 'Cảnh tiếp theo';

  @override
  String metroLoadScenes(int count) {
    return 'Đã tải $count cảnh.';
  }

  @override
  String get metroShareScenes => 'Chia sẻ mục';

  @override
  String get metroExportScenes => 'Lưu vào tệp';

  @override
  String get metroImportScenes => 'Tải từ tệp';

  @override
  String get metroNoScenesToSave => 'Không có mục nào để lưu.';

  @override
  String get metroNoScenesToShare => 'Không có mục nào để chia sẻ.';

  @override
  String get metroSceneWriteFailed => 'Không thể ghi các mục vào tệp';

  @override
  String get metroSounds => 'Âm thanh';

  @override
  String get metroPercussion => 'Bộ gõ';

  @override
  String get metroSineWaves => 'Sóng sin';

  @override
  String get metroSoundEditor => 'Trình sửa âm thanh';

  @override
  String get metroChooseSound => 'Chọn âm thanh';

  @override
  String get metroOpenFile => 'Mở tệp';

  @override
  String get metroBuiltInSound => 'Chọn âm thanh có sẵn';

  @override
  String get metroBankName => 'Tên bộ âm thanh';

  @override
  String get metroCopyNoun => 'Bản sao';

  @override
  String get metroSine => 'Sóng sin';

  @override
  String get metroDuration => 'Thời lượng';

  @override
  String get metroSoundLoading => 'Đang tải…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Đã rút ngắn còn $seconds giây.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Đã nhập $seconds giây.';
  }

  @override
  String get metroSoundFailed => 'Không thể tải tệp.';

  @override
  String get metroVibrationDuration => 'Thời gian rung';

  @override
  String get metroAudition => 'Nghe thử';

  @override
  String get metroCreateBank => 'Tạo bộ âm thanh';

  @override
  String get metroVisualization => 'Hiển thị';

  @override
  String get metroDelayVisualEffects => 'Độ trễ hiệu ứng hình ảnh';

  @override
  String get metroSpeedSelection => 'Chọn tốc độ';

  @override
  String get metroVibration => 'Rung';

  @override
  String get metroVibratingNotes => 'Rung theo nốt nhạc';

  @override
  String get metroVibrationStrength => 'Cường độ rung';

  @override
  String get metroVibrationDelay => 'Độ trễ rung';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Tần số lấy mẫu';

  @override
  String get metroQueue => 'Bộ đệm âm thanh';

  @override
  String get metroTranslations => 'Bản dịch';

  @override
  String get metroAudioApi => 'API âm thanh';
}
