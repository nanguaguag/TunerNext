import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/app_localizations.dart';

/// SVG icons used in the Strings sidebar for re-centering or cycling to the next matching string.
///
/// 1:1 parity with Kotlin `ic_scroll_center_only_arrows.xml` and `ic_scroll_next_only_arrow.xml`.
class ScrollIcons {
  ScrollIcons._();

  static const String scrollCenterSvg = '''
<svg viewBox="0 0 29 65" xmlns="http://www.w3.org/2000/svg">
  <path d="m25.9126,9.6322 l-11.1682,11.3647 -11.1682,-11.3647" stroke="currentColor" stroke-width="3.2" fill="none" stroke-linecap="butt"/>
  <path d="m14.7444,0.9921v20.0048" stroke="currentColor" stroke-width="2.6" fill="none" stroke-linecap="butt"/>
  <path d="m3.6099,55.2529 l11.1682,-11.3647 11.1682,11.3647" stroke="currentColor" stroke-width="3.2" fill="none" stroke-linecap="butt"/>
  <path d="m14.7781,63.8531v-19.9676" stroke="currentColor" stroke-width="2.6" fill="none" stroke-linecap="butt"/>
</svg>
''';

  static const String scrollCenterStringSvg = '''
<svg viewBox="0 0 29 65" xmlns="http://www.w3.org/2000/svg">
  <path d="M8.1044,26.5749h13.4268v11.7066h-13.4268z" fill="currentColor"/>
  <path d="m1.241,32.2902h26.9904" stroke="currentColor" stroke-width="3.19442" fill="none" stroke-linecap="butt"/>
</svg>
''';

  static const String scrollNextSvg = '''
<svg viewBox="0 0 29 65" xmlns="http://www.w3.org/2000/svg">
  <path d="m25.9126,29.6322 l-11.1682,11.3647 -11.1682,-11.3647" stroke="currentColor" stroke-width="3.2" fill="none" stroke-linecap="butt"/>
  <path d="m14.7444,20.9921v20.0048" stroke="currentColor" stroke-width="2.6" fill="none" stroke-linecap="butt"/>
</svg>
''';

  static const String scrollNextStringsSvg = '''
<svg viewBox="0 0 29 65" xmlns="http://www.w3.org/2000/svg">
  <path d="M8.1044,5.5749h13.4268v11.7066h-13.4268z" fill="currentColor"/>
  <path d="m1.241,11.2902h26.9904" stroke="currentColor" stroke-width="3.19442" fill="none" stroke-linecap="butt"/>
  <path d="M8.1044,47.5749h13.4268v11.7066h-13.4268z" fill="currentColor"/>
  <path d="m1.241,53.2902h26.9904" stroke="currentColor" stroke-width="3.19442" fill="none" stroke-linecap="butt"/>
</svg>
''';
}

/// Icon button indicating that the string list can be scrolled back to the center target string.
class ScrollCenterIcon extends StatelessWidget {
  const ScrollCenterIcon({
    super.key,
    this.color,
    this.stringColor,
    this.size = const Size(22, 48),
    this.onTap,
  });

  final Color? color;
  final Color? stringColor;
  final Size size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveColor = color ?? colorScheme.primary;
    final effectiveStringColor =
        stringColor ?? colorScheme.onSurfaceVariant.withValues(alpha: 0.75);

    return Semantics(
      button: true,
      label:
          AppLocalizations.of(context)?.scrollStringsToCenter ??
          'Scroll to center',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SvgPicture.string(
                ScrollIcons.scrollCenterStringSvg,
                colorFilter: ColorFilter.mode(
                  effectiveStringColor,
                  BlendMode.srcIn,
                ),
                fit: BoxFit.contain,
              ),
              SvgPicture.string(
                ScrollIcons.scrollCenterSvg,
                colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon button indicating that multiple matching strings exist and user can cycle to the next one.
class ScrollNextIcon extends StatelessWidget {
  const ScrollNextIcon({
    super.key,
    this.color,
    this.stringColor,
    this.size = const Size(22, 48),
    this.onTap,
  });

  final Color? color;
  final Color? stringColor;
  final Size size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveColor = color ?? colorScheme.primary;
    final effectiveStringColor =
        stringColor ?? colorScheme.onSurfaceVariant.withValues(alpha: 0.75);

    return Semantics(
      button: true,
      label:
          AppLocalizations.of(context)?.scrollToNextMatchingString ??
          'Scroll to next string',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SvgPicture.string(
                ScrollIcons.scrollNextStringsSvg,
                colorFilter: ColorFilter.mode(
                  effectiveStringColor,
                  BlendMode.srcIn,
                ),
                fit: BoxFit.contain,
              ),
              SvgPicture.string(
                ScrollIcons.scrollNextSvg,
                colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
