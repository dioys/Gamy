import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Health sciences and biology packs (Nov 29). Every answer is worked out again here from the question's words.
const _science = ['dosage', 'ivrate', 'medconvert', 'bsa', 'solutions', 'genetics', 'hardy', 'magnification', 'serial', 'population', 'aviation', 'aeration', 'aerospace'];

List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) => [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll('−', '-').replaceAll(',', ''))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .01, .006));

// The chance a cross gives a child genotype, by listing the four boxes of each gene's Punnett square.
double _punnett(String mom, String dad, String child) {
  String sorted(String g) => (g.split('')..sort()).join(); // capital letters sort first: "aA" -> "Aa"
  var p = 1.0;
  for (var i = 0; i < child.length; i += 2) {
    var hits = 0;
    for (final a in mom.substring(i, i + 2).split('')) {
      for (final b in dad.substring(i, i + 2).split('')) {
        if (sorted('$a$b') == sorted(child.substring(i, i + 2))) hits++;
      }
    }
    p *= hits / 4;
  }
  return p;
}

void main() {
  setUp(() => store.lang = 'en');

  test('health and biology modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Dosage calculation uses desired over have. Set the drip rate with the drop factor. Find the body surface area.')),
        containsAll(['dosage', 'ivrate', 'bsa']));
    expect(topicsIn(book('Use a Punnett square. Apply Hardy-Weinberg. Find the total magnification. Population growth near carrying capacity.')),
        containsAll(['genetics', 'hardy', 'magnification', 'population']));
  });

  test('no repeats: every lesson level can make at least 200 different problems', () {
    for (final topic in _science) {
      for (final level in [1, 2, 3]) {
        final made = _items(topic, level, 300).map(problemKey).toSet();
        expect(made.length, greaterThanOrEqualTo(200), reason: '$topic level $level made only ${made.length}');
      }
    }
  });

  test('every answer is accepted and every solution is complete', () {
    for (final topic in _science) {
      for (final level in [1, 2, 3]) {
        for (final m in _items(topic, level, 10)) {
          final all = '${m['q']} ${m['answer']} ${m['why']}';
          expect(all, isNot(matches(RegExp(r'NaN|Infinity|null'))), reason: all);
          expect(checkAnswer('${m['check'] ?? 'num'}', m['answer'], m['answer']), isTrue, reason: all);
        }
      }
    }
  });

  test('dosage', () {
    for (final m in _items('dosage', 1)) {
      final q = m['q'] as String, n = _nums(q);
      expect(_num(m['answer']), _near(q.contains('syrup') ? n[0] / n[1] * n[2] : n[0] / n[1]), reason: q);
    }
    const mg = {'g': 1000.0, 'mg': 1.0, 'mcg': .001};
    for (final m in _items('dosage', 2)) {
      final q = m['q'] as String, g = RegExp(r'order is \S+ ([\d.]+) (\w+)\. You have ([\d.]+) (\w+)(?: per (\d+) mL)?').firstMatch(q)!;
      final want = double.parse(g[1]!) * mg[g[2]]!, have = double.parse(g[3]!) * mg[g[4]]!;
      expect(_num(m['answer']), _near(want / have * (g[5] == null ? 1 : double.parse(g[5]!))), reason: q);
    }
    for (final m in _items('dosage', 3)) {
      final q = m['q'] as String, g = RegExp(r'weighs (\d+) (lb|kg)\. The order is \S+ (\d+) mg/kg/day, divided every (\d+) hours\. The suspension has (\d+) mg').firstMatch(q)!;
      final kg = double.parse(g[1]!) / (g[2] == 'lb' ? 2.2 : 1), perDose = kg * double.parse(g[3]!) / (24 / double.parse(g[4]!));
      expect(_num(m['answer']), _near(perDose / double.parse(g[5]!) * 5), reason: q);
    }
  });

  test('IV rates and body surface area', () {
    for (final m in _items('ivrate', 1)) {
      final q = m['q'] as String, n = _nums(q);
      // Rounded to 1 decimal place, so up to 0.05 off (Nov 29: 50 mL over 22 hours is 2.27, answer 2.3).
      final want = q.contains('minutes') ? n[0] / n[1] * 60 : n[0] / n[1];
      expect(_num(m['answer']), closeTo(want, max(want * .01, .051)), reason: q);
    }
    for (final m in _items('ivrate', 2)) {
      final q = m['q'] as String, n = _nums(q), minutes = q.contains('hours') ? n[1] * 60 : n[1];
      expect(_num(m['answer']), (n[0] * n[2] / minutes).roundToDouble(), reason: q);
    }
    for (final m in _items('bsa', 1)) {
      final n = _nums(m['q']);
      expect(_num(m['answer']), _near(sqrt(n[0] * n[1] / 3600)), reason: m['q']);
    }
  });

  test('solutions', () {
    for (final m in _items('solutions', 2)) {
      final q = m['q'] as String, n = _nums(q), v1 = n[2] * n[1] / n[0]; // C1, V2, C2
      expect(_num(m['answer']), _near(q.contains('water') ? n[1] - v1 : v1), reason: q);
    }
  });

  test('genetics, by listing the Punnett squares', () {
    for (final m in _items('genetics', 1, 40)) {
      final q = m['q'] as String, g = RegExp(r'A ([A-Za-z]{2}) × ([A-Za-z]{2}) cross .* child is (.+)\?').firstMatch(q)!;
      final asked = g[3]!;
      final p = asked.contains('_')
          ? 1 - _punnett(g[1]!, g[2]!, g[1]![0].toLowerCase() * 2)
          : _punnett(g[1]!, g[2]!, asked);
      expect(_num(m['answer']), closeTo(p, 1e-9), reason: q);
    }
    for (final level in [2, 3]) {
      for (final m in _items('genetics', level, 40)) {
        final q = m['q'] as String, g = RegExp(r'([A-Za-z]{4,6}) × ([A-Za-z]{4,6}) .*?probability of a(?:n)? ([A-Za-z]{4,6})').firstMatch(q);
        if (g == null) continue; // the "k of n children" kind
        expect(_num(m['answer']), closeTo(_punnett(g[1]!, g[2]!, g[3]!), 1e-9), reason: q);
      }
    }
  });

  test('Hardy-Weinberg', () {
    // "16% show…" or "1 in 2500 people show…"
    double recessiveShare(String q) => q.contains('1 in ') ? 1 / _nums(q.substring(q.indexOf('1 in ')))[1] : _nums(q).first / 100;
    for (final m in _items('hardy', 1)) {
      final q = m['q'] as String, qq = sqrt(recessiveShare(q));
      expect(_num(m['answer']), _near(q.contains('(q)') ? qq : 1 - qq), reason: q);
    }
    for (final m in _items('hardy', 2)) {
      final q = m['q'] as String, qq = sqrt(recessiveShare(q)), p = 1 - qq;
      expect(_num(m['answer']), _near(q.contains('2pq') ? 2 * p * qq : p * p), reason: q);
    }
  });

  test('aviation, aeration and aerodynamics', () {
    expect(topicsIn(List.filled(20, 'Find the groundspeed in knots. Aeration adds dissolved oxygen. Lift coefficient and airfoils.').join('\n')),
        containsAll(['aviation', 'aeration', 'aerospace']));
    for (final m in _items('aviation', 2, 40)) {
      final q = m['q'] as String;
      if (!q.contains('component')) continue;
      final n = _nums(q), a = n[1] * pi / 180;
      // Rounded to 1 decimal place, so up to 0.05 off (Nov 29: 10 knots at 84° is 1.045, answer 1.0).
      final want = q.contains('crosswind') ? n[0] * sin(a) : n[0] * cos(a);
      expect(_num(m['answer']), closeTo(want, max(want.abs() * .01, .051)), reason: q);
    }
    for (final m in _items('aeration', 1, 40)) {
      final q = m['q'] as String;
      if (!q.contains('detention')) continue;
      final n = _nums(q); // L, W, D, flow
      expect(_num(m['answer']), _near(n[0] * n[1] * n[2] / n[3] * 24), reason: q);
    }
    for (final m in _items('aerospace', 1, 40)) {
      final q = m['q'] as String;
      if (!q.contains('dynamic pressure')) continue;
      final v = _nums(q)[1]; // 1.225 comes first
      expect(_num(m['answer']), _near(.5 * 1.225 * v * v), reason: q);
    }
    for (final m in _items('aerospace', 3, 40)) {
      final q = m['q'] as String;
      if (!q.contains('thrust')) continue;
      final n = _nums(q); // flow, in, out
      expect(_num(m['answer']), n[0] * (n[2] - n[1]), reason: q);
    }
  });

  test('magnification, dilutions and population', () {
    for (final m in _items('magnification', 1)) {
      final q = m['q'] as String, n = _nums(q);
      if (q.contains('total magnification?')) expect(_num(m['answer']), n[0] * n[1], reason: q);
      if (q.contains('What objective')) expect(_num(m['answer']), n[0] / n[1], reason: q);
      if (q.contains('real length')) expect(_num(m['answer']), _near(n[0] / n[1] * 1000), reason: q);
    }
    for (final m in _items('serial', 1)) {
      final n = _nums(m['q']);
      expect(_num(m['answer']), _near((n[0] + n[1]) / n[0]), reason: m['q']);
    }
    for (final m in _items('population', 1)) {
      final q = m['q'] as String, n = _nums(q);
      expect(_num(m['answer']), _near(q.contains('per capita') ? (n[1] - n[2]) / n[0] : n[0] - n[1] + n[2] - n[3]), reason: q);
    }
  });
}
