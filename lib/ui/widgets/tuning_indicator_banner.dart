// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tuner_colors.dart';
import '../../domain/instruments/instrument_icon.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../instruments/instrument_button.dart';
import '../plot/plot_window_outline.dart';

/// Top header banner displaying target note, cent deviation meter,
/// measured frequency, and dynamic tuning status cues.
class TuningIndicatorBanner extends StatelessWidget {
  const TuningIndicatorBanner({
    super.key,
    required this.targetNote,
    required this.targetFrequency,
    this.measuredFrequency,
    required this.tuningState,
    this.deviationCents = 0.0,
    this.toleranceInCents = 5,
    this.isLocked = false,
    this.onToggleLock,
    this.onSelectInstrument,
    required this.currentInstrumentName,
    this.currentInstrumentIcon = InstrumentIcon.guitar,
    this.notePrintOptions,
    this.preferFlat = false,
  });

  final MusicalNote targetNote;
  final double targetFrequency;
  final double? measuredFrequency;
  final TuningState tuningState;
  final double deviationCents;
  final int toleranceInCents;
  final bool isLocked;
  final VoidCallback? onToggleLock;
  final VoidCallback? onSelectInstrument;
  final String currentInstrumentName;
  final InstrumentIcon currentInstrumentIcon;
  final NotePrintOptions? notePrintOptions;
  final bool preferFlat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final compactHeight = MediaQuery.sizeOf(context).height < 400;
    final noteBadgeSize = compactHeight ? 60.0 : 76.0;

    final measuredFreq = measuredFrequency ?? 0.0;

    final statusColor = switch (tuningState) {
      TuningState.inTune => tunerColors.positive,
      TuningState.tooLow || TuningState.tooHigh => tunerColors.negative,
      TuningState.unknown => theme.colorScheme.outline,
    };

    final banner = Container(
      padding: EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: compactHeight ? 5.0 : 10.0,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Row: Instrument selector & Lock button
          Row(
            children: [
              // Instrument button
              Expanded(
                child: InstrumentButton(
                  icon: currentInstrumentIcon,
                  name: currentInstrumentName,
                  onClick: onSelectInstrument,
                  outline: PlotWindowOutline(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.8,
                    ),
                    cornerRadius: 16.0,
                    lineWidth: 1.0,
                  ),
                ),
              ),

              if (onToggleLock != null) ...[
                const SizedBox(width: 8.0),
                // Lock button
                IconButton.filledTonal(
                  onPressed: onToggleLock,
                  icon: Icon(
                    isLocked ? Icons.lock : Icons.lock_open,
                    size: 20.0,
                    color: isLocked
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                  tooltip: isLocked
                      ? 'Unlock auto target'
                      : 'Lock current target',
                ),
              ],
            ],
          ),

          SizedBox(height: compactHeight ? 4.0 : 10.0),

          // Main Tuning Readout Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Large Circular Note Badge
              Container(
                width: noteBadgeSize,
                height: noteBadgeSize,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: statusColor, width: 2.5),
                  boxShadow: tuningState == TuningState.inTune
                      ? [
                          BoxShadow(
                            color: statusColor.withValues(alpha: 0.3),
                            blurRadius: 10.0,
                            spreadRadius: 2.0,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      notePrintOptions?.formatNote(
                            targetNote,
                            preferFlat: preferFlat,
                          ) ??
                          targetNote.name,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 22.0,
                        color: statusColor,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: compactHeight ? 8.0 : 16.0),

              // Cent Meter & Frequency Readouts
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status Pill & Cent deviation
                    LayoutBuilder(
                      builder: (context, _) => Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: _buildStatusBadge(
                                tuningState,
                                statusColor,
                                theme,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                tuningState == TuningState.unknown
                                    ? '-- ct'
                                    : '${deviationCents >= 0 ? '+' : ''}${deviationCents.toStringAsFixed(1)} ct',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: compactHeight ? 4.0 : 8.0),

                    // Cent Deviation Meter Bar
                    _CentMeterBar(
                      deviationCents: deviationCents,
                      toleranceInCents: toleranceInCents,
                      state: tuningState,
                      statusColor: statusColor,
                    ),

                    SizedBox(height: compactHeight ? 3.0 : 6.0),

                    // Frequency Readout
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final measured = Text(
                          measuredFreq > 0.0
                              ? '${measuredFreq.toStringAsFixed(1)} Hz'
                              : '0.0 Hz',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                        final target = Text(
                          'Target: ${targetFrequency.toStringAsFixed(1)} Hz',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        );
                        if (constraints.maxWidth < 250) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              measured,
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: target,
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: measured,
                              ),
                            ),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: target,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (!compactHeight) return banner;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: banner,
    );
  }

  Widget _buildStatusBadge(TuningState state, Color color, ThemeData theme) {
    final (icon, text) = switch (state) {
      TuningState.inTune => (Icons.check_circle, 'IN TUNE'),
      TuningState.tooLow => (Icons.arrow_upward, 'TOO LOW'),
      TuningState.tooHigh => (Icons.arrow_downward, 'TOO HIGH'),
      TuningState.unknown => (Icons.mic_none, 'LISTENING...'),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16.0, color: color),
        const SizedBox(width: 4.0),
        Text(
          text,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _CentMeterBar extends StatelessWidget {
  const _CentMeterBar({
    required this.deviationCents,
    required this.toleranceInCents,
    required this.state,
    required this.statusColor,
  });

  final double deviationCents;
  final int toleranceInCents;
  final TuningState state;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);

    // Clamp deviation to [-50, +50] cents
    final clampedCents = deviationCents.clamp(-50.0, 50.0);
    // Normalized position in [0.0, 1.0]
    final progress = (clampedCents + 50.0) / 100.0;
    final halfToleranceFraction = toleranceInCents.clamp(1, 50) / 100.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final needleX = (width * progress).clamp(0.0, width);
        final centerX = width * 0.5;

        return SizedBox(
          height: 18.0,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Background Track
              Container(
                height: 6.0,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3.0),
                ),
              ),

              // 2. Tolerance Zone (-toleranceInCents to +toleranceInCents)
              Positioned(
                left: centerX - (width * halfToleranceFraction),
                width: width * (halfToleranceFraction * 2.0),
                child: Container(
                  height: 8.0,
                  decoration: BoxDecoration(
                    color: tunerColors.positive.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
              ),

              // 3. Center Zero Marker
              Positioned(
                left: centerX - 1.0,
                child: Container(
                  width: 2.0,
                  height: 12.0,
                  color: theme.colorScheme.outline,
                ),
              ),

              // 4. Moving Deviation Needle Indicator
              if (state != TuningState.unknown)
                Positioned(
                  left: (needleX - 4.0).clamp(0.0, math.max(0.0, width - 8.0)),
                  child: Container(
                    width: 8.0,
                    height: 16.0,
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(4.0),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withValues(alpha: 0.4),
                          blurRadius: 4.0,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
