import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Numerical methods part IV (Nov 29): Newton-Raphson, secant, interpolation, trapezoidal and Simpson's rule.
// Roots are checked by the sign change around the answer; interpolation with Neville's method, not Lagrange.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
double Function(double) _f(String math) {
  final e = readExpression(math)!;
  return (x) => e.calc({for (final n in e.names) n: x});
}

// "f(−1) = 3, f(2) = 5/2" -> ([-1, 2], [3, 2.5])
(List<double>, List<double>) _table(String q) {
  final xs = <double>[], ys = <double>[];
  for (final m in RegExp(r'f\(([^)]+)\) = ([^,.]+(?:\.\d+)?|[−-]?\d+/\d+)').allMatches(q.split('. ').first)) {
    xs.add(numberOf(m[1]!)!);
    ys.add(numberOf(m[2]!.trim())!);
  }
  return (xs, ys);
}

double _neville(List<double> xs, List<double> ys, double x) {
  final p = [...ys];
  for (var k = 1; k < xs.length; k++) {
    for (var i = 0; i < xs.length - k; i++) {
      p[i] = ((x - xs[i + k]) * p[i] + (xs[i] - x) * p[i + 1]) / (xs[i] - xs[i + k]);
    }
  }
  return p[0];
}

double _strips(bool simpson, double Function(double) f, double a, double b, int n) {
  final h = (b - a) / n;
  var s = 0.0;
  for (var i = 0; i <= n; i++) {
    final w = i == 0 || i == n ? 1 : (simpson ? (i.isOdd ? 4 : 2) : 2);
    s += w * f(a + i * h);
  }
  return s * h / (simpson ? 3 : 2);
}

void main() {
  setUp(() => store.lang = 'en');

  test('a numerical methods module gets only the numerical packs', () {
    final text = '${List.filled(20, 'Use the bisection method. Then use the Newton-Raphson method.').join('\n')}\n'
        '${List.filled(20, 'Find the slope. Use the trapezoidal rule.').join('\n')}';
    expect(topicsIn(text), ['newtonraphson', 'numint']);
    final items = packItems(text, topicsIn(text), 2, 10);
    expect(items, hasLength(10));
    expect(items.map((m) => m['part']), contains('Newton-Raphson method'));
  });

  test('roots: the function changes sign around the answer', () {
    for (final topic in ['newtonraphson', 'secant']) {
      for (final m in _items(topic, 3)) {
        final f = _f(RegExp(r'f\(x\) = (.+?), (?:starting|with)').firstMatch(m['q'])![1]!), x = _num(m['answer']);
        expect(f(x - 1e-4) * f(x + 1e-4), lessThanOrEqualTo(0), reason: '${m['q']} -> ${m['answer']}');
      }
    }
    for (final m in _items('newtonraphson', 2)) {
      final g = RegExp(r'([√∛])(\d+)').firstMatch(m['q'])!, n = double.parse(g[2]!);
      expect(_num(m['answer']), closeTo(pow(n, g[1] == '∛' ? 1 / 3 : .5), 6e-5), reason: m['q']);
    }
    for (final m in _items('secant', 2)) {
      final n = double.parse(RegExp(r'√(\d+)').firstMatch(m['q'])![1]!);
      expect(_num(m['answer']), closeTo(sqrt(n), 6e-5), reason: m['q']);
    }
  });

  test('interpolation agrees with Neville\'s method', () {
    for (final level in [1, 2, 3]) {
      for (final m in _items('interpolation', level)) {
        final q = m['q'] as String;
        if (q.contains('divided difference')) continue;
        final (xs, ys) = _table(q);
        final at = numberOf(RegExp(r'estimate f\(([^)]+)\)', caseSensitive: false).firstMatch(q)![1]!)!;
        expect(_num(m['answer']), closeTo(_neville(xs, ys, at), 6e-5), reason: q);
      }
    }
  });

  test('trapezoidal and Simpson\'s rule, added up again here', () {
    for (final level in [1, 3]) {
      for (final m in _items('numint', level)) {
        final q = m['q'] as String;
        final g = RegExp(r'from (-?\d+) to (-?\d+) of (.+) dx with (.+), n = (\d+)').firstMatch(q)!;
        final body = g[3]!.startsWith('(') && g[3]!.endsWith(')') ? g[3]!.substring(1, g[3]!.length - 1) : g[3]!;
        final v = _strips(g[4]!.contains('Simpson'), _f(body), double.parse(g[1]!), double.parse(g[2]!), int.parse(g[5]!));
        expect(_num(m['answer']), closeTo(v, 6e-5), reason: q);
      }
    }
  });
}
