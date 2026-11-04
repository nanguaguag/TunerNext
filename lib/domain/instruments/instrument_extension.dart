import '../../l10n/app_localizations.dart';
import 'instrument.dart';

/// Extension to obtain human-readable localized names for predefined instruments.
extension LocalizedInstrumentName on Instrument {
  String getLocalizedName(AppLocalizations? l10n) {
    if (l10n == null) return name;
    switch (nameResourceKey) {
      case 'chromatic':
        return l10n.chromatic;
      case 'guitar_eadgbe':
        return l10n.guitarEadgbe;
      case 'guitar_drop_d':
        return l10n.guitarDropD;
      case 'guitar_dadgad':
        return l10n.guitarDadgad;
      case 'guitar_open_d':
        return l10n.guitarOpenD;
      case 'guitar_open_g':
        return l10n.guitarOpenG;
      case 'bass_eadg':
        return l10n.bassEadg;
      case 'bass_beadg':
        return l10n.bassBeadg;
      case 'ukulele_gcea':
        return l10n.ukuleleGcea;
      case 'violin_gdae':
        return l10n.violinGdae;
      case 'cello_cgda':
        return l10n.celloCgda;
      case 'double_bass_eadg':
        return l10n.doubleBassEadg;
      case 'banjo_gdegd':
        return l10n.banjo;
      case 'mandolin_gdae':
        return l10n.mandolin;
      case 'viola_cgda':
        return l10n.viola;
      default:
        return name;
    }
  }
}
