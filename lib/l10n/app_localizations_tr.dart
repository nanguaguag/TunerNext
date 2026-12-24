// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Akort cihazı';

  @override
  String percent(int count) {
    return '%$count';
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
  String get windowingFunction => 'Pencere fonksiyonu';

  @override
  String get windowHamming => 'Hamming penceresi';

  @override
  String get windowHann => 'Hann penceresi';

  @override
  String get noWindow => 'Pencere yok';

  @override
  String get appearance => 'Tema';

  @override
  String get darkAppearance => 'Koyu görünüm';

  @override
  String get lightAppearance => 'Açık görünüm';

  @override
  String get systemAppearance => 'Sistem temasını kullan';

  @override
  String get darkAppearanceShort => 'Koyu';

  @override
  String get lightAppearanceShort => 'Açık';

  @override
  String get systemAppearanceShort => 'Sistem varsayılanı';

  @override
  String get settings => 'Ayarlar';

  @override
  String get overlap => 'Pencere örtüşmesi';

  @override
  String get windowSize => 'Pencere boyutu';

  @override
  String get minimumFrequency => 'En düşük frekans: ';

  @override
  String get pitchHistoryDuration => 'Perde geçmişinin süresi';

  @override
  String get pitchHistoryNumFaultyValues => 'Yeni perdeye geç';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count benzer ölçümden sonra',
      one: 'Yeni perdeye hemen geç',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Hareketli ortalama';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ölçümün ortalaması',
      one: 'Ortalama yok',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Hakkında';

  @override
  String aboutMessage(String version) {
    return 'Akort cihazı\nSürüm $version\nLisans GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Tüm ayarları sıfırla';

  @override
  String get resetSettingsPrompt => 'Tüm ayarlar sıfırlansın mı?';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get autocorrelation => 'özilinti';

  @override
  String get pitchHistory => 'perde geçmişi';

  @override
  String get spectrum => 'spektrum';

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
  String get keepScreenOn => 'Ekranı açık tut';

  @override
  String get displayOnLockScreen => 'Kilit ekranında göster';

  @override
  String get samples => 'örnek';

  @override
  String get scientificMode => 'Bilimsel kip';

  @override
  String get toleranceInCents => 'Tolerans';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Gelişmiş';

  @override
  String get basic => 'Temel';

  @override
  String get others => 'Diğer';

  @override
  String get chromatic => 'Kromatik';

  @override
  String get guitarEadgbe => '6 telli gitar';

  @override
  String get bassEadg => '4 telli bas gitar';

  @override
  String get bassBeadg => '5 telli bas gitar';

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
  String get notation => 'Nota yazımı';

  @override
  String get notationRegional => 'Bölgesel';

  @override
  String get notationRegionalDescription => 'C-D-E-…-B';

  @override
  String get notationSolfege => 'Solfej';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Uluslararası';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Keman';

  @override
  String get abort => 'Vazgeç';

  @override
  String get instrumentName => 'Çalgı adı';

  @override
  String get addNote => 'Nota ekle';

  @override
  String get deleteNote => 'Nota sil';

  @override
  String get latelyDetectedNotes => 'Son algılanan sesler';

  @override
  String get done => 'Bitti';

  @override
  String get editInstrument => 'Çalgıyı düzenle';

  @override
  String get predefinedItems => 'Varsayılan';

  @override
  String get customItem => 'Özel';

  @override
  String fileEmpty(String filename) {
    return 'Dosya boş: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Dosya geçersiz: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe silindi',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get pickIcon => 'Simge seç';

  @override
  String copyExtension(String name) {
    return '$name (kopya)';
  }

  @override
  String get failedToArchiveItems => 'Öğeler dosyaya yazılamadı';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe “$filename” dosyasına yazılıyor.',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Kaydedilecek öğe yok.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çalgı yükleniyor',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ses sistemi yükleniyor',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gerilmiş akort yükleniyor',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Geçerli listeyi değiştir';

  @override
  String get prependCurrentList => 'Listenin başına ekle';

  @override
  String get appendCurrentList => 'Listenin sonuna ekle';

  @override
  String get share => 'Öğeleri paylaş';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count öğe paylaşılıyor',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Dosyadan öğe yükle';

  @override
  String get saveToDisk => 'Öğeleri dosyaya kaydet';

  @override
  String get preferFlat => '♯ yerine ♭ kullan';

  @override
  String get violaCgda => 'Viyola';

  @override
  String get celloCgda => 'Viyolonsel';

  @override
  String get doubleBassEadg => 'Kontrbas';

  @override
  String get equalTemperament12 => 'Eşit aralıklı düzen';

  @override
  String equalTemperamentX(int divisions) {
    return 'Eşit aralıklı düzen $divisions';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oktav başına $count nota',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return 'EDO $divisions';
  }

  @override
  String get pythagoreanTuning => 'Pisagor düzeni';

  @override
  String get pythagoreanTuningAbbr => 'Pisagor';

  @override
  String get pureTuning => 'Doğal düzen';

  @override
  String get pureTuningDesc => '5 limitli asimetrik dizi';

  @override
  String get pureTuningAbbr => 'Doğal';

  @override
  String get quarterCommaMeanTone => '¼ koma orta ton';

  @override
  String get quarterCommaMeanToneDesc => 'Saf büyük üçlüler';

  @override
  String get quarterCommaMeanToneAbbr => '¼ koma orta ton';

  @override
  String get thirdCommaMeanTone => '⅓ koma orta ton';

  @override
  String get thirdCommaMeanToneDesc => 'Saf küçük üçlüler';

  @override
  String get thirdCommaMeanToneAbbr => '⅓ koma orta ton';

  @override
  String get fifthCommaMeanTone => '⅕ koma orta ton';

  @override
  String get fifthCommaMeanToneDesc => 'Saf diyatonik yarım sesler';

  @override
  String get fifthCommaMeanToneAbbr => '⅕ koma orta ton';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => '¼ koma bölümleri';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => '⅓ koma bölümleri';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Diğer ¼ koma bölümleri';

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
  String get kirnberger1Desc => 'Bir sintonik koma';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => '½ sintonik koma bölümleri';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => '¼ sintonik koma bölümleri';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Köy için, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Küçük şehir için, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Büyük şehir için, 1732';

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
  String get referenceFrequency => 'Referans frekansı';

  @override
  String get referenceNote => 'Referans nota';

  @override
  String get frequency => 'Frekans';

  @override
  String get temperament => 'Ses sistemi';

  @override
  String get rootNote => 'Temel nota';

  @override
  String get testTuning => 'Akordu dene';

  @override
  String get details => 'Ayrıntılar';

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
      'pC Pisagor koması 531441⁄524288\nsC Sintonik koma 81⁄80\nsch Şizma 32805⁄32768';

  @override
  String get circleOfFifths => 'Beşliler çemberi';

  @override
  String get setDefault => 'Varsayılana dön';

  @override
  String get acknowledged => 'Anladım';

  @override
  String get blackNightMode => 'Koyu kipte siyah arka plan';

  @override
  String get systemColorAccents => 'Sistem vurgu renkleri';

  @override
  String get incorrectTemperament => 'Uyumsuz ses sistemi!';

  @override
  String get keySignatureSharp =>
      'Donanıma bir diyez ekle veya bir bemol çıkar';

  @override
  String get keySignatureFlat => 'Donanıma bir bemol ekle veya bir diyez çıkar';

  @override
  String get staffClef => 'Anahtar';

  @override
  String get staffTargetShort => 'Hedef';

  @override
  String get staffCurrentShort => 'Geçerli';

  @override
  String get staffDeviationShort => 'Sapma';

  @override
  String get staffClefGrand => 'Piyano (sol ve fa)';

  @override
  String get staffClefTreble => 'Sol';

  @override
  String get staffClefTenor => 'Tenor (oktavlı sol)';

  @override
  String get staffClefBass => 'Fa';

  @override
  String get chromaticAsStaff => 'Porte üzerinde kromatik akort';

  @override
  String get chromaticAsStaffSummary =>
      'Tüm notaların listesi yerine hedef notayı portede göster';

  @override
  String get ok => 'Tamam';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Yeni ses sistemi için referans notayı ayarlayın.';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Kayıt';

  @override
  String captureDuration(int seconds) {
    return 'Kayıt süresi: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Kaydı kapat';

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
  String get notationCarnatic => 'Karnatik';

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
  String get notationByzantine => 'Bizans';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone => 'Genişletilmiş ¼ koma orta ton';

  @override
  String get extendedQuarterCommaMeanToneDesc => 'Saf büyük üçlüler, 15 nota';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      'Genişletilmiş ¼ koma orta ton';

  @override
  String get sensitivity => 'Duyarlılık';

  @override
  String get deleteItems => 'Öğeleri sil';

  @override
  String get databaseEmptyShare => 'Paylaşılacak öğe yok.';

  @override
  String get audioRecordPermissionRationale =>
      'Akort için mikrofona erişim izni verin.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Bu ayarlarla kayıt desteklenmiyor (hata $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Mikrofona erişilemiyor. Başka bir uygulama kullanıyor olabilir.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Kayıt başarısız (hata $error). Mikrofonu başka bir uygulama kullanıyor olabilir.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'WAV dosyası yazılıyor: $filename';
  }

  @override
  String get failedWritingWaveFile => 'WAV dosyası yazılmadı.';

  @override
  String get instruments => 'Çalgılar';

  @override
  String get edit => 'Düzenle';

  @override
  String get copy => 'Kopyala';

  @override
  String get delete => 'Sil';

  @override
  String get temperaments => 'Ses sistemleri';

  @override
  String get save => 'Kaydet';

  @override
  String get temperamentEditor => 'Ses sistemini düzenle';

  @override
  String get noteNumber => 'Nota sayısı';

  @override
  String get centStr => 'sent';

  @override
  String get octaveOffset => 'Oktav kayması';

  @override
  String get ratio => 'oran';

  @override
  String get temperamentName => 'Ses sistemi adı';

  @override
  String get temperamentAbbreviation => 'Kısaltma';

  @override
  String get temperamentDescription => 'Açıklama';

  @override
  String get decreasingValueError => 'Değer öncekinden büyük olmalı.';

  @override
  String get missingNoteName => 'Nota adı eksik.';

  @override
  String get missingValue => 'Sent veya oran değeri eksik.';

  @override
  String get duplicateNoteName => 'Yinelenen nota adı.';

  @override
  String get invalidValue => 'Geçersiz değer.';

  @override
  String maximumValueExceeded(int max) {
    return 'En yüksek değer ($max) aşıldı.';
  }

  @override
  String get edoTemperaments => 'Eşit aralıklı düzenler';

  @override
  String get otherTemperaments => 'Diğer ses sistemleri';

  @override
  String get customTemperaments => 'Özel ses sistemleri';

  @override
  String get searchTemperamentsHint => 'Ses sistemi ara (ör. 19-EDO, doğal)…';

  @override
  String get notationVietnamese => 'Vietnamca';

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
  String get useDefault => 'Varsayılanı kullan';

  @override
  String get detectFrequency => 'Frekansı algıla';

  @override
  String get stretch => 'Germe';

  @override
  String get stretchTuning => 'Gerilmiş akort';

  @override
  String get noStretchTuning => 'Germe yok';

  @override
  String get stretchTuningOff => 'Gerilmiş akort kapalı.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Railsback verileri (ortalama)';

  @override
  String get name => 'Ad';

  @override
  String get description => 'Açıklama';

  @override
  String get stretchTuningEditor => 'Gerilmiş akordu düzenle';

  @override
  String get stretchTuningInfo => 'Gerilmiş akort bilgisi';

  @override
  String get stretchedFrequency => 'Gerilmiş frekans';

  @override
  String get inputIsNoNumber => 'Geçerli bir sayı girin.';

  @override
  String get valueMustBeLargerZero => 'Değer sıfırdan büyük olmalı.';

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
    return 'Gerilmiş frekanslar sürekli artmalı (önceki $prev Hz, şimdiki $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Bilimsel';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Numaralı Helmholtz';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Oktav gösterimi';

  @override
  String get language => 'Dil';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Sistem varsayılanı';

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
  String get advancedAcousticDsp => 'Gelişmiş akustik DSP';

  @override
  String get pitchAlgorithm => 'Perde algılama motoru';

  @override
  String get pitchAlgorithmSummary =>
      'Frekans izleme algoritmasını seçin (Klasik, MPM, TWM, pYIN, Karma Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Klasik (özilinti + vokoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Zaman alanındaki özilintiyi FFT faz vokoderiyle birleştirir.';

  @override
  String get pitchAlgoHybrid => 'Karma Jacobsen (faz vokoderi + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Yüksek notalardaki faz sıçramalarını önlemek için üç karmaşık FFT hücresinde aradeğerleme yapar.';

  @override
  String get pitchAlgoMpm => 'MPM (McLeod perde yöntemi)';

  @override
  String get pitchAlgoMpmDescription =>
      'Oktav hatalarını önlemek için normalleştirilmiş kare fark fonksiyonunun (NSDF) ilk tepesini seçer.';

  @override
  String get pitchAlgoTwm => 'TWM (çift yönlü uyumsuzluk)';

  @override
  String get pitchAlgoTwmDescription =>
      'Harmonik olmayan sapmaları düzelterek çift yönlü eşleştirme yapar. Temel ses eksikken etkilidir.';

  @override
  String get pitchAlgoPyin => 'pYIN (olasılıksal süreklilik takibi)';

  @override
  String get pitchAlgoPyinDescription =>
      'Birden fazla perde adayını olasılıksal olarak izleyip zaman içinde yumuşatır.';

  @override
  String get octaveJumpGate => 'Başlangıçta oktav sıçramalarını engelle';

  @override
  String get octaveJumpGateSummary =>
      'Yay sürtünmesinin üst sesleri gibi başlangıçtaki geçici oktav sıçramalarını bastırır.';

  @override
  String get medianFilter => 'Titreme önleyici medyan filtresi';

  @override
  String get medianFilterSummary =>
      'Hareketli ortalamadan önce üç noktalı ağırlıklı medyan filtresi, tiz keman seslerindeki ani sapmaları ek gecikme olmadan giderir.';

  @override
  String get acousticWeighting => 'Akustik ağırlıklandırma';

  @override
  String get acousticWeightingSummary =>
      'İnsan işitmesine uygun A ağırlığı 50/60 Hz şebeke uğultusunu ve havalandırma gürültüsünü bastırır.';

  @override
  String get acousticWeightingNone => 'Düz (ağırlıksız)';

  @override
  String get acousticWeightingNoneDescription =>
      'Filtresiz doğrusal frekans yanıtı.';

  @override
  String get acousticWeightingA => 'A ağırlığı (işitme, uğultu giderme)';

  @override
  String get acousticWeightingADescription =>
      'IEC 61672 A eğrisi düşük frekanslı uğultuyu ve havalandırma gürültüsünü bastırır (önerilir).';

  @override
  String get acousticWeightingC => 'C ağırlığı (yüksek ses)';

  @override
  String get acousticWeightingCDescription =>
      'Yüksek ses basıncı için standart C eğrisi.';

  @override
  String get instrumentTuner => 'Çalgı akordu';

  @override
  String get scientificTuner => 'Bilimsel akort';

  @override
  String get selectInstrument => 'Çalgı seç';

  @override
  String get referencePitchDialogTitle => 'A4 referans frekansı (Hz)';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get dismiss => 'Kapat';

  @override
  String get resetTo440hz => '440 Hz’e dön';

  @override
  String get exportWav => 'WAV dışa aktar';

  @override
  String recordingExported(String filename) {
    return 'Kayıt dışa aktarıldı: $filename';
  }

  @override
  String get noRecordingData => 'Dışa aktarılacak kayıt yok';

  @override
  String exportFailed(String error) {
    return 'Dışa aktarılamadı: $error';
  }

  @override
  String get restoreAutoDetection => 'Otomatik algılamayı geri yükle';

  @override
  String lockedString(String note) {
    return 'Kilitli tel: $note';
  }

  @override
  String get italian => 'İtalyanca';

  @override
  String get russian => 'Rusça';

  @override
  String get japanese => 'Japonca';

  @override
  String get portuguese => 'Portekizce';

  @override
  String get czech => 'Çekçe';

  @override
  String get swedish => 'İsveççe';

  @override
  String get spanish => 'İspanyolca';

  @override
  String get vietnamese => 'Vietnamca';

  @override
  String get keepScreenOnDesc => 'Akort sırasında ekranı açık tutar';

  @override
  String get toleranceDesc => 'Yeşil doğruluk göstergesi eşiği';

  @override
  String get preferFlatDesc => 'Değiştiricileri bemol (♭) olarak göster';

  @override
  String get chromaticAsStaffDesc => 'Kromatik kipte porteyi göster';

  @override
  String get sensitivityDesc => 'Perde algılama giriş eşiği';

  @override
  String get octaveJumpGateDesc =>
      'Başlangıçta geçici frekans katlanmasını bastırır';

  @override
  String get medianFilterDesc => 'Tek karelik perde sıçramalarını süzer';

  @override
  String get scientificModeDesc => 'FFT spektrumu ve ilinti analizini göster';

  @override
  String get numMovingAverageDesc => 'Aykırı değer filtresinin örnek sayısı';

  @override
  String get windowSizeDesc => 'Analiz tamponundaki örnek sayısı';

  @override
  String get pitchSearchFloor => 'Arama alt sınırı';

  @override
  String get overlapDesc => 'Ardışık analiz karelerinin örtüşmesi';

  @override
  String get pitchHistoryDurationDesc => 'Perde grafiğinin zaman aralığı';

  @override
  String get jumpToNewPitchDirect => 'Yeni perdeye hemen geç';

  @override
  String jumpToNewPitchMultiple(int count) {
    return '$count benzer ölçümden sonra';
  }

  @override
  String get audioCaptureDesc =>
      'WAV tampon süresi (0 s dışa aktarmayı kapatır)';

  @override
  String get audioCaptureDisabled => 'Devre dışı';

  @override
  String get displayOnLockScreenDesc =>
      'Kilit ekranında akort yapmaya izin verir';

  @override
  String get resetAllSettingsDesc => 'Fabrika ayarlarını geri yükle';

  @override
  String get aboutTunerDesc => 'Sürüm ve mimari özellikler';

  @override
  String get resetSettingsConfirmTitle => 'Ayarları sıfırla';

  @override
  String get resetSettingsConfirmMessage =>
      'Fabrika ayarlarına dönülsün mü? Bu işlem geri alınamaz.';

  @override
  String get algorithmMpmDesc =>
      'Tellerde yüksek hassasiyet ve oktav sıçramalarını bastırma.';

  @override
  String get algorithmTwmDesc =>
      'Zengin veya harmonik olmayan üst sesler için spektrum eşleştirme.';

  @override
  String get algorithmClassicDesc => 'Parabolik tepe uydurmalı FFT özilintisi.';

  @override
  String get algorithmJacobsenDesc =>
      'Üç karmaşık hücreli gelişmiş faz vokoderi aradeğerlemesi.';

  @override
  String get algorithmPyinDesc => 'Zaman içinde Viterbi yolu ile aday takibi.';

  @override
  String get weightingNone => 'Yok (düz)';

  @override
  String get weightingNoneDesc => 'Ağırlıksız doğrusal ses spektrumu.';

  @override
  String get windowingTophatDesc =>
      'Pencere zayıflatması yok (en yüksek frekans çözünürlüğü).';

  @override
  String get windowingHammingDesc => 'Orta düzeyde yan lob bastırma (−42 dB).';

  @override
  String get windowingHanningDesc =>
      'Yan lobları hızla azalan düzgün cos² penceresi.';

  @override
  String get pureBlackOled => 'Tam siyah (OLED)';

  @override
  String get cancel => 'İptal';

  @override
  String get confirm => 'Onayla';

  @override
  String get actions => 'İşlemler';

  @override
  String get searchStretchTuningsHint => 'Gerilmiş akort ara…';

  @override
  String get deleteStretchTuning => 'Gerilmiş akordu sil';

  @override
  String deleteStretchTuningConfirm(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get newStretchTuning => 'Yeni gerilmiş akort';

  @override
  String get noStretchPointsDefined =>
      'Germe noktası yok.\nEklemek için + düğmesine dokunun.';

  @override
  String get editStretchPoint => 'Germe noktasını düzenle';

  @override
  String get addStretchPoint => 'Germe noktası ekle';

  @override
  String get frequencyHz => 'Frekans (Hz)';

  @override
  String get stretchCents => 'Germe (sent)';

  @override
  String get frequencyMustBeIncreasing => 'Öncekinden büyük olmalı';

  @override
  String get createNewStretchTuning => 'Gerilmiş akort oluştur';

  @override
  String get predefinedSection => 'ÖN TANIMLI';

  @override
  String get customSection => 'ÖZEL';

  @override
  String get searchInstruments => 'Çalgı ara…';

  @override
  String get customInstruments => 'Özel çalgılar';

  @override
  String get predefinedInstruments => 'Ön tanımlı çalgılar';

  @override
  String get newInstrument => 'Yeni çalgı';

  @override
  String get deleteInstrument => 'Çalgıyı sil';

  @override
  String deleteInstrumentConfirm(String name) {
    return '“$name” silinsin mi?';
  }

  @override
  String get instrumentNameEmpty => 'Çalgı adı boş olamaz';

  @override
  String get addString => 'Tel ekle';

  @override
  String get deleteString => 'Teli sil';

  @override
  String get selectIcon => 'Simge seç';

  @override
  String get duplicate => 'Çoğalt';

  @override
  String get guitarDropD => '6 telli gitar (Drop D)';

  @override
  String get guitarDadgad => '6 telli gitar (DADGAD)';

  @override
  String get guitarOpenD => '6 telli gitar (Açık Re)';

  @override
  String get guitarOpenG => '6 telli gitar (Açık Sol)';

  @override
  String get banjo => '5 telli banjo';

  @override
  String get mandolin => 'Mandolin';

  @override
  String get viola => 'Viyola';

  @override
  String get uiSection => 'Arayüz ve görünüm';

  @override
  String get waveformStrokeWidth => 'Dalga çizgi kalınlığı';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Perde grafiği çizgi kalınlığı: $width px';
  }

  @override
  String get aboutApp => 'Hakkında';

  @override
  String get aboutAppSummary =>
      'Sürüm, kaynak, lisans ve üçüncü taraf bildirimleri';

  @override
  String get appDescription =>
      'Gelişmiş DSP ve tarihsel ses sistemlerine sahip çok platformlu hassas kromatik akort cihazı.';

  @override
  String get version => 'Sürüm';

  @override
  String get sourceCode => 'Kaynak kod deposu';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Lisans';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Üçüncü taraf lisansları';

  @override
  String get thirdPartyLicensesSummary =>
      'Açık kaynak lisansları ve telif hakları';

  @override
  String get viewDetails => 'Ayrıntıları göster';

  @override
  String get notationSettings => 'Nota yazım sistemi';

  @override
  String get notationSettingsSummary => 'Nota adları ve oktav biçimleri';

  @override
  String get octaveNotation => 'Oktav yazımı';

  @override
  String get notationStandard => 'Standart (bölgesel)';

  @override
  String get notationStandardDesc =>
      'Bölgesel nota adları (C, D, E, F, G, A, dile göre B/H)';

  @override
  String get notationInternationalDesc => 'B harfli standart Latin adları';

  @override
  String get notationSolfegeDesc =>
      'Sabit Do heceleri (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Güney Hindistan swara yazımı (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Komal ve Tivra türleriyle Kuzey Hindistan swara yazımı';

  @override
  String get notationByzantineDesc =>
      'Doğu ayinlerinde kullanılan neuma adları (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Geleneksel Vietnam ngũ cung adları (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Bilimsel (C4, A4)';

  @override
  String get octaveScientificDesc => 'Tam sayı oktav dizinli bilimsel yazım';

  @override
  String get octaveHelmholtz => 'Helmholtz (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Alt ve üst çizgilerle klasik Helmholtz yazımı';

  @override
  String get mpmParams => 'MPM parametreleri';

  @override
  String get mpmCutoffClarity => 'Netlik eşiği';

  @override
  String get mpmCutoffClaritySummary =>
      'Periyodiklik için normalleştirilmiş kare fark eşiği';

  @override
  String get mpmPeakThresholdRatio => 'Tepe eşik oranı';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Alt harmonik tepelerini kabul etmek için en yüksek tepenin oranı';

  @override
  String get twmParams => 'TWM parametreleri';

  @override
  String get twmMaxHarmonics => 'En fazla harmonik sayısı';

  @override
  String get twmMaxHarmonicsSummary =>
      'Aday temel frekansla karşılaştırılan harmonik tepe sayısı';

  @override
  String get twmInharmonicity => 'Tel inharmonikliği (B)';

  @override
  String get twmInharmonicitySummary =>
      'Piyano ve klavsen için sert tel dağılım katsayısı';

  @override
  String get twmMaxMismatchError => 'En yüksek uyumsuzluk eşiği';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Uyumsuz spektral tepeleri reddetme eşiği';

  @override
  String get staffDisplaySettings => 'Porte seçenekleri';

  @override
  String get showStaffTargetNote => 'Hedef notayı portede göster';

  @override
  String get showStaffTargetNoteSummary =>
      'Referans nota başını portede göster';

  @override
  String get showStaffCurrentNote => 'Anlık perdeyi portede göster';

  @override
  String get showStaffCurrentNoteSummary =>
      'Söylenen veya çalınan sesi portede anlık göster';

  @override
  String get information => 'Bilgi';

  @override
  String get importAndAnalyzeAudio => 'Ses aktar ve analiz et';

  @override
  String get importAudioTitle => 'Analiz için ses aktar';

  @override
  String get selectAudioSourcePrompt =>
      'Çevrimdışı analiz için ses kaynağı seçin';

  @override
  String get chooseAudioFileTitle => 'Cihazdan ses dosyası seç…';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Ses çözümleniyor ve analiz ediliyor…';

  @override
  String get audioDecodingNoticeTitle => 'Ses çözme bildirimi';

  @override
  String failedToLoadAudio(String error) {
    return 'Ses yüklenemedi: $error\n\nDesteklenen biçimler WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'WAV kaydı saklandı: $target ($bytes bayt)';
  }

  @override
  String get noCapturedAudioToExport => 'Henüz dışa aktarılacak kayıt yok';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'WAV kaydı saklanamadı: $error';
  }

  @override
  String get audioPitchAnalysis => 'Perde analizi';

  @override
  String get reanalyzeAudio => 'Sesi yeniden analiz et';

  @override
  String get analyze => 'Analiz et';

  @override
  String get changeAlgorithmWeighting => 'Algoritma veya ağırlığı değiştir';

  @override
  String get openAnotherAudioFile => 'Başka bir ses dosyası aç';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Yeniden analiz başarısız: $error';
  }

  @override
  String get playAction => 'Çal';

  @override
  String get pauseAction => 'Duraklat';

  @override
  String get muteAction => 'Sustur';

  @override
  String get unmuteAction => 'Sesi aç';

  @override
  String framesCount(int count) {
    return '$count kare';
  }

  @override
  String samplesCount(int count) {
    return '$count örnek';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Dizi: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Hassas akustik akort cihazı';

  @override
  String get scaleIntervals => 'Dizi aralıkları';

  @override
  String get noteColumn => 'Nota';

  @override
  String get centsColumn => 'Sent';

  @override
  String get ratioColumn => 'Oran';

  @override
  String get centsOffsetColumn => 'Sent sapması';

  @override
  String get scaleDegreeIntervalsCents => 'Dizi derecesi aralıkları (sent)';

  @override
  String get harmonicFrequencyRatios => 'Harmonik frekans oranları';

  @override
  String get commaLegend =>
      'PC = Pisagor koması (531441/524288), SC = sintonik koma (81/80), S = şizma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Kök: $root';
  }

  @override
  String get fifthColumn => 'Beşli';

  @override
  String get modificationColumn => 'Değişiklik';

  @override
  String get offsetColumn => 'Kayma';

  @override
  String fifthIndex(int index) {
    return 'Beşli $index';
  }

  @override
  String get closingGap => 'Kapanış farkı';

  @override
  String get closingFifthFC => 'F – C (kapanış)';

  @override
  String get importScl => '.scl içe aktar';

  @override
  String get exportScl => '.scl dışa aktar';

  @override
  String get exportSclTitle => 'Scala dışa aktar (.scl)';

  @override
  String get newCustomTemperament => 'Yeni özel ses sistemi';

  @override
  String get invalidSclFile => 'Geçersiz Scala (.scl) dosyası.';

  @override
  String failedToImportScl(String error) {
    return '.scl içe aktarılamadı: $error';
  }

  @override
  String failedToExportScl(String error) {
    return '.scl dışa aktarılamadı: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return '“$name” ses sistemi silinsin mi?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return 'Oktav başına $count adım';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return '$cents ¢ değerini aşmalı';
  }

  @override
  String editNoteIndexName(int index) {
    return '$index. nota adını düzenle';
  }

  @override
  String get noteNameLabel => 'Nota adı';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Oktav başına adım sayısını girin ($min – $max)';
  }

  @override
  String get pleaseEnterNumber => 'Sayı girin';

  @override
  String get invalidInteger => 'Geçersiz tam sayı';

  @override
  String mustBeBetweenRange(int min, int max) {
    return '$min ile $max arasında olmalı';
  }

  @override
  String get invalidStretchTuningFile => 'Geçersiz gerilmiş akort dosyası.';

  @override
  String importedStretchName(int index) {
    return 'Aktarılan germe $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Gerilmiş akortlar içe aktarılamadı: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Gerilmiş akortlar dışa aktarılamadı: $error';
  }

  @override
  String get exportCustomStretchTunings => 'Özel gerilmiş akortları dışa aktar';

  @override
  String get importStretchTunings => 'Gerilmiş akortları içe aktar';

  @override
  String get frequencyRequired => 'Frekans gerekli';

  @override
  String get mustBePositiveNumber => 'Pozitif sayı olmalı';

  @override
  String get mustBeMax50000Hz => 'En fazla 50000 Hz olmalı';

  @override
  String get frequencyAlreadyExists => 'Frekans zaten var';

  @override
  String get stretchRequired => 'Germe gerekli';

  @override
  String get mustBeValidNumber => 'Geçerli bir sayı girin';

  @override
  String get mustBeBetweenPlusMinus1200 => '−1200 ile +1200 ¢ arasında olmalı';

  @override
  String octaveNumber(int octave) {
    return 'Oktav $octave';
  }

  @override
  String get standardPresets => 'Standart hazır ayarlar';

  @override
  String get preset440Concert => '440 Hz (konser)';

  @override
  String get preset442Symphony => '442 Hz (senfoni)';

  @override
  String get preset415Baroque => '415 Hz (barok)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Geçersiz sayı biçimi';

  @override
  String get frequencyMustBeGreaterThanZero => 'Frekans sıfırdan büyük olmalı';

  @override
  String get invalidInstrumentFile => 'Geçersiz çalgı dosyası.';

  @override
  String failedToImportInstruments(String error) {
    return 'Çalgılar içe aktarılamadı: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Çalgılar dışa aktarılamadı: $error';
  }

  @override
  String get exportCustomInstruments => 'Özel çalgıları dışa aktar';

  @override
  String get importInstruments => 'Çalgıları içe aktar';

  @override
  String get allSemitonesChromatic => 'Tüm yarım sesler (kromatik)';

  @override
  String get customInstrumentDefaultName => 'Özel çalgı';

  @override
  String stringsPreviewCount(int count) {
    return 'Tel önizlemesi ($count tel)';
  }

  @override
  String pitchForString(int index, String note) {
    return '$index. telin perdesi: $note';
  }

  @override
  String get accidentalLabel => 'Değiştirici: ';

  @override
  String get naturalAccidental => 'Natürel (♮)';

  @override
  String get sharpAccidental => 'Diyez (♯)';

  @override
  String get flatAccidental => 'Bemol (♭)';

  @override
  String get octaveLabel => 'Oktav: ';

  @override
  String get selectClef => 'Anahtar seç';

  @override
  String get microphoneSilentMuted =>
      'Mikrofon sessiz. Sessize alma düğmesini kontrol edin.';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Mikrofon izni kalıcı olarak reddedildi. Ayarlardan izin verin.';

  @override
  String get temperamentEditorTitle => 'Ses sistemi düzenleyicisi';

  @override
  String get numberOfNotesTitle => 'Nota sayısı';

  @override
  String get deleteLabel => 'Sil';

  @override
  String get editLabel => 'Düzenle';

  @override
  String get oscilloscope => 'Osiloskop';

  @override
  String get shareFile => 'Paylaş';

  @override
  String failedToShare(String error) {
    return 'Paylaşılamadı: $error';
  }

  @override
  String get showQuickSettingsBar => 'Alt çubuğu göster';

  @override
  String get showQuickSettingsBarDesc =>
      'Referans, ses sistemi, değiştirici ve germe kısayollarını altta göster';

  @override
  String get scientificSections => 'Bilimsel akort bölümleri';

  @override
  String get scientificSectionsDesc =>
      'Bilimsel akort panellerini aç veya sırala';

  @override
  String get scientificSectionSpectrum => 'Frekans spektrumu (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Özilinti / osiloskop';

  @override
  String get scientificSectionPitchHistory => 'Perde geçmişi';

  @override
  String get scientificSectionNoteStaff => 'Porte';

  @override
  String get microphoneAccessTitle => 'Mikrofon erişimi';

  @override
  String get insufficientAudioForPitch =>
      'Perde analizi için yeterli ses örneği yok.';

  @override
  String get playbackUnavailable =>
      'Ses çalınamıyor. Analizi inceleyebilirsiniz.';

  @override
  String get scrollStringsToCenter => 'Telleri ortala';

  @override
  String get scrollToNextMatchingString => 'Sonraki eşleşen tele git';

  @override
  String get pitchHistoryNoteSpacing => 'Perde grafiği aralığı';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Grafikte notaların dikey aralığını ayarla';

  @override
  String get pitchHistoryExponentialScale => 'Gerçek perde ölçeği (üstel)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Doğrusal frekans ekseniyle nota aralıklarını üstel olarak artır';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Hız';

  @override
  String get metroBeatNote => 'Vuruş notası';

  @override
  String get metroSixteenth => 'Onaltılık';

  @override
  String get metroEighth => 'Sekizlik';

  @override
  String get metroQuarter => 'Çeyrek';

  @override
  String get metroBeatsPerMinute => 'Dakikadaki vuruş sayısı';

  @override
  String get metroSound => 'Ses';

  @override
  String get metroNoteValue => 'Nota değeri';

  @override
  String get metroRhythm => 'Ritim';

  @override
  String get metroSpeedIncrement => 'Hız adımı';

  @override
  String get metroSpeedLimits => 'Hız sınırları';

  @override
  String get metroMinimumSpeed => 'En düşük hız';

  @override
  String get metroMaximumSpeed => 'En yüksek hız';

  @override
  String get metroSpeedChangingSensitivity => 'Hız değiştirme duyarlılığı';

  @override
  String get metroTapIn => 'Dokunarak tempo tut';

  @override
  String get metroAlternate => 'Dönüşümlü';

  @override
  String get metroBounce => 'Sekme';

  @override
  String get metroBlink => 'Yanıp sönme';

  @override
  String get metroTickVisualization => 'Vuruş görünümü';

  @override
  String get metroMinimize => 'Küçült';

  @override
  String get metroMaximize => 'Genişlet';

  @override
  String get metroOff => 'Kapalı';

  @override
  String metroLineN(int count) {
    return 'Satır $count';
  }

  @override
  String get metroAddNoteline => 'Nota satırı ekle';

  @override
  String metroNSelected(int count) {
    return '$count seçildi';
  }

  @override
  String get metroReset => 'Sıfırla';

  @override
  String get metroVolume => 'Ses düzeyi';

  @override
  String metroPercent(int percent) {
    return '%$percent';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Ses düzeyi, %$percent';
  }

  @override
  String get metroMoveLeft => 'Sola taşı';

  @override
  String get metroMoveRight => 'Sağa taşı';

  @override
  String get metroMoveDown => 'Aşağı taşı';

  @override
  String get metroMoveUp => 'Yukarı taşı';

  @override
  String get metroBaseDrum => 'Bas davul';

  @override
  String get metroSnare => 'Trampet';

  @override
  String get metroSticks => 'Baget';

  @override
  String get metroWoodblock => 'Tahta blok';

  @override
  String get metroClaves => 'Klaveler';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Sus';

  @override
  String get metroPlaybackError => 'Metronom çalınamadı. Tekrar deneyin.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cm başına $count adım',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Satırı seç veya seçimi kaldır';

  @override
  String get metroSaveError => 'Metronom ayarları kaydedilemedi.';

  @override
  String get metroTuning => 'Akort';

  @override
  String get metroAddEffect => 'Efekt ekle';

  @override
  String get metroRandomMute => 'Rastgele sustur';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Rastgele sustur, %$percent';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Susturma olasılığı: %$percent';
  }

  @override
  String get metroNotesAlwaysMuted => 'Notalar her zaman sessiz';

  @override
  String get metroNoNotesMuted => 'Notalar hiç susturulmaz';

  @override
  String get metroStartAtNthCycle => 'Başlangıç döngüsü';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Başlangıç döngüsü: $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero => 'Değer sıfırdan büyük olmalı.';

  @override
  String get metroModifyBpm => 'BPM değiştir';

  @override
  String get metroChangeBy => 'Değişim miktarı';

  @override
  String get metroEvery => 'Her';

  @override
  String get metroCycles => 'döngüde';

  @override
  String get metroStopAt => 'Şurada dur';

  @override
  String get metroStopPlaybackAtLimit => 'Sınıra ulaşınca durdur';

  @override
  String get metroPlaybackStopsAtLimit => 'Çalma sınıra ulaşınca durur';

  @override
  String get metroLimitReached => 'Sınıra ulaşıldı';

  @override
  String metroModifyBpmLimit(String limit) {
    return '$limit bpm değerinde dur';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Her $count döngüde $delta bpm',
      one: 'Her döngüde $delta bpm',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Değişim ($delta bpm) adımın ($step bpm) katı değil. Tempo yuvarlanacak.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Sınır ($limit bpm) ayarlanan aralığın ($minimum–$maximum bpm) dışında ve bu sınıra ulaşılamaz.';
  }

  @override
  String get metroStopPlayback => 'Çalmayı durdur';

  @override
  String get metroCyclesUntilStop => 'Durana kadar döngü sayısı';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Durana kadar döngü sayısı: $count';
  }

  @override
  String get metroTapAutoStart => 'Otomatik başlat';

  @override
  String get metroPlayAfterTaps => 'Başlamak için dokunma sayısı';

  @override
  String metroTapCount(int count) {
    return 'Tempo tut ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dokunuştan sonra çal',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Daha hassas tempo için dokunmayı sürdürün ($count)';
  }

  @override
  String get metroStopwatch => 'Kronometre';

  @override
  String get metroTakeTime => 'Süre tut';

  @override
  String get metroCountBars => 'Ölçüleri say';

  @override
  String get metroCountBeats => 'Vuruşları say';

  @override
  String metroTimeInterval(String seconds) {
    return 'Zaman aralığı: $seconds s';
  }

  @override
  String get metroSecondsWord => 'saniye';

  @override
  String get metroBars => 'ölçü';

  @override
  String get metroBeats => 'vuruş';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Sahne';

  @override
  String get metroScenes => 'Sahneler';

  @override
  String get metroSceneName => 'Sahne adı';

  @override
  String get metroSaveScene => 'Sahneyi kaydet';

  @override
  String get metroSaveAs => 'Farklı kaydet…';

  @override
  String get metroEditScene => 'Sahneyi düzenle';

  @override
  String get metroCopyScene => 'Sahneyi kopyala';

  @override
  String get metroNewScene => 'Yeni';

  @override
  String get metroNoScenes => 'Henüz kayıtlı sahne yok.';

  @override
  String get metroCompactView => 'Kompakt görünüm';

  @override
  String get metroDetailedView => 'Ayrıntılı görünüm';

  @override
  String get metroFollowTheme => 'Ana temayı izle';

  @override
  String get metroPreviousScene => 'Önceki sahne';

  @override
  String get metroNextScene => 'Sonraki sahne';

  @override
  String metroLoadScenes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sahne yükleniyor.',
    );
    return '$_temp0';
  }

  @override
  String get metroShareScenes => 'Öğeleri paylaş';

  @override
  String get metroExportScenes => 'Öğeleri dosyaya kaydet';

  @override
  String get metroImportScenes => 'Dosyadan öğe yükle';

  @override
  String get metroNoScenesToSave => 'Kaydedilecek öğe yok.';

  @override
  String get metroNoScenesToShare => 'Paylaşılacak öğe yok.';

  @override
  String get metroSceneWriteFailed => 'Öğeler dosyaya yazılamadı';

  @override
  String get metroSounds => 'Sesler';

  @override
  String get metroPercussion => 'Vurmalı çalgılar';

  @override
  String get metroSineWaves => 'Sinüs dalgaları';

  @override
  String get metroSoundEditor => 'Ses düzenleyici';

  @override
  String get metroChooseSound => 'Ses seç';

  @override
  String get metroOpenFile => 'Dosya aç';

  @override
  String get metroBuiltInSound => 'Yerleşik ses seç';

  @override
  String get metroBankName => 'Ses bankası adı';

  @override
  String get metroCopyNoun => 'Kopya';

  @override
  String get metroSine => 'Sinüs';

  @override
  String get metroDuration => 'Süre';

  @override
  String get metroSoundLoading => 'Yükleniyor…';

  @override
  String metroSoundShortened(String seconds) {
    return '$seconds s ile sınırlandı.';
  }

  @override
  String metroSoundImported(String seconds) {
    return '$seconds s içe aktarıldı.';
  }

  @override
  String get metroSoundFailed => 'Dosya yüklenemedi.';

  @override
  String get metroVibrationDuration => 'Titreşim süresi';

  @override
  String get metroAudition => 'Sesi önizle';

  @override
  String get metroCreateBank => 'Ses bankası oluştur';

  @override
  String get metroVisualization => 'Görselleştirme';

  @override
  String get metroDelayVisualEffects => 'Görsel efekt gecikmesi';

  @override
  String get metroSpeedSelection => 'Hız seçimi';

  @override
  String get metroVibration => 'Titreşim';

  @override
  String get metroVibratingNotes => 'Notalarda titreşim';

  @override
  String get metroVibrationStrength => 'Titreşim şiddeti';

  @override
  String get metroVibrationDelay => 'Titreşim gecikmesi';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Örnekleme hızı';

  @override
  String get metroQueue => 'Ses kuyruğu';

  @override
  String get metroTranslations => 'Çeviriler';

  @override
  String get metroAudioApi => 'Ses API’si';
}
