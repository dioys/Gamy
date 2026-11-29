import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Civil engineering and architecture packs (Nov 29). Answers are worked out again here from the question's words,
// a different way where there is one (trapezoids for lot areas, angles for rafters).
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) => [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll('−', '-'))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .01, .006));

void main() {
  setUp(() => store.lang = 'en');

  test('civil and architecture modules get their lessons; a bacterial strain is not strength of materials', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Draw the shear and bending moment diagram of the simply supported beam. Find the void ratio. Record the backsight.')),
        containsAll(['beams', 'soil', 'surveying']));
    expect(topicsIn(book('Use the floor area ratio and lot coverage. Size each riser and tread. Find the roof pitch.')),
        containsAll(['floorarea', 'stairs', 'roofs']));
    expect(topicsIn(book('Each bacterial strain was grown on agar.')), isNot(contains('stress')));
  });

  test('statics: reactions by moments about the left support', () {
    for (final m in _items('statics', 1)) {
      final q = m['q'] as String, n = _nums(q); // span, load, distance
      final right = n[1] * n[2] / n[0];
      expect(_num(m['answer']), _near(q.contains('left support, in') ? n[1] - right : right), reason: q);
    }
  });

  test('surveying: lot areas by trapezoids, elevations by HI', () {
    for (final m in _items('surveying', 3)) {
      final p = [for (final g in RegExp(r'\((-?\d+), (-?\d+)\)').allMatches(m['q'])) (double.parse(g[1]!), double.parse(g[2]!))];
      var s = 0.0;
      for (var i = 0; i < p.length; i++) {
        final a = p[i], b = p[(i + 1) % p.length];
        s += (b.$1 - a.$1) * (b.$2 + a.$2);
      }
      expect(_num(m['answer']), closeTo(s.abs() / 2, .06), reason: m['q']);
    }
    for (final m in _items('surveying', 1)) {
      final n = _nums(m['q']);
      expect(_num(m['answer']), closeTo(n[0] + n[1] - n[2], .006), reason: m['q']);
    }
  });

  test("hydraulics: Manning's formula", () {
    for (final m in _items('hydraulics', 3)) {
      final n = _nums(m['q']); // b, y, n, S
      final r = n[0] * n[1] / (n[0] + 2 * n[1]);
      expect(_num(m['answer']), _near(n[0] * n[1] * pow(r, 2 / 3) * sqrt(n[3]) / n[2]), reason: m['q']);
    }
  });

  test('estimates: enough cement bags, and never a whole bag too many', () {
    for (final m in _items('estimates', 2, 40)) {
      final q = m['q'] as String;
      if (!q.contains('bags of cement')) continue;
      final n = _nums(q.replaceFirst('40-kg', '')), need = _num(m['answer']), want = n[0] * n.last;
      expect(need, greaterThanOrEqualTo(want - 1e-9), reason: q);
      expect(need - want, lessThan(1), reason: q);
    }
  });

  test('architecture: scale, stairs and rafters', () {
    for (final m in _items('scale', 1)) {
      final n = _nums(m['q']); // 1, scale, cm
      expect(_num(m['answer']), _near(n[2] * n[1] / 100), reason: m['q']);
    }
    for (final m in _items('stairs', 1)) {
      final n = _nums(m['q']), risers = _num(m['answer']); // height, max riser
      expect(risers * n[1], greaterThanOrEqualTo(n[0]), reason: m['q']);
      expect((risers - 1) * n[1], lessThan(n[0]), reason: m['q']);
    }
    for (final m in _items('roofs', 2)) {
      final n = _nums((m['q'] as String).split(' Find').first); // span, rise, 12, (overhang)
      final angle = atan(n[1] / 12), over = n.length > 3 ? n[3] : 0;
      expect(_num(m['answer']), _near((n[0] / 2 + over) / cos(angle)), reason: m['q']);
    }
  });
}
