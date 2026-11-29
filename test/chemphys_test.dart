import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Chemistry and physics packs (Nov 29). Every answer is worked out again here from the question's own words,
// with this file's own periodic table.
const _lessons = ['sigfigs', 'moles', 'composition', 'stoich', 'gaslaws', 'molarity', 'ph', 'kinematics', 'projectile',
  'newton', 'energy', 'momentum', 'circuits'];
const _table = {
  'H': 1.008, 'C': 12.011, 'N': 14.007, 'O': 15.999, 'Na': 22.990, 'Mg': 24.305, 'Al': 26.982, 'P': 30.974,
  'S': 32.06, 'Cl': 35.45, 'K': 39.098, 'Ca': 40.078, 'Mn': 54.938, 'Fe': 55.845, 'Cu': 63.546, 'Zn': 65.38,
};

List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) => [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll('−', '-'))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .01, .006));
String _plain(String f) => f.replaceAllMapped(RegExp('[₀-₉]'), (m) => '${m[0]!.codeUnitAt(0) - 0x2080}');
Map<String, int> _count(String f) {
  final out = <String, int>{};
  for (final m in RegExp(r'([A-Z][a-z]?)(\d*)').allMatches(_plain(f))) {
    out[m[1]!] = (out[m[1]!] ?? 0) + (m[2]!.isEmpty ? 1 : int.parse(m[2]!));
  }
  return out;
}

double _mass(String f) => _count(f).entries.fold(0.0, (s, e) => s + _table[e.key]! * e.value);

// Significant figures by the textbook rules, written out separately from the app.
int _sig(String n) {
  final hasPoint = n.contains('.');
  var d = n.replaceAll('.', '').replaceFirst(RegExp(r'^0+'), '');
  if (!hasPoint) d = d.replaceFirst(RegExp(r'0+$'), '');
  return d.length;
}

void main() {
  setUp(() => store.lang = 'en');

  test('answers typed the computer way and chemical formulas in any order', () {
    expect(numberOk('3.01e23', '3.01 × 10^23'), isTrue);
    expect(numberOk('3.2E-5', '3.2 × 10^(−5)'), isTrue);
    expect(formulaOk('C2H6O', 'C₂H₆O'), isTrue);
    expect(formulaOk('h6c2o', 'C₂H₆O'), isFalse, reason: 'element symbols need their capitals');
    expect(formulaOk('H6C2O', 'C₂H₆O'), isTrue);
    expect(formulaOk('CH3O', 'C₂H₆O'), isFalse);
    expect(checkAnswer('exact', '2.00', '2.00'), isTrue);
    expect(checkAnswer('exact', '2.004', '2.00'), isFalse, reason: 'rounding questions want the rounded number');
  });

  test('chemistry and physics modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Find the molar mass. Use the ideal gas law and the limiting reactant. What is the pH?')),
        containsAll(['moles', 'gaslaws', 'stoich', 'ph']));
    expect(topicsIn(book('A projectile is launched. Apply Newton\'s second law with friction. Use Ohm\'s law.')),
        containsAll(['projectile', 'newton', 'circuits']));
  });

  test('no repeats, and every answer is accepted', () {
    for (final topic in _lessons) {
      for (final level in [1, 2, 3]) {
        final made = _items(topic, level, 300);
        expect(made.map(problemKey).toSet().length, greaterThanOrEqualTo(200), reason: '$topic level $level');
        for (final m in made.take(10)) {
          final all = '${m['q']} ${m['answer']} ${m['why']}';
          expect(all, isNot(matches(RegExp(r'NaN|Infinity|null'))), reason: all);
          expect(checkAnswer('${m['check'] ?? 'num'}', m['answer'], m['answer']), isTrue, reason: all);
        }
      }
    }
  });

  test('significant figures', () {
    for (final m in _items('sigfigs', 1)) {
      final n = RegExp(r'in ([\d.]+)\?').firstMatch(m['q'])![1]!;
      expect(_num(m['answer']), _sig(n), reason: n);
    }
    for (final m in _items('sigfigs', 2)) {
      final n = _nums(m['q']), v = n[0], keep = n[1].toInt(), d = keep - 1 - (log(v) / ln10).floor();
      expect(_num(m['answer']), closeTo((v * pow(10, d)).round() / pow(10, d), 1e-9), reason: m['q']);
    }
  });

  test('moles, percent composition and empirical formulas', () {
    for (final m in _items('moles', 1)) {
      final q = m['q'] as String, f = RegExp(r'of ([A-Za-z₀-₉]+)[,?]').firstMatch(q)![1]!, n = _nums(q);
      expect(_num(m['answer']), _near(q.startsWith('How many moles') ? n[0] / _mass(f) : n[0] * _mass(f)), reason: q);
    }
    // Nov 30: 10^24 overflowed and 188 g of KNO₃ came out as "558846.12 × 10^24".
    for (final m in _items('moles', 2)) {
      final q = m['q'] as String;
      if (!q.contains('molecules')) continue;
      final g = RegExp(r'in ([\d.]+) g of ([A-Za-z₀-₉]+)\?').firstMatch(q)!;
      expect(_num(m['answer']), _near(double.parse(g[1]!) / _mass(g[2]!) * 6.022e23), reason: '$q -> ${m['answer']}');
      expect(m['answer'], matches(RegExp(r'^\d(?:\.\d+)? × 10\^\d+$')), reason: 'one digit before the point');
    }
    for (final m in _items('composition', 1)) {
      final g = RegExp(r'of (\w+) in ([A-Za-z₀-₉]+)\?').firstMatch(m['q'])!;
      expect(_num(m['answer']), _near(_table[g[1]]! * _count(g[2]!)[g[1]]! / _mass(g[2]!) * 100), reason: m['q']);
    }
    for (final m in _items('composition', 3)) {
      final q = m['q'] as String;
      // The answer's own percents match the question's.
      final pct = {for (final g in RegExp(r'([\d.]+)% ([A-Z][a-z]?)').allMatches(q)) g[2]!: double.parse(g[1]!)};
      final f = m['answer'] as String;
      for (final e in pct.entries) {
        expect(_table[e.key]! * _count(f)[e.key]! / _mass(f) * 100, closeTo(e.value, .01), reason: '$q -> $f');
      }
      if (q.contains('molar mass')) expect(_mass(f), closeTo(_nums(q.substring(q.indexOf('molar mass'))).first, .05), reason: q);
    }
  });

  test('stoichiometry: the mole ratio comes from the written equation', () {
    for (final m in _items('stoich', 1)) {
      final q = m['q'] as String, eq = q.substring(0, q.indexOf('. '));
      final coef = {
        for (final t in eq.split(RegExp(r' \+ | → ')))
          _plain(RegExp(r'^\d*(.+)$').firstMatch(t)![1]!): int.tryParse(RegExp(r'^(\d*)').firstMatch(t)![1]!) ?? 1
      };
      final g = RegExp(r'moles of ([A-Za-z₀-₉]+) come from ([\d.]+) mol of ([A-Za-z₀-₉]+)\?').firstMatch(q)!;
      expect(_num(m['answer']), _near(double.parse(g[2]!) * coef[_plain(g[1]!)]! / coef[_plain(g[3]!)]!), reason: q);
    }
  });

  test('gas laws, molarity and pH', () {
    for (final m in _items('gaslaws', 1, 40)) {
      final q = m['q'] as String, n = _nums(q);
      if (q.contains('same temperature')) expect(_num(m['answer']), _near(n[1] * n[0] / n[2]), reason: q);
      if (q.contains('same pressure')) expect(_num(m['answer']), _near(n[0] * (n[2] + 273.15) / (n[1] + 273.15)), reason: q);
    }
    for (final m in _items('molarity', 1)) {
      final n = _nums(m['q']);
      expect(_num(m['answer']), _near(n[0] / (n[1] / 1000)), reason: m['q']);
    }
    for (final m in _items('ph', 1, 40)) {
      final q = m['q'] as String;
      if (!q.startsWith('[H⁺]')) continue;
      final n = _nums(q); // mantissa, 10, exponent (negative)
      expect(_num(m['answer']), _near(-log(n[0] * pow(10, n[2])) / ln10), reason: q);
    }
  });

  test('physics', () {
    for (final m in _items('kinematics', 1, 40)) {
      final q = m['q'] as String, n = _nums(q);
      if (q.contains('final speed')) expect(_num(m['answer']), n[0] + n[1] * n[2], reason: q);
    }
    for (final m in _items('projectile', 2, 40)) {
      final q = m['q'] as String, n = _nums(q), v = n[0], a = n[1] * pi / 180;
      if (q.contains('range')) expect(_num(m['answer']), _near(v * v * sin(2 * a) / 9.8), reason: q);
      if (q.contains('time of flight')) expect(_num(m['answer']), _near(2 * v * sin(a) / 9.8), reason: q);
    }
    for (final m in _items('newton', 2)) {
      final n = _nums(m['q']); // mass, push, mu
      expect(_num(m['answer']), _near((n[1] - n[2] * n[0] * 9.8) / n[0]), reason: m['q']);
    }
    for (final m in _items('momentum', 2)) {
      final n = _nums(m['q']); // m1, u1, m2, u2
      expect(_num(m['answer']), _near((n[0] * n[1] + n[2] * n[3]) / (n[0] + n[2])), reason: m['q']);
    }
    for (final m in _items('circuits', 2)) {
      final q = m['q'] as String, r = _nums(q.substring(0, q.indexOf(' in ')));
      final want = q.contains('series') ? r.reduce((a, b) => a + b) : 1 / r.map((x) => 1 / x).reduce((a, b) => a + b);
      expect(_num(m['answer']), _near(want), reason: q);
    }
  });
}
