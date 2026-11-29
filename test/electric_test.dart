import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Circuits and electronics (Nov 30). Mesh currents by Cramer's rule, capacitor voltages by stepping through time in
// tiny slices, and power factor correction from the power triangle's sides.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) =>
    [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll(',', '').replaceAll('−', '-'))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .002, .006));

void main() {
  setUp(() => store.lang = 'en');

  test('circuits modules get their lessons; a transformer model in an AI module does not', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Apply KVL and KCL. Find the impedance and the power factor. Find the RC time constant. Use the turns ratio.')),
        containsAll(['kirchhoff', 'impedance', 'powerfactor', 'timeconstant', 'transformer']));
    expect(topicsIn(book('The transformer model reads the whole sentence at once.')), isNot(contains('transformer')));
  });

  test("mesh currents by Cramer's rule", () {
    for (final m in _items('kirchhoff', 3)) {
      final n = _nums(m['q']); // R3, R1, V1, R2, V2
      final r3 = n[0], r1 = n[1], v1 = n[2], r2 = n[3], v2 = n[4];
      final det = (r1 + r3) * (r2 + r3) - r3 * r3;
      final i1 = (v1 * (r2 + r3) + r3 * v2) / det, i2 = ((r1 + r3) * v2 + r3 * v1) / det;
      expect(_num(m['answer']), closeTo((m['q'] as String).contains('left mesh current') ? i1 : i2, 1e-9), reason: m['q']);
    }
  });

  test('reactance and transformers from the question numbers', () {
    for (final m in _items('impedance', 1)) {
      final q = m['q'] as String, n = _nums(q); // size, f
      final x = q.contains('inductor') ? 2 * pi * n[1] * n[0] / 1000 : 1 / (2 * pi * n[1] * n[0] / 1e6);
      expect(_num(m['answer']), _near(x), reason: q);
    }
    for (final m in _items('transformer', 1)) {
      final n = _nums(m['q']); // N1, N2, V1
      expect(_num(m['answer']), _near(n[2] * n[1] / n[0]), reason: m['q']);
    }
  });

  test('a capacitor stepped through time in tiny slices', () {
    for (final m in _items('timeconstant', 2)) {
      final q = m['q'] as String, charging = q.contains('charges from 0 V');
      final n = _nums(q); // charging: 0, R, V0, C, t (ms); discharging: V0, R, C, t (ms)
      final r = n[1], v0 = charging ? n[2] : n[0], c = (charging ? n[3] : n[2]) / 1e6, t = (charging ? n[4] : n[3]) / 1000;
      final tau = r * c;
      var v = charging ? 0.0 : v0;
      const steps = 20000;
      final dt = t / steps;
      for (var k = 0; k < steps; k++) {
        final mid = v + (charging ? v0 - v : -v) / tau * dt / 2; // midpoint step
        v += (charging ? v0 - mid : -mid) / tau * dt;
      }
      expect(r, greaterThan(0));
      expect(_num(m['answer']), closeTo(v, max(v.abs() * .001, .001)), reason: q);
    }
  });

  test('power factor correction from the power triangle', () {
    for (final m in _items('powerfactor', 3)) {
      final n = _nums(m['q']); // kW, pf1, pf2
      double q(double pf) => n[0] * sqrt(1 / (pf * pf) - 1);
      expect(_num(m['answer']), _near(q(n[1]) - q(n[2])), reason: m['q']);
    }
  });
}
