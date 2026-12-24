import 'package:flutter/material.dart';

/// Use the same units for the current and the next accessible slider values.
/// Some controls store an index, not the number displayed to the musician.
class MetroSlider extends StatelessWidget {
  const MetroSlider({
    super.key,
    this.sliderKey,
    required this.title,
    required this.format,
    required this.value,
    required this.onChanged,
    this.divisions,
    this.min = 0,
    this.max = 1,
    this.label,
    this.vertical = false,
  });

  final Key? sliderKey;
  final String title;
  final String Function(double) format;
  final double value, min, max;
  final ValueChanged<double>? onChanged;
  final int? divisions;
  final String? label;

  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final popup = vertical ? null : label;
    return MergeSemantics(
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          valueIndicatorShape: popup == null ? null : _ValueIndicator(popup),
          showValueIndicator: popup == null
              ? ShowValueIndicator.never
              : ShowValueIndicator.onDrag,
          trackHeight: 16,
          overlayShape: RoundSliderOverlayShape(
            overlayRadius: vertical ? 2 : 8,
          ),
          trackShape: vertical
              ? const _VerticalTrack()
              : const GappedSliderTrackShape(),
          trackGap: 8,
          thumbShape: const HandleThumbShape(),
          thumbSize: const WidgetStatePropertyAll(Size(4, 44)),
          tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 2),
        ),
        child: vertical ? _VerticalSlider(this) : _slider(),
      ),
    );
  }

  Widget _slider([OverlayPortalController? indicator]) => SizedBox(
    height: kMinInteractiveDimension,
    child: Slider(
      key: sliderKey,
      min: min,
      max: max,
      divisions: divisions,
      value: value,
      label: title,
      semanticFormatterCallback: format,
      onChanged: onChanged,
      onChangeStart: indicator == null ? null : (_) => indicator.show(),
      onChangeEnd: indicator == null ? null : (_) => indicator.hide(),
    ),
  );
}

// The 4 dp handle travels all the way to the ends of the vertical track.
// The default rounded track reserves another half-track at either end.
class _VerticalTrack extends GappedSliderTrackShape {
  const _VerticalTrack();

  @override
  bool get isRounded => false;
}

class _VerticalSlider extends StatefulWidget {
  const _VerticalSlider(this.slider);
  final MetroSlider slider;

  @override
  State<_VerticalSlider> createState() => _VerticalSliderState();
}

class _VerticalSliderState extends State<_VerticalSlider> {
  final _indicator = OverlayPortalController();

  @override
  Widget build(BuildContext context) {
    final slider = widget.slider;
    // Keep the text outside the rotated subtree and the editor scroll clip.
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _indicator,
      overlayChildBuilder: (context, info) {
        final size = info.childSize;
        final fraction =
            (slider.value - slider.min) / (slider.max - slider.min);
        final anchor = MatrixUtils.transformPoint(
          info.childPaintTransform,
          Offset(
            size.width / 2 + 22 + 4,
            2 + (size.height - 4) * (1 - fraction),
          ),
        );
        final theme = Theme.of(context);
        return IgnorePointer(
          child: ExcludeSemantics(
            child: Align(
              alignment: Alignment.topLeft,
              child: Transform.translate(
                offset: anchor,
                child: FractionalTranslation(
                  translation: const Offset(0, -.5),
                  child: Material(
                    key: const Key('note-volume-indicator'),
                    color: theme.colorScheme.inverseSurface,
                    shape: const StadiumBorder(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Text(
                        slider.label ?? slider.format(slider.value),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RotatedBox(quarterTurns: 3, child: slider._slider(_indicator)),
      ),
    );
  }
}

// Slider also uses its label as the accessibility label. Keep the number in
// the thumb popup only, since semanticFormatterCallback already announces it.
class _ValueIndicator extends RoundedRectSliderValueIndicatorShape {
  const _ValueIndicator(this.text);
  final String text;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final number = TextPainter(
      text: TextSpan(text: text, style: sliderTheme.valueIndicatorTextStyle),
      textDirection: textDirection,
      textScaler: labelPainter.textScaler,
    )..layout();
    try {
      super.paint(
        context,
        center,
        activationAnimation: activationAnimation,
        enableAnimation: enableAnimation,
        isDiscrete: isDiscrete,
        labelPainter: number,
        parentBox: parentBox,
        sliderTheme: sliderTheme,
        textDirection: textDirection,
        value: value,
        textScaleFactor: textScaleFactor,
        sizeWithOverflow: sizeWithOverflow,
      );
    } finally {
      number.dispose();
    }
  }
}
