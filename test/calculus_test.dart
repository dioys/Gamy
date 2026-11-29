import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Calculus and linear algebra packs (Nov 29). Answers are checked a different way from how the app makes them:
// derivatives and integrals with small steps on a calculator, matrices by multiplying back.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double Function(double) _f(String math) {
  final e = readExpression(math)!;
  return (x) => e.calc({for (final n in e.names) n: x});
}

double _num(Object? s) => numberOf('$s')!;
Matcher _near(double v) => closeTo(v, max(v.abs() * 1e-4, 1e-4));
String _strip(String s) => s.replaceFirst(RegExp(r'\s*\+\s*C\s*$'), '');

// "[[1, −2], [3, 4]]" -> [[1, -2], [3, 4]] (fractions allowed)
List<List<double>> _matrix(String s) => [
      for (final r in RegExp(r'\[([^\[\]]+)\]').allMatches(s)) [for (final v in r[1]!.split(',')) numberOf(v.trim())!]
    ];
List<List<double>> _times(List<List<double>> a, List<List<double>> b) => [
      for (final row in a) [for (var j = 0; j < b[0].length; j++) [for (var k = 0; k < b.length; k++) row[k] * b[k][j]].reduce((x, y) => x + y)]
    ];

void main() {
  setUp(() => store.lang = 'en');

  test('antiderivatives count up to a constant, with or without + C', () {
    expect(checkAnswer('plusc', 'x^3/3 + C', '(1/3)x³ + C'), isTrue);
    expect(checkAnswer('plusc', 'x^3/3 + 7 + C', '(1/3)x³ + C'), isTrue);
    expect(checkAnswer('plusc', 'x^3/3', '(1/3)x³ + C'), isTrue);
    expect(checkAnswer('plusc', 'x^3 + C', '(1/3)x³ + C'), isFalse);
    expect(checkAnswer('plusc', '-cos(2x)/2 + C', '(−1/2) cos(2x) + C'), isTrue);
    expect(checkAnswer('expr', '6x*cos(3x^2+1)', '6x cos(3x² + 1)'), isTrue);
    expect(checkAnswer('pair', '[[1, -1/2], [0, 1/4]]', '[[1, −1/2], [0, 1/4]]'), isTrue);
    expect(checkAnswer('pair', '[[1, 0], [-1/2, 1/4]]', '[[1, −1/2], [0, 1/4]]'), isFalse, reason: 'row by row');
  });

  test('calculus and linear algebra modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Use the chain rule to find the derivative. Then find the definite integral by the fundamental theorem of calculus.')),
        containsAll(['derivatives', 'definite']));
    expect(topicsIn(book('Find the determinant, the inverse of the matrix and its eigenvalues.')),
        containsAll(['determinants', 'matinverse', 'eigen']));
  });

  test('derivatives match a small-step slope', () {
    for (final level in [1, 2, 3]) {
      for (final m in _items('derivatives', level)) {
        if (m['check'] != 'expr') continue;
        final f = _f(RegExp(r'f\(x\) = (.+)\.$').firstMatch(m['q'])![1]!), d = _f(m['answer']);
        for (final x in [-0.7, 0.3, 1.1]) {
          expect(d(x), _near((f(x + 1e-6) - f(x - 1e-6)) / 2e-6), reason: '${m['q']} -> ${m['answer']}');
        }
      }
    }
  });

  test('antiderivatives give back the function', () {
    for (final level in [1, 2, 3]) {
      for (final m in _items('integrals', level)) {
        final f = _f(RegExp(r'∫ (.+) dx').firstMatch(m['q'])![1]!), big = _f(_strip(m['answer']));
        for (final x in [-0.4, 0.2, 0.9]) {
          expect((big(x + 1e-6) - big(x - 1e-6)) / 2e-6, _near(f(x)), reason: '${m['q']} -> ${m['answer']}');
        }
      }
    }
  });

  test('definite integrals match adding up thin strips', () {
    for (final m in _items('definite', 1)) {
      final g = RegExp(r'from (-?\d+) to (-?\d+) of \((.+)\) dx').firstMatch(m['q'])!;
      final a = double.parse(g[1]!), b = double.parse(g[2]!), f = _f(g[3]!), h = (b - a) / 1000;
      var s = f(a) + f(b); // Simpson's rule
      for (var i = 1; i < 1000; i++) {
        s += (i.isOdd ? 4 : 2) * f(a + i * h);
      }
      expect(_num(m['answer']), _near(s * h / 3), reason: m['q']);
    }
  });

  test('limits match the value close by', () {
    for (final m in _items('limits', 2)) {
      final q = m['q'] as String, g = RegExp(r'x → (\S+)\) (.+)\.$').firstMatch(q)!, f = _f(g[2]!);
      final near = g[1] == '∞' ? 1e6 : numberOf(g[1]!)! + 1e-7;
      expect(_num(m['answer']), closeTo(f(near), 1e-3), reason: q);
    }
  });

  test('matrices: inverses multiply back to I, determinants and eigenvalues agree', () {
    for (final level in [1, 2]) {
      for (final m in _items('matinverse', level)) {
        final a = _matrix((m['q'] as String).split('. ').first), inv = _matrix(m['answer']), i = _times(a, inv);
        expect(i[0][0], closeTo(1, 1e-9), reason: m['q']);
        expect(i[0][1], closeTo(0, 1e-9), reason: m['q']);
        expect(i[1][0], closeTo(0, 1e-9), reason: m['q']);
        expect(i[1][1], closeTo(1, 1e-9), reason: m['q']);
      }
    }
    for (final m in _items('determinants', 2)) {
      final a = _matrix(m['q']); // rule of Sarrus
      final d = a[0][0] * a[1][1] * a[2][2] + a[0][1] * a[1][2] * a[2][0] + a[0][2] * a[1][0] * a[2][1] -
          a[0][2] * a[1][1] * a[2][0] - a[0][0] * a[1][2] * a[2][1] - a[0][1] * a[1][0] * a[2][2];
      expect(_num(m['answer']), d, reason: m['q']);
    }
    for (final m in _items('eigen', 2)) {
      final a = _matrix(m['q']), l = [for (final v in (m['answer'] as String).split(',')) numberOf(v.trim())!];
      expect(l[0] + l[1], a[0][0] + a[1][1], reason: 'trace: ${m['q']}');
      expect(l[0] * l[1], a[0][0] * a[1][1] - a[0][1] * a[1][0], reason: 'det: ${m['q']}');
    }
    for (final m in _items('matrices', 2)) {
      final g = RegExp(r'A = (\[\[.*?\]\]), B = (\[\[.*?\]\])').firstMatch(m['q'])!;
      expect(_matrix(m['answer']), _times(_matrix(g[1]!), _matrix(g[2]!)), reason: m['q']);
    }
  });
}
