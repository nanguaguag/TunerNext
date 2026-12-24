import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/tap_in.dart';

void main() {
  test('Tap-in retains valid Int thresholds and rejects invalid settings', () {
    for (final n in [1, 3, 101, 2147483647]) {
      final tap = TapIn(id: 2, autoStart: true, taps: n);
      expect(TapIn.fromJson(tap.toJson()).toJson(), tap.toJson());
    }
    for (final n in [0, -1, 2147483648]) {
      expect(() => TapIn(id: 1, taps: n), throwsFormatException);
    }
    expect(() => TapIn(id: 0), throwsFormatException);
  });

  test(
    'The auto-start count outlives the 100-sample window, excluding bounce',
    () {
      final taps = TapTempo();
      const tempo = Tempo();
      for (var i = 0; i < 110; i++) {
        expect(taps.add(i * 400000, tempo), i == 0 ? null : 400000);
        expect(taps.add(i * 400000 + 49999, tempo), isNull);
        expect(taps.total, i + 1);
      }
      expect(taps.count, 100);
      taps.reset();
      expect(taps.total, 0);
      expect(taps.add(44000000, tempo), isNull);
      expect(taps.total, 1);
      taps.add(44500000, tempo);
      taps.add(44700000, tempo);
      expect(taps.total, 1);
    },
  );
}
