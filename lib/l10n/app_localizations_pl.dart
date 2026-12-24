// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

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
  String get windowingFunction => 'Funkcja okienkowania';

  @override
  String get windowHamming => 'Okno Hamminga';

  @override
  String get windowHann => 'Okno Hanna';

  @override
  String get noWindow => 'Brak funkcji okienkowania';

  @override
  String get appearance => 'Motyw';

  @override
  String get darkAppearance => 'Ciemny wygląd';

  @override
  String get lightAppearance => 'Jasny wygląd';

  @override
  String get systemAppearance => 'Zgodnie z ustawieniami systemu';

  @override
  String get darkAppearanceShort => 'Ciemny';

  @override
  String get lightAppearanceShort => 'Jasny';

  @override
  String get systemAppearanceShort => 'Auto';

  @override
  String get settings => 'Ustawienia';

  @override
  String get overlap => 'Nakładanie się okien';

  @override
  String get windowSize => 'Rozmiar okna';

  @override
  String get minimumFrequency => 'Minimalna częstotliwość: ';

  @override
  String get pitchHistoryDuration => 'Czas trwania historii dźwięku';

  @override
  String get pitchHistoryNumFaultyValues => 'Przeskocz do nowego dźwięku';

  @override
  String pitchHistoryNumFaultyValuesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Po $count podobnych wynikach dźwięku',
      one: 'Przeskocz bezpośrednio do nowego wyniku',
    );
    return '$_temp0';
  }

  @override
  String get numMovingAverage => 'Średnia krocząca';

  @override
  String numMovingAverageSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Średnia z $count wyników dźwięku',
      one: 'Bez uśredniania',
    );
    return '$_temp0';
  }

  @override
  String get about => 'O aplikacji';

  @override
  String aboutMessage(String version) {
    return 'Aplikacja Tuner\nWersja: $version\nLicencja: GPLv3\nhttps://codeberg.org/thetwom/Tuner';
  }

  @override
  String get resetAllSettings => 'Przywróć wszystkie ustawienia';

  @override
  String get resetSettingsPrompt =>
      'Czy na pewno chcesz przywrócić wszystkie ustawienia?';

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String get autocorrelation => 'autokorelacja';

  @override
  String get pitchHistory => 'historia dźwięku';

  @override
  String get spectrum => 'widmo';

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
  String get keepScreenOn => 'Nie wygaszaj ekranu';

  @override
  String get displayOnLockScreen => 'Wyświetlaj na zablokowanym ekranie';

  @override
  String get samples => 'próbki';

  @override
  String get scientificMode => 'Tryb naukowy';

  @override
  String get toleranceInCents => 'Tolerancja';

  @override
  String toleranceSummary(int cents) {
    return '±$cents ¢';
  }

  @override
  String get expert => 'Zaawansowane';

  @override
  String get basic => 'Podstawowe';

  @override
  String get others => 'Inne';

  @override
  String get chromatic => 'Chromatyczny';

  @override
  String get guitarEadgbe => 'Gitara 6-strunowa';

  @override
  String get bassEadg => 'Bas 4-strunowy';

  @override
  String get bassBeadg => 'Bas 5-strunowy';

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
  String get bNoteName => 'H';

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
  String get notation => 'Notacja';

  @override
  String get notationRegional => 'Domyślna';

  @override
  String get notationRegionalDescription => 'C-D-E-…-H';

  @override
  String get notationSolfege => 'Solfeż';

  @override
  String get notationSolfegeDescription => 'Do-Re-Mi-…-Si';

  @override
  String get notationInternational => 'Międzynarodowa';

  @override
  String get notationInternationalDescription => 'C-D-E-…-B';

  @override
  String get violinGdae => 'Skrzypce';

  @override
  String get abort => 'Anuluj';

  @override
  String get instrumentName => 'Nazwa instrumentu';

  @override
  String get addNote => 'Dodaj dźwięk';

  @override
  String get deleteNote => 'Usuń dźwięk';

  @override
  String get latelyDetectedNotes => 'Ostatnio wykryte dźwięki';

  @override
  String get done => 'Gotowe';

  @override
  String get editInstrument => 'Edytuj instrument';

  @override
  String get predefinedItems => 'Domyślne';

  @override
  String get customItem => 'Własny';

  @override
  String fileEmpty(String filename) {
    return 'Plik jest pusty: $filename';
  }

  @override
  String fileInvalid(String filename) {
    return 'Plik jest nieprawidłowy: $filename';
  }

  @override
  String itemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count elementu',
      one: 'Usunięto $count element',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Cofnij';

  @override
  String get pickIcon => 'Wybierz ikonę';

  @override
  String copyExtension(String name) {
    return '$name (kopia)';
  }

  @override
  String get failedToArchiveItems => 'Nie udało się zapisać elementów do pliku';

  @override
  String databaseNumSaved(int count, String filename) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisywanie $count elementów do \\\"$filename\\\".',
      one: 'Zapisywanie $count elementu do \\\"$filename\\\".',
    );
    return '$_temp0';
  }

  @override
  String get databaseEmpty => 'Brak elementów do zapisania.';

  @override
  String loadInstruments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wczytywanie $count instrumentów',
      one: 'Wczytywanie $count instrumentu',
    );
    return '$_temp0';
  }

  @override
  String loadTemperaments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wczytywanie $count strojeń',
      one: 'Wczytywanie $count strojenia',
    );
    return '$_temp0';
  }

  @override
  String loadStretchTunings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ładowanie $count strojeń rozciągniętych',
      one: 'Ładowanie $count strojenia rozciągniętego',
    );
    return '$_temp0';
  }

  @override
  String get replaceCurrentList => 'Zastąp bieżącą listę';

  @override
  String get prependCurrentList => 'Dodaj na początek listy';

  @override
  String get appendCurrentList => 'Dodaj na koniec listy';

  @override
  String get share => 'Udostępnij elementy';

  @override
  String sharingNumItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Udostępnianie $count elementów',
      one: 'Udostępnianie $count elementu',
    );
    return '$_temp0';
  }

  @override
  String get loadFromDisk => 'Wczytaj elementy z pliku';

  @override
  String get saveToDisk => 'Zapisz elementy do pliku';

  @override
  String get preferFlat => 'Preferuj \\u266D zamiast \\u266F';

  @override
  String get violaCgda => 'Altówka';

  @override
  String get celloCgda => 'Wiolonczela';

  @override
  String get doubleBassEadg => 'Kontrabas';

  @override
  String get equalTemperament12 => 'Strój równomiernie temperowany';

  @override
  String equalTemperamentX(int divisions) {
    return '$divisions-tonowy strój równomiernie temperowany';
  }

  @override
  String equalTemperamentXDesc(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dźwięku na oktawę',
      one: '$count dźwięk na oktawę',
    );
    return '$_temp0';
  }

  @override
  String equalTemperamentXAbbr(int divisions) {
    return '$divisions-EDO';
  }

  @override
  String get pythagoreanTuning => 'Strój pitagorejski';

  @override
  String get pythagoreanTuningAbbr => 'Pitagorejski';

  @override
  String get pureTuning => 'Strój naturalny (czysto intonowany)';

  @override
  String get pureTuningDesc => 'Skala 5-limit, asymetryczna';

  @override
  String get pureTuningAbbr => 'Naturalny';

  @override
  String get quarterCommaMeanTone => 'Temperacja średniotonowa ¼-komowa';

  @override
  String get quarterCommaMeanToneDesc => 'Czyste tercje wielkie';

  @override
  String get quarterCommaMeanToneAbbr => '¼-komowa średniotonowa';

  @override
  String get thirdCommaMeanTone => 'Temperacja średniotonowa ⅓-komowa';

  @override
  String get thirdCommaMeanToneDesc => 'Czyste tercje małe';

  @override
  String get thirdCommaMeanToneAbbr => '⅓-komowa średniotonowa';

  @override
  String get fifthCommaMeanTone => 'Temperacja średniotonowa ⅕-komowa';

  @override
  String get fifthCommaMeanToneDesc => 'Czyste diatoniczne półtony';

  @override
  String get fifthCommaMeanToneAbbr => '⅕-komowa średniotonowa';

  @override
  String get werckmeisterIii => 'Werckmeister III';

  @override
  String get werckmeisterIiiDesc => 'Podział na ¼ komy';

  @override
  String get werckmeisterIiiAbbr => 'Werckmeister III';

  @override
  String get werckmeisterIv => 'Werckmeister IV';

  @override
  String get werckmeisterIvDesc => 'Podział na ⅓ komy';

  @override
  String get werckmeisterIvAbbr => 'Werckmeister IV';

  @override
  String get werckmeisterV => 'Werckmeister V';

  @override
  String get werckmeisterVDesc => 'Inny podział na ¼ komy';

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
  String get kirnberger1Desc => 'Jedna koma syntoniczna';

  @override
  String get kirnberger1Abbr => 'Kirnberger I';

  @override
  String get kirnberger2 => 'Kirnberger II';

  @override
  String get kirnberger2Desc => 'Podział na ½ komy syntonicznej';

  @override
  String get kirnberger2Abbr => 'Kirnberger II';

  @override
  String get kirnberger3 => 'Kirnberger III';

  @override
  String get kirnberger3Desc => 'Podział na ¼ komy syntonicznej';

  @override
  String get kirnberger3Abbr => 'Kirnberger III';

  @override
  String get neidhardt1 => 'Neidhardt 1';

  @override
  String get neidhardt1Desc => 'Dla wsi, 1732';

  @override
  String get neidhardt1Abbr => 'Neidhardt 1';

  @override
  String get neidhardt2 => 'Neidhardt 2';

  @override
  String get neidhardt2Desc => 'Dla małego miasta, 1732';

  @override
  String get neidhardt2Abbr => 'Neidhardt 2';

  @override
  String get neidhardt3 => 'Neidhardt 3';

  @override
  String get neidhardt3Desc => 'Dla dużego miasta, 1732';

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
  String get referenceFrequency => 'Częstotliwość odniesienia';

  @override
  String get referenceNote => 'Dźwięk referencyjny';

  @override
  String get frequency => 'Częstotliwość';

  @override
  String get temperament => 'Strojenie';

  @override
  String get rootNote => 'Dźwięk podstawowy';

  @override
  String get testTuning => 'Test strojenia';

  @override
  String get details => 'Szczegóły';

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
      'pC: Koma pitagorejska, 531441\\u2044524288\nsC: Koma syntoniczna, 81\\u204480\nsch: Schizma, 32805\\u204432768';

  @override
  String get circleOfFifths => 'Koło kwintowe';

  @override
  String get setDefault => 'Przywróć domyślne';

  @override
  String get acknowledged => 'Potwierdzono';

  @override
  String get blackNightMode => 'Czarne tło w trybie ciemnym';

  @override
  String get systemColorAccents => 'Akcenty kolorystyczne z systemu';

  @override
  String get incorrectTemperament => 'Niekompatybilne strojenie!';

  @override
  String get keySignatureSharp =>
      'Znaki przykluczowe: jeden krzyżyk więcej lub jeden bemol mniej';

  @override
  String get keySignatureFlat =>
      'Znaki przykluczowe: jeden bemol więcej lub jeden krzyżyk mniej';

  @override
  String get staffClef => 'Klucz';

  @override
  String get staffTargetShort => 'Cel';

  @override
  String get staffCurrentShort => 'Bieżąca';

  @override
  String get staffDeviationShort => 'Odchylenie';

  @override
  String get staffClefGrand => 'Fortepian (wiolinowy i basowy)';

  @override
  String get staffClefTreble => 'Klucz wiolinowy';

  @override
  String get staffClefTenor => 'Klucz tenorowy (wiolinowy oktawowy)';

  @override
  String get staffClefBass => 'Klucz basowy';

  @override
  String get chromaticAsStaff => 'Tuner chromatyczny na pięciolinii';

  @override
  String get chromaticAsStaffSummary =>
      'Wyświetlaj dźwięk docelowy na pięciolinii zamiast listy';

  @override
  String get ok => 'OK';

  @override
  String get newTemperamentRequiresAdaptingReferenceNote =>
      'Nowe strojenie wymaga dostosowania dźwięku odniesienia!';

  @override
  String get commaSeparator => ', ';

  @override
  String get capture => 'Nagrywaj';

  @override
  String captureDuration(int seconds) {
    return 'Czas nagrania: $seconds s';
  }

  @override
  String get noCaptureDuration => 'Wyłącz nagrywanie';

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
  String get notationCarnatic => 'Karnatycka';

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
  String get notationHindustani => 'Hindustańska';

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
  String get notationByzantine => 'Bizantyjska';

  @override
  String get notationByzantineDescription => 'Νη-Πα-Βου-…-Ζω';

  @override
  String get extendedQuarterCommaMeanTone =>
      'Rozszerzona temperacja średniotonowa ¼-komowa';

  @override
  String get extendedQuarterCommaMeanToneDesc =>
      'Czyste tercje wielkie, 15 dźwięków';

  @override
  String get extendedQuarterCommaMeanToneAbbr =>
      'Rozszerzona ¼-komowa średniotonowa';

  @override
  String get sensitivity => 'Czułość';

  @override
  String get deleteItems => 'Usuń elementy';

  @override
  String get databaseEmptyShare => 'Brak elementów do udostępnienia.';

  @override
  String get audioRecordPermissionRationale =>
      'Zezwól na dostęp do mikrofonu, aby rozpocząć strojenie.';

  @override
  String soundSourceInvalidBufferSize(int error) {
    return 'Nagrywanie dźwięku nie jest obsługiwane przy tych ustawieniach (błąd $error).';
  }

  @override
  String get soundSourceMicrophoneUnavailable =>
      'Brak dostępu do mikrofonu. Może być używany przez inną aplikację.';

  @override
  String soundSourceReadFailed(int error) {
    return 'Nagrywanie z mikrofonu nie powiodło się (błąd $error). Może być używany przez inną aplikację.';
  }

  @override
  String writingWaveFile(String filename) {
    return 'Zapisywanie pliku WAV: $filename';
  }

  @override
  String get failedWritingWaveFile => 'Nie zapisano pliku WAV.';

  @override
  String get instruments => 'Instrumenty';

  @override
  String get edit => 'Edytuj';

  @override
  String get copy => 'Kopiuj';

  @override
  String get delete => 'Usuń';

  @override
  String get temperaments => 'Temperacje';

  @override
  String get save => 'Zapisz';

  @override
  String get temperamentEditor => 'Edytuj temperację';

  @override
  String get noteNumber => 'Liczba dźwięków';

  @override
  String get centStr => 'cent';

  @override
  String get octaveOffset => 'Przesunięcie oktawy';

  @override
  String get ratio => 'Iloraz';

  @override
  String get temperamentName => 'Nazwa temperacji';

  @override
  String get temperamentAbbreviation => 'Skrót';

  @override
  String get temperamentDescription => 'Opis';

  @override
  String get decreasingValueError => 'Wartość musi być większa od poprzedniej.';

  @override
  String get missingNoteName => 'Brak nazwy dźwięku.';

  @override
  String get missingValue => 'Brak wartości centów lub ilorazu.';

  @override
  String get duplicateNoteName => 'Powielona nazwa dźwięku.';

  @override
  String get invalidValue => 'Nieprawidłowa wartość.';

  @override
  String maximumValueExceeded(int max) {
    return 'Przekroczono maksymalną wartość $max.';
  }

  @override
  String get edoTemperaments => 'Temperacje równomiernie temperowane';

  @override
  String get otherTemperaments => 'Inne temperacje';

  @override
  String get customTemperaments => 'Własne temperacje';

  @override
  String get searchTemperamentsHint =>
      'Szukaj systemów dźwiękowych (np. 19-EDO, Czysty)...';

  @override
  String get notationVietnamese => 'Wietnamski';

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
  String get useDefault => 'Użyj domyślnych';

  @override
  String get detectFrequency => 'Wykryj częstotliwość';

  @override
  String get stretch => 'Rozciągnięcie';

  @override
  String get stretchTuning => 'Strojenie rozciągnięte';

  @override
  String get noStretchTuning => 'Brak strojenia rozciągniętego';

  @override
  String get stretchTuningOff => 'Strojenie rozciągnięte jest wyłączone.';

  @override
  String get railsback => 'Railsback';

  @override
  String get railsbackDescription => 'Krzywa Railsbacka (średnia)';

  @override
  String get name => 'Name';

  @override
  String get description => 'Opis';

  @override
  String get stretchTuningEditor => 'Edytuj strojenie rozciągnięte';

  @override
  String get stretchTuningInfo => 'Info o strojeniu rozciągniętym';

  @override
  String get stretchedFrequency => 'Częstotliwość rozciągnięta';

  @override
  String get inputIsNoNumber => 'Wprowadzona wartość nie jest poprawną liczbą.';

  @override
  String get valueMustBeLargerZero => 'Wartość musi być większa od zera.';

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
    return 'Częstotliwości rozciągnięte muszą być ściśle rosnące (poprzednia: $prev Hz, obecna: $current Hz).';
  }

  @override
  String get octaveNotationScientific => 'Naukowa';

  @override
  String get octaveNotationScientificDescription => '… C¹ C² C³ C⁴ …';

  @override
  String get octaveNotationHelmholtz => 'Helmholtz';

  @override
  String get octaveNotationHelmholtzDescription => '… C, C c c\' …';

  @override
  String get octaveNotationHelmholtzNumbered => 'Helmholtza numerowana';

  @override
  String get octaveNotationHelmholtzNumberedDescription => '… C₁ C c c¹ …';

  @override
  String get octaveRepresentation => 'Zapis oktaw';

  @override
  String get language => 'Język';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get systemDefault => 'Domyślny systemu';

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
  String get advancedAcousticDsp => 'Zaawansowane DSP akustyczne';

  @override
  String get pitchAlgorithm => 'Silnik detekcji wysokości';

  @override
  String get pitchAlgorithmSummary =>
      'Wybierz algorytm śledzenia częstotliwości (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).';

  @override
  String get pitchAlgoClassic => 'Classic (Autokorelacja + Wokoder)';

  @override
  String get pitchAlgoClassicDescription =>
      'Algorytm bazowy łączący autokorelację czasową i wokoder fazowy FFT.';

  @override
  String get pitchAlgoHybrid => 'Hybrid Jacobsen (Wokoder + Jacobsen)';

  @override
  String get pitchAlgoHybridDescription =>
      'Kompleksowa interpolacja FFT z 3 prążków przeciw skokom fazy na wysokich dźwiękach.';

  @override
  String get pitchAlgoMpm => 'MPM (Metoda McLeoda)';

  @override
  String get pitchAlgoMpmDescription =>
      'Znormalizowana funkcja różnicy kwadratowej (NSDF) eliminująca błędy oktawowe.';

  @override
  String get pitchAlgoTwm => 'TWM (Two-Way Mismatch)';

  @override
  String get pitchAlgoTwmDescription =>
      'Dwukierunkowe dopasowanie harmonicznych z kompensacją nieharmoniczności.';

  @override
  String get pitchAlgoPyin => 'pYIN (Probabilistyczne śledzenie ciągłe)';

  @override
  String get pitchAlgoPyinDescription =>
      'Probabilistyczne śledzenie wielu kandydatów z wygładzaniem czasowym.';

  @override
  String get octaveJumpGate => 'Bramka skoku oktawowego przy ataku';

  @override
  String get octaveJumpGateSummary =>
      'Tłumi przejściowe przeskoki oktawowe w trakcie ataku dźwięku.';

  @override
  String get medianFilter => 'Filtr medianowy anty-jitter';

  @override
  String get medianFilterSummary =>
      'Stosuje 3-punktowy ważony filtr medianowy przed średnią ruchomą.';

  @override
  String get acousticWeighting => 'Ważenie akustyczne';

  @override
  String get acousticWeightingSummary =>
      'Krzywa A tłumi przydźwięk sieci 50/60 Hz oraz szum tła.';

  @override
  String get acousticWeightingNone => 'Płaska (Bez ważenia)';

  @override
  String get acousticWeightingNoneDescription =>
      'Liniowa odpowiedź częstotliwościowa bez filtrowania.';

  @override
  String get acousticWeightingA => 'Ważenie A (Słuch ludzki)';

  @override
  String get acousticWeightingADescription =>
      'Krzywa IEC 61672 A; silnie tłumi niskie przydźwięki (Zalecane).';

  @override
  String get acousticWeightingC => 'Ważenie C (Duża głośność)';

  @override
  String get acousticWeightingCDescription =>
      'Standardowa krzywa C dla wysokich poziomów ciśnienia akustycznego.';

  @override
  String get instrumentTuner => 'Tuner instrumentów';

  @override
  String get scientificTuner => 'Tuner naukowy';

  @override
  String get selectInstrument => 'Wybierz instrument';

  @override
  String get referencePitchDialogTitle => 'Częstotliwość odniesienia A4 (Hz)';

  @override
  String get unlock => 'Odblokuj';

  @override
  String get retry => 'Ponów';

  @override
  String get dismiss => 'Zamknij';

  @override
  String get resetTo440hz => 'Przywróć 440 Hz';

  @override
  String get exportWav => 'Eksportuj WAV';

  @override
  String recordingExported(String filename) {
    return 'Wyeksportowano nagranie: $filename';
  }

  @override
  String get noRecordingData => 'Brak danych nagrania do eksportu';

  @override
  String exportFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String get restoreAutoDetection => 'Przywróć auto-detekcję';

  @override
  String lockedString(String note) {
    return 'Zablokowana struna: $note';
  }

  @override
  String get italian => 'Włoski';

  @override
  String get russian => 'Rosyjski';

  @override
  String get japanese => 'Japoński';

  @override
  String get portuguese => 'Portugalski';

  @override
  String get czech => 'Czeski';

  @override
  String get swedish => 'Szwedzki';

  @override
  String get spanish => 'Hiszpański';

  @override
  String get vietnamese => 'Wietnamski';

  @override
  String get keepScreenOnDesc =>
      'Zapobiega wyłączeniu ekranu podczas strojenia';

  @override
  String get toleranceDesc => 'Próg precyzji dla zielonego wskaźnika';

  @override
  String get preferFlatDesc =>
      'Wyświetlaj znaki przygodne jako bemole (♭) zamiast krzyżyków';

  @override
  String get chromaticAsStaffDesc =>
      'Wyświetlaj pięciolinię w trybie chromatycznym';

  @override
  String get sensitivityDesc => 'Próg wzmocnienia wejścia dla detekcji';

  @override
  String get octaveJumpGateDesc =>
      'Eliminuje chwilowe podwojenia oktawowe przy ataku';

  @override
  String get medianFilterDesc => 'Filtruje pojedyncze błędne skoki ramki';

  @override
  String get scientificModeDesc => 'Włącz widoki widma FFT i autokorelacji';

  @override
  String get numMovingAverageDesc => 'Liczba próbek bufora średniej ruchomej';

  @override
  String get windowSizeDesc => 'Długość bufora analizy w próbkach';

  @override
  String get pitchSearchFloor => 'Dolna granica wyszukiwania';

  @override
  String get overlapDesc => 'Nakładanie kolejnych okien analizy';

  @override
  String get pitchHistoryDurationDesc =>
      'Okno czasowe na wykresie historii wysokości';

  @override
  String get jumpToNewPitchDirect => 'Skocz natychmiast do nowej wysokości';

  @override
  String jumpToNewPitchMultiple(int count) {
    return 'Po $count zgodnych odczytach';
  }

  @override
  String get audioCaptureDesc => 'Pojemność bufora WAV (0 s wyłącza eksport)';

  @override
  String get audioCaptureDisabled => 'Wyłączone';

  @override
  String get displayOnLockScreenDesc =>
      'Pozwala na działanie tunera na zablokowanym ekranie';

  @override
  String get resetAllSettingsDesc => 'Przywróć domyślne parametry fabryczne';

  @override
  String get aboutTunerDesc => 'Wersja i specyfikacja techniczna';

  @override
  String get resetSettingsConfirmTitle => 'Resetuj ustawienia';

  @override
  String get resetSettingsConfirmMessage =>
      'Czy na pewno przywrócić wszystkie ustawienia domyślne? Tej operacji nie można cofnąć.';

  @override
  String get algorithmMpmDesc =>
      'Wysoka precyzja i niezawodne tłumienie skoków oktawowych.';

  @override
  String get algorithmTwmDesc =>
      'Dopasowanie harmoniczne widma dla złożonych brzmień.';

  @override
  String get algorithmClassicDesc =>
      'Autokorelacja FFT z parabolicznym dopasowaniem szczytu.';

  @override
  String get algorithmJacobsenDesc =>
      'Złożona 3-prążkowa interpolacja wokodera fazowego.';

  @override
  String get algorithmPyinDesc =>
      'Śledzenie ścieżki Viterbiego pomiędzy ramkami.';

  @override
  String get weightingNone => 'Brak (Płaska)';

  @override
  String get weightingNoneDesc => 'Surowe liniowe widmo częstotliwościowe.';

  @override
  String get windowingTophatDesc =>
      'Brak okna tłumiącego (najwyższa rozdzielczość).';

  @override
  String get windowingHammingDesc =>
      'Umiarkowane tłumienie listków bocznych (-42 dB).';

  @override
  String get windowingHanningDesc =>
      'Gładkie okno cos² z silnym tłumieniem bocznym.';

  @override
  String get pureBlackOled => 'Czysta czerń (OLED)';

  @override
  String get cancel => 'Anuluj';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get actions => 'Akcje';

  @override
  String get searchStretchTuningsHint => 'Szukaj strojeń rozciągniętych...';

  @override
  String get deleteStretchTuning => 'Usuń strojenie rozciągnięte';

  @override
  String deleteStretchTuningConfirm(String name) {
    return 'Czy na pewno usunąć „$name”?';
  }

  @override
  String get newStretchTuning => 'Nowe strojenie rozciągnięte';

  @override
  String get noStretchPointsDefined =>
      'Brak zdefiniowanych punktów.\nStuknij +, aby dodać.';

  @override
  String get editStretchPoint => 'Edytuj punkt';

  @override
  String get addStretchPoint => 'Dodaj punkt';

  @override
  String get frequencyHz => 'Częstotliwość (Hz)';

  @override
  String get stretchCents => 'Rozciągnięcie (Centy)';

  @override
  String get frequencyMustBeIncreasing => 'Musi być > poprzedniej';

  @override
  String get createNewStretchTuning => 'Utwórz strojenie rozciągnięte';

  @override
  String get predefinedSection => 'PREDEFINIOWANE';

  @override
  String get customSection => 'WŁASNE';

  @override
  String get searchInstruments => 'Szukaj instrumentów...';

  @override
  String get customInstruments => 'Własne instrumenty';

  @override
  String get predefinedInstruments => 'Predefiniowane instrumenty';

  @override
  String get newInstrument => 'Nowy instrument';

  @override
  String get deleteInstrument => 'Usuń instrument';

  @override
  String deleteInstrumentConfirm(String name) {
    return 'Czy na pewno usunąć „$name”?';
  }

  @override
  String get instrumentNameEmpty => 'Nazwa instrumentu nie może być pusta';

  @override
  String get addString => 'Dodaj strunę';

  @override
  String get deleteString => 'Usuń strunę';

  @override
  String get selectIcon => 'Wybierz ikonę';

  @override
  String get duplicate => 'Duplikuj';

  @override
  String get guitarDropD => 'Gitara 6-strunowa (Drop D)';

  @override
  String get guitarDadgad => 'Gitara 6-strunowa (DADGAD)';

  @override
  String get guitarOpenD => 'Gitara 6-strunowa (Open D)';

  @override
  String get guitarOpenG => 'Gitara 6-strunowa (Open G)';

  @override
  String get banjo => 'Bandżo 5-strunowe';

  @override
  String get mandolin => 'Mandolina';

  @override
  String get viola => 'Altówka';

  @override
  String get uiSection => 'Interfejs i wygląd';

  @override
  String get waveformStrokeWidth => 'Grubość linii przebiegu';

  @override
  String waveformStrokeWidthSummary(String width) {
    return 'Grubość linii wykresu wysokości: $width px';
  }

  @override
  String get aboutApp => 'O aplikacji';

  @override
  String get aboutAppSummary => 'Wersja, kod źródłowy, licencja i uwagi prawne';

  @override
  String get appDescription =>
      'Precyzyjny wieloplatformowy tuner chromatyczny z algorytmami DSP i historycznymi temperamentami.';

  @override
  String get version => 'Wersja';

  @override
  String get sourceCode => 'Repozytorium kodu źródłowego';

  @override
  String get sourceCodeUrl => 'https://codeberg.org/thetwom/Tuner';

  @override
  String get license => 'Licencja';

  @override
  String get licenseGpl => 'GNU General Public License v3.0 (GPLv3)';

  @override
  String get licenseGplShort => 'GNU General Public License v3.0';

  @override
  String get thirdPartyLicenses => 'Licencje firm trzecich';

  @override
  String get thirdPartyLicensesSummary =>
      'Licencje open source i informacje o prawach autorskich';

  @override
  String get viewDetails => 'Pokaż szczegóły';

  @override
  String get notationSettings => 'System notacji';

  @override
  String get notationSettingsSummary => 'Konwencje nazw dźwięków i zapis oktaw';

  @override
  String get octaveNotation => 'Notacja oktaw';

  @override
  String get notationStandard => 'Standardowa (Regionalna)';

  @override
  String get notationStandardDesc =>
      'Nazwy regionalne (C, D, E, F, G, A, H/B zależnie od języka)';

  @override
  String get notationInternationalDesc =>
      'Międzynarodowe nazwy łacińskie z B (bez H)';

  @override
  String get notationSolfegeDesc =>
      'Solmizacja stała (Do, Re, Mi, Fa, Sol, La, Si)';

  @override
  String get notationCarnaticDesc =>
      'Klasyczna notacja karnatycka Swara (Sa, Ri, Ga, Ma, Pa, Dha, Ni)';

  @override
  String get notationHindustaniDesc =>
      'Klasyczna notacja hindustańska Swara z odmianami Komal i Tivra';

  @override
  String get notationByzantineDesc =>
      'Tradycyjne bizantyjskie nazwy liturgiczne (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)';

  @override
  String get notationVietnameseDesc =>
      'Tradycyjne wietnamskie nazwy ngũ cung (Hò, Xự, Xang, Xê, Cống)';

  @override
  String get octaveScientific => 'Naukowa (C4, A4)';

  @override
  String get octaveScientificDesc =>
      'Naukowy zapis wysokości z całkowitym indeksem oktawy';

  @override
  String get octaveHelmholtz => 'Helmholtza (c\', a\')';

  @override
  String get octaveHelmholtzDesc =>
      'Klasyczny zapis Helmholtza ze znakami prim i indeksami';

  @override
  String get mpmParams => 'Parametry algorytmu MPM';

  @override
  String get mpmCutoffClarity => 'Próg przejrzystości';

  @override
  String get mpmCutoffClaritySummary =>
      'Próg znormalizowanej różnicy kwadratowej dla okresowości';

  @override
  String get mpmPeakThresholdRatio => 'Współczynnik progu szczytu';

  @override
  String get mpmPeakThresholdRatioSummary =>
      'Ułamek maksimum do akceptacji szczytów subharmonicznych';

  @override
  String get twmParams => 'Parametry algorytmu TWM';

  @override
  String get twmMaxHarmonics => 'Maks. ocenianych harmonicznych';

  @override
  String get twmMaxHarmonicsSummary =>
      'Liczba szczytów harmonicznych porównywanych z tonem podstawowym';

  @override
  String get twmInharmonicity => 'Nieharmoniczność struny (B)';

  @override
  String get twmInharmonicitySummary =>
      'Współczynnik dyspersji sztywnych strun fortepianów i klawesynów';

  @override
  String get twmMaxMismatchError => 'Maks. próg błędu niedopasowania';

  @override
  String get twmMaxMismatchErrorSummary =>
      'Próg odrzucenia niedopasowanych wzorców widmowych';

  @override
  String get staffDisplaySettings => 'Opcje wyświetlania pięciolinii';

  @override
  String get showStaffTargetNote => 'Pokaż dźwięk docelowy na pięciolinii';

  @override
  String get showStaffTargetNoteSummary =>
      'Wyświetlaj nutę odniesienia na klasycznej pięciolinii';

  @override
  String get showStaffCurrentNote => 'Pokaż bieżącą wysokość na pięciolinii';

  @override
  String get showStaffCurrentNoteSummary =>
      'Wyświetlaj bieżący zmierzony dźwięk na pięciolinii';

  @override
  String get information => 'Informacje';

  @override
  String get importAndAnalyzeAudio => 'Importuj i analizuj dźwięk';

  @override
  String get importAudioTitle => 'Importuj dźwięk do analizy';

  @override
  String get selectAudioSourcePrompt =>
      'Wybierz źródło dźwięku do analizy offline:';

  @override
  String get chooseAudioFileTitle => 'Wybierz plik audio z urządzenia...';

  @override
  String get chooseAudioFileSubtitle => 'WAV, AAC, M4A, MP3, FLAC, OGG';

  @override
  String get decodingAnalyzingAudio => 'Dekodowanie i analiza dźwięku...';

  @override
  String get audioDecodingNoticeTitle => 'Informacja o dekodowaniu dźwięku';

  @override
  String failedToLoadAudio(String error) {
    return 'Nie udało się wczytać dźwięku: $error\n\nObsługiwane formaty: WAV, AAC, M4A, MP3, FLAC, OGG.';
  }

  @override
  String savedWavSnapshot(String target, int bytes) {
    return 'Zapisano zrzut WAV: $target ($bytes bajtów)';
  }

  @override
  String get noCapturedAudioToExport =>
      'Brak przechwyconego dźwięku do wyeksportowania';

  @override
  String failedToSaveWavSnapshot(String error) {
    return 'Nie udało się zapisać pliku WAV: $error';
  }

  @override
  String get audioPitchAnalysis => 'Analiza wysokości dźwięku';

  @override
  String get reanalyzeAudio => 'Ponowna analiza dźwięku';

  @override
  String get analyze => 'Analizuj';

  @override
  String get changeAlgorithmWeighting => 'Zmień algorytm / ważenie';

  @override
  String get openAnotherAudioFile => 'Otwórz inny plik audio';

  @override
  String failedToReanalyzeAudio(String error) {
    return 'Ponowna analiza nie powiodła się: $error';
  }

  @override
  String get playAction => 'Odtwórz';

  @override
  String get pauseAction => 'Pauza';

  @override
  String get muteAction => 'Wycisz';

  @override
  String get unmuteAction => 'Wyłącz wyciszenie';

  @override
  String framesCount(int count) {
    return '$count ramek';
  }

  @override
  String samplesCount(int count) {
    return '$count próbek';
  }

  @override
  String scalePrefix(String sequence) {
    return 'Skala: $sequence';
  }

  @override
  String get highPrecisionAcousticTuner => 'Precyzyjny tuner akustyczny';

  @override
  String get scaleIntervals => 'Interwały skali';

  @override
  String get noteColumn => 'Dźwięk';

  @override
  String get centsColumn => 'Centy';

  @override
  String get ratioColumn => 'Stosunek';

  @override
  String get centsOffsetColumn => 'Odchyłka (centy)';

  @override
  String get scaleDegreeIntervalsCents => 'Interwały stopni skali (Centy)';

  @override
  String get harmonicFrequencyRatios => 'Harmoniczne stosunki częstotliwości';

  @override
  String get commaLegend =>
      'PC = Komat pitagorejski (531441/524288), SC = Komat syntoniczny (81/80), S = Schizma (32805/32768).';

  @override
  String rootWithValue(String root) {
    return 'Pryma: $root';
  }

  @override
  String get fifthColumn => 'Kwinta';

  @override
  String get modificationColumn => 'Modyfikacja';

  @override
  String get offsetColumn => 'Odchyłka';

  @override
  String fifthIndex(int index) {
    return 'Kwinta $index';
  }

  @override
  String get closingGap => 'Luka zamknięcia';

  @override
  String get closingFifthFC => 'F – C (domykająca)';

  @override
  String get importScl => 'Importuj .scl';

  @override
  String get exportScl => 'Eksportuj .scl';

  @override
  String get exportSclTitle => 'Eksportuj Scala (.scl)';

  @override
  String get newCustomTemperament => 'Nowy własny temperament';

  @override
  String get invalidSclFile => 'Nieprawidłowy plik Scala (.scl).';

  @override
  String failedToImportScl(String error) {
    return 'Błąd importu .scl: $error';
  }

  @override
  String failedToExportScl(String error) {
    return 'Błąd eksportu .scl: $error';
  }

  @override
  String deleteCustomTemperamentConfirm(String name) {
    return 'Usunąć własny temperament „$name”?';
  }

  @override
  String stepsPerOctaveCount(int count) {
    return '$count kroków na oktawę';
  }

  @override
  String mustBeGreaterThanCents(String cents) {
    return 'Musi być > $cents ¢';
  }

  @override
  String editNoteIndexName(int index) {
    return 'Edytuj nazwę dźwięku #$index';
  }

  @override
  String get noteNameLabel => 'Nazwa dźwięku';

  @override
  String enterNumberOfStepsPrompt(int min, int max) {
    return 'Podaj liczbę stopni na oktawę ($min – $max):';
  }

  @override
  String get pleaseEnterNumber => 'Podaj liczbę';

  @override
  String get invalidInteger => 'Nieprawidłowa liczba całkowita';

  @override
  String mustBeBetweenRange(int min, int max) {
    return 'Musi mieścić się między $min a $max';
  }

  @override
  String get invalidStretchTuningFile =>
      'Nieprawidłowy plik strojenia rozciągniętego.';

  @override
  String importedStretchName(int index) {
    return 'Zaimportowane strojenie $index';
  }

  @override
  String failedToImportStretchTunings(String error) {
    return 'Błąd importu strojeń rozciągniętych: $error';
  }

  @override
  String failedToExportStretchTunings(String error) {
    return 'Błąd eksportu strojeń rozciągniętych: $error';
  }

  @override
  String get exportCustomStretchTunings =>
      'Eksportuj własne strojenia rozciągnięte';

  @override
  String get importStretchTunings => 'Importuj strojenia rozciągnięte';

  @override
  String get frequencyRequired => 'Częstotliwość jest wymagana';

  @override
  String get mustBePositiveNumber => 'Musi być liczbą dodatnią';

  @override
  String get mustBeMax50000Hz => 'Musi być <= 50000 Hz';

  @override
  String get frequencyAlreadyExists => 'Taka częstotliwość już istnieje';

  @override
  String get stretchRequired => 'Rozciągnięcie jest wymagane';

  @override
  String get mustBeValidNumber => 'Musi być prawidłową liczbą';

  @override
  String get mustBeBetweenPlusMinus1200 =>
      'Musi mieścić się w -1200 .. +1200 ¢';

  @override
  String octaveNumber(int octave) {
    return 'Oktawa $octave';
  }

  @override
  String get standardPresets => 'Standardowe ustawienia';

  @override
  String get preset440Concert => '440 Hz (Koncertowa)';

  @override
  String get preset442Symphony => '442 Hz (Symfoniczna)';

  @override
  String get preset415Baroque => '415 Hz (Barokowa)';

  @override
  String get preset432Verdi => '432 Hz (Verdi)';

  @override
  String get invalidNumberFormat => 'Nieprawidłowy format liczby';

  @override
  String get frequencyMustBeGreaterThanZero =>
      'Częstotliwość musi być większa od zera';

  @override
  String get invalidInstrumentFile => 'Nieprawidłowy plik instrumentu.';

  @override
  String failedToImportInstruments(String error) {
    return 'Błąd importu instrumentów: $error';
  }

  @override
  String failedToExportInstruments(String error) {
    return 'Błąd eksportu instrumentów: $error';
  }

  @override
  String get exportCustomInstruments => 'Eksportuj własne instrumenty';

  @override
  String get importInstruments => 'Importuj instrumenty';

  @override
  String get allSemitonesChromatic => 'Wszystkie półtony (Chromatyczny)';

  @override
  String get customInstrumentDefaultName => 'Własny instrument';

  @override
  String stringsPreviewCount(int count) {
    return 'Podgląd strun ($count strun)';
  }

  @override
  String pitchForString(int index, String note) {
    return 'Wysokość struny $index: $note';
  }

  @override
  String get accidentalLabel => 'Znak przygodny: ';

  @override
  String get naturalAccidental => 'Kasownik (♮)';

  @override
  String get sharpAccidental => 'Krzyżyk (♯)';

  @override
  String get flatAccidental => 'Bemol (♭)';

  @override
  String get octaveLabel => 'Oktawa: ';

  @override
  String get selectClef => 'Wybierz klucz';

  @override
  String get microphoneSilentMuted =>
      'Wejście mikrofonowe jest wyciszone (sprawdź przełącznik).';

  @override
  String get audioRecordPermissionPermanentRationale =>
      'Uprawnienie do mikrofonu zostało trwale odrzucone. Otwórz Ustawienia.';

  @override
  String get temperamentEditorTitle => 'Edytor temperamentu';

  @override
  String get numberOfNotesTitle => 'Liczba dźwięków';

  @override
  String get deleteLabel => 'Usuń';

  @override
  String get editLabel => 'Edytuj';

  @override
  String get oscilloscope => 'Oscyloskop';

  @override
  String get shareFile => 'Udostępnij';

  @override
  String failedToShare(String error) {
    return 'Nie udało się udostępnić: $error';
  }

  @override
  String get showQuickSettingsBar => 'Pokaż dolny pasek';

  @override
  String get showQuickSettingsBarDesc =>
      'Wyświetlaj na dole skróty dźwięku odniesienia, temperacji, znaków przykluczowych i strojenia rozciągniętego';

  @override
  String get scientificSections => 'Sekcje tunera naukowego';

  @override
  String get scientificSectionsDesc =>
      'Włącz lub zmień kolejność paneli w tunerze naukowym';

  @override
  String get scientificSectionSpectrum => 'Widmo częstotliwości (FFT)';

  @override
  String get scientificSectionAutocorrelation => 'Autokorelacja / Oscyloskop';

  @override
  String get scientificSectionPitchHistory => 'Historia wysokości dźwięku';

  @override
  String get scientificSectionNoteStaff => 'Pięciolinia';

  @override
  String get microphoneAccessTitle => 'Dostęp do mikrofonu';

  @override
  String get insufficientAudioForPitch =>
      'Za mało próbek dźwięku do analizy wysokości tonu.';

  @override
  String get playbackUnavailable =>
      'Odtwarzanie dźwięku jest niedostępne. Nadal można przeglądać analizę.';

  @override
  String get scrollStringsToCenter => 'Wyśrodkuj listę strun';

  @override
  String get scrollToNextMatchingString =>
      'Przejdź do następnej pasującej struny';

  @override
  String get pitchHistoryNoteSpacing => 'Odstępy wykresu wysokości';

  @override
  String get pitchHistoryNoteSpacingSummary =>
      'Dostosuj pionowe odstępy między dźwiękami na wykresie';

  @override
  String get pitchHistoryExponentialScale =>
      'Prawdziwa skala wysokości (wykładnicza)';

  @override
  String get pitchHistoryExponentialScaleSummary =>
      'Użyj liniowej osi częstotliwości z wykładniczym odstępem dźwięków';

  @override
  String get metroAppName => 'Metronom';

  @override
  String get metroSpeed => 'Tempo';

  @override
  String get metroBeatNote => 'Jednostka metryczna';

  @override
  String get metroSixteenth => 'Szesnastka';

  @override
  String get metroEighth => 'Ósemka';

  @override
  String get metroQuarter => 'Ćwierćnuta';

  @override
  String get metroBeatsPerMinute => 'Uderzenia na minutę';

  @override
  String get metroSound => 'Dźwięk';

  @override
  String get metroNoteValue => 'Wartość nuty';

  @override
  String get metroRhythm => 'Rytm';

  @override
  String get metroSpeedIncrement => 'Krok tempa';

  @override
  String get metroSpeedLimits => 'Zakres tempa';

  @override
  String get metroMinimumSpeed => 'Minimalne tempo';

  @override
  String get metroMaximumSpeed => 'Maksymalne tempo';

  @override
  String get metroSpeedChangingSensitivity => 'Czułość zmiany tempa';

  @override
  String get metroTapIn => 'Wystukaj tempo';

  @override
  String get metroAlternate => 'Naprzemiennie';

  @override
  String get metroBounce => 'Odbijanie';

  @override
  String get metroBlink => 'Miganie';

  @override
  String get metroTickVisualization => 'Wizualizacja uderzeń';

  @override
  String get metroMinimize => 'Zwiń';

  @override
  String get metroMaximize => 'Rozwiń';

  @override
  String get metroOff => 'Wyłączone';

  @override
  String metroLineN(int count) {
    return 'Wiersz $count';
  }

  @override
  String get metroAddNoteline => 'Dodaj wiersz';

  @override
  String metroNSelected(int count) {
    return 'Wybrano $count';
  }

  @override
  String get metroReset => 'Resetuj';

  @override
  String get metroVolume => 'Głośność';

  @override
  String metroPercent(int percent) {
    return '$percent%';
  }

  @override
  String metroVolumeAndPercent(int percent) {
    return 'Głośność, $percent%';
  }

  @override
  String get metroMoveLeft => 'Przesuń w lewo';

  @override
  String get metroMoveRight => 'Przesuń w prawo';

  @override
  String get metroMoveDown => 'Przenieś w dół';

  @override
  String get metroMoveUp => 'Przenieś w górę';

  @override
  String get metroBaseDrum => 'Bęben basowy';

  @override
  String get metroSnare => 'Werbel';

  @override
  String get metroSticks => 'Pałeczki';

  @override
  String get metroWoodblock => 'Pudełko akustyczne';

  @override
  String get metroClaves => 'Klawesy';

  @override
  String get metroHihat => 'Hi-hat';

  @override
  String get metroNoteRest => 'Pauza';

  @override
  String get metroPlaybackError =>
      'Nie można uruchomić metronomu. Spróbuj ponownie.';

  @override
  String metroStepsPerCm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroków na cm',
      many: '$count kroków na cm',
      few: '$count kroki na cm',
      one: '$count krok na cm',
    );
    return '$_temp0';
  }

  @override
  String get metroSelection => 'Zaznacz wiersz lub usuń zaznaczenie';

  @override
  String get metroSaveError => 'Nie udało się zapisać ustawień metronomu.';

  @override
  String get metroTuning => 'Strojenie';

  @override
  String get metroAddEffect => 'Dodaj efekt';

  @override
  String get metroRandomMute => 'Losowe wyciszanie';

  @override
  String metroRandomMuteProbability(int percent) {
    return 'Losowe wyciszanie, $percent%';
  }

  @override
  String metroProbabilityToBeMuted(int percent) {
    return 'Prawdopodobieństwo wyciszenia wynosi $percent%';
  }

  @override
  String get metroNotesAlwaysMuted => 'Wszystkie nuty wyciszone';

  @override
  String get metroNoNotesMuted => 'Żadna nuta nie jest wyciszona';

  @override
  String get metroStartAtNthCycle => 'Cykl początkowy';

  @override
  String metroStartAtNthCycleValue(int count) {
    return 'Od cyklu $count';
  }

  @override
  String get metroValueMustBeGreaterThanZero =>
      'Wartość musi być większa od zera.';

  @override
  String get metroModifyBpm => 'Zmiana tempa';

  @override
  String get metroChangeBy => 'Zmień o';

  @override
  String get metroEvery => 'Co';

  @override
  String get metroCycles => 'cykli';

  @override
  String get metroStopAt => 'Zatrzymaj przy';

  @override
  String get metroStopPlaybackAtLimit =>
      'Zatrzymaj odtwarzanie po osiągnięciu limitu';

  @override
  String get metroPlaybackStopsAtLimit =>
      'Odtwarzanie zatrzyma się po osiągnięciu limitu';

  @override
  String get metroLimitReached => 'Osiągnięto limit';

  @override
  String metroModifyBpmLimit(String limit) {
    return 'Zatrzymaj przy $limit bpm';
  }

  @override
  String metroModifyBpmSummary(int count, String delta) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$delta bpm co $count cykli',
      few: '$delta bpm co $count cykle',
      one: '$delta bpm co cykl',
    );
    return '$_temp0';
  }

  @override
  String metroStepWarning(String delta, String step) {
    return 'Zmiana ($delta bpm) nie jest wielokrotnością ustawionego kroku ($step bpm). Tempo zostanie zaokrąglone.';
  }

  @override
  String metroLimitWarning(String limit, String minimum, String maximum) {
    return 'Limit ($limit bpm) wykracza poza ustawiony zakres ($minimum–$maximum bpm) i jest nieosiągalny.';
  }

  @override
  String get metroStopPlayback => 'Zatrzymaj odtwarzanie';

  @override
  String get metroCyclesUntilStop => 'Liczba cykli do zatrzymania';

  @override
  String metroStopPlaybackAfterNCycles(int count) {
    return 'Liczba cykli do zatrzymania: $count';
  }

  @override
  String get metroTapAutoStart => 'Automatyczny start';

  @override
  String get metroPlayAfterTaps => 'Liczba stuknięć do startu';

  @override
  String metroTapCount(int count) {
    return 'Wystukaj tempo ($count)';
  }

  @override
  String metroPlayAfterNTaps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start po $count stuknięciach',
      one: 'Start po $count stuknięciu',
    );
    return '$_temp0';
  }

  @override
  String metroTapAccuracy(int count) {
    return 'Stukaj dalej dla większej dokładności ($count)';
  }

  @override
  String get metroStopwatch => 'Stoper';

  @override
  String get metroTakeTime => 'Mierz czas';

  @override
  String get metroCountBars => 'Licz takty';

  @override
  String get metroCountBeats => 'Licz uderzenia';

  @override
  String metroTimeInterval(String seconds) {
    return 'Odstęp czasu: $seconds s';
  }

  @override
  String get metroSecondsWord => 'sekundy';

  @override
  String get metroBars => 'takty';

  @override
  String get metroBeats => 'uderzenia';

  @override
  String metroSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get metroScene => 'Scena';

  @override
  String get metroScenes => 'Sceny';

  @override
  String get metroSceneName => 'Nazwa sceny';

  @override
  String get metroSaveScene => 'Zapisz scenę';

  @override
  String get metroSaveAs => 'Zapisz jako…';

  @override
  String get metroEditScene => 'Edytuj scenę';

  @override
  String get metroCopyScene => 'Kopiuj scenę';

  @override
  String get metroNewScene => 'Nowa';

  @override
  String get metroNoScenes => 'Brak zapisanych scen.';

  @override
  String get metroCompactView => 'Widok kompaktowy';

  @override
  String get metroDetailedView => 'Widok szczegółowy';

  @override
  String get metroFollowTheme => 'Zgodnie z motywem głównym';

  @override
  String get metroPreviousScene => 'Poprzednia scena';

  @override
  String get metroNextScene => 'Następna scena';

  @override
  String metroLoadScenes(int count) {
    return 'Liczba wczytanych scen: $count';
  }

  @override
  String get metroShareScenes => 'Udostępnij elementy';

  @override
  String get metroExportScenes => 'Zapisz elementy do pliku';

  @override
  String get metroImportScenes => 'Wczytaj elementy z pliku';

  @override
  String get metroNoScenesToSave => 'Brak elementów do zapisania.';

  @override
  String get metroNoScenesToShare => 'Brak elementów do udostępnienia.';

  @override
  String get metroSceneWriteFailed =>
      'Nie udało się zapisać elementów do pliku';

  @override
  String get metroSounds => 'Dźwięki';

  @override
  String get metroPercussion => 'Perkusja';

  @override
  String get metroSineWaves => 'Fale sinusoidalne';

  @override
  String get metroSoundEditor => 'Edytor dźwięków';

  @override
  String get metroChooseSound => 'Wybierz dźwięk';

  @override
  String get metroOpenFile => 'Otwórz plik';

  @override
  String get metroBuiltInSound => 'Wybierz wbudowany dźwięk';

  @override
  String get metroBankName => 'Nazwa banku dźwięków';

  @override
  String get metroCopyNoun => 'Kopia';

  @override
  String get metroSine => 'Sinusoida';

  @override
  String get metroDuration => 'Czas trwania';

  @override
  String get metroSoundLoading => 'Wczytywanie…';

  @override
  String metroSoundShortened(String seconds) {
    return 'Skrócono do $seconds s.';
  }

  @override
  String metroSoundImported(String seconds) {
    return 'Zaimportowano $seconds s.';
  }

  @override
  String get metroSoundFailed => 'Nie udało się wczytać pliku.';

  @override
  String get metroVibrationDuration => 'Czas wibracji';

  @override
  String get metroAudition => 'Odsłuchaj dźwięk';

  @override
  String get metroCreateBank => 'Utwórz bank dźwięków';

  @override
  String get metroVisualization => 'Wizualizacja';

  @override
  String get metroDelayVisualEffects => 'Opóźnienie efektów wizualnych';

  @override
  String get metroSpeedSelection => 'Wybór tempa';

  @override
  String get metroVibration => 'Wibracje';

  @override
  String get metroVibratingNotes => 'Wibracje przy nutach';

  @override
  String get metroVibrationStrength => 'Siła wibracji';

  @override
  String get metroVibrationDelay => 'Opóźnienie wibracji';

  @override
  String metroMilliseconds(int value) {
    return '$value ms';
  }

  @override
  String get metroSampleRate => 'Częstotliwość próbkowania';

  @override
  String get metroQueue => 'Bufor dźwięku';

  @override
  String get metroTranslations => 'Tłumaczenia';

  @override
  String get metroAudioApi => 'API audio';
}
