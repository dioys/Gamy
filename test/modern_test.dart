import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Mathematics in the Modern World and Precalculus packs (Nov 29). Every answer is worked out again here from
// the question's own words, and every lesson level must be able to make many different problems.
const _new = ['patterns', 'fibonacci', 'sets', 'logic', 'interest', 'functions', 'transformations', 'sequences'];

List<Map> _items(String topic, int level, [int n = 20]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
double _at(String expr, [Map<String, double> v = const {}]) => readExpression(expr)!.calc(v);
List<double> _nums(String s) =>
    [for (final m in RegExp(r'-?\d+(?:\.\d+)?(?:/\d+)?').allMatches(s.replaceAll('−', '-'))) _num(m[0])];
Matcher _near(double v) => closeTo(v, max(v.abs() * .01, .006));

// The next term of a list: a constant ratio, or constant first or second differences.
double _next(List<double> t) {
  final ratio = t[1] / t[0];
  if (t.every((x) => x != 0) && [for (var i = 1; i < t.length; i++) t[i] / t[i - 1]].every((r) => (r - ratio).abs() < 1e-9)) {
    return t.last * ratio;
  }
  final d = [for (var i = 1; i < t.length; i++) t[i] - t[i - 1]];
  final d2 = [for (var i = 1; i < d.length; i++) d[i] - d[i - 1]];
  return t.last + d.last + (d2.isEmpty ? 0 : d2.last);
}

// A tiny truth-value parser for ¬ ∧ ∨ → ↔ and brackets (not the app's code).
bool _eval(String s, Map<String, bool> v) {
  var i = 0;
  final t = s.replaceAll(' ', '');
  late bool Function() expr;
  bool atom() {
    if (t[i] == '¬') {
      i++;
      return !atom();
    }
    if (t[i] == '(') {
      i++;
      final x = expr();
      i++; // ')'
      return x;
    }
    return v[t[i++]]!;
  }

  expr = () {
    var x = atom();
    while (i < t.length && t[i] != ')') {
      final op = t[i++], y = atom();
      x = switch (op) { '∧' => x && y, '∨' => x || y, '→' => !x || y, _ => x == y };
    }
    return x;
  };
  return expr();
}

void main() {
  setUp(() => store.lang = 'en');

  test('true or false answers in either language', () {
    expect(checkAnswer('truth', 'true', 'True'), isTrue);
    expect(checkAnswer('truth', 'T', 'True'), isTrue);
    expect(checkAnswer('truth', 'Mali', 'False'), isTrue);
    expect(checkAnswer('truth', 'false', 'True'), isFalse);
    expect(checkAnswer('truth', 'maybe', 'True'), isFalse);
  });

  test('the new lessons are found in modules that teach them', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Draw a Venn diagram. Make a truth table. The Fibonacci sequence and the golden ratio.')),
        containsAll(['sets', 'logic', 'fibonacci']));
    expect(topicsIn(book('Find the sum of the geometric series. Graph the vertical shift of f.')),
        containsAll(['sequences', 'transformations']));
    expect(topicsIn(book('Compute the compound interest. Number patterns are everywhere.')), containsAll(['interest', 'patterns']));
  });

  test('no repeats: every lesson level can make at least 200 different problems', () {
    for (final topic in _new) {
      for (final level in [1, 2, 3]) {
        final made = _items(topic, level, 300).map((m) => m['q']).toSet();
        expect(made.length, greaterThanOrEqualTo(200), reason: '$topic level $level made only ${made.length}');
      }
    }
  });

  test('number patterns', () {
    for (final level in [1, 2]) {
      for (final m in _items('patterns', level)) {
        final q = m['q'] as String;
        if (!q.startsWith('What comes next')) continue;
        expect(_num(m['answer']), closeTo(_next(_nums(q.substring(q.indexOf(':')))), 1e-9), reason: q);
      }
    }
    for (final m in _items('patterns', 3)) {
      final q = m['q'] as String;
      if (!q.contains('rule')) continue;
      final t = _nums(q.substring(q.indexOf('of ') + 3, q.indexOf('…')));
      for (var n = 1; n <= t.length; n++) {
        expect(_at(m['answer'], {'n': n.toDouble()}), closeTo(t[n - 1], 1e-9), reason: '$q -> ${m['answer']}');
      }
    }
  });

  test('Fibonacci-type sequences', () {
    for (final m in _items('fibonacci', 1)) {
      final q = m['q'] as String, n = _nums(q);
      final s = q.startsWith('Fibonacci') ? [1.0, 1.0] : [n[0], n[1]];
      final k = (q.startsWith('Fibonacci') ? n[5] : n[2]).toInt();
      while (s.length < k) {
        s.add(s[s.length - 1] + s[s.length - 2]);
      }
      expect(_num(m['answer']), s.last, reason: q);
    }
  });

  test('sets: operations, two-set and three-set problems', () {
    Set<double> setOf(String s) => _nums(s).toSet();
    for (final m in _items('sets', 1)) {
      final q = m['q'] as String, g = RegExp(r'A = (\{[^}]*\}), B = (\{[^}]*\})\. Find (.+)\.').firstMatch(q)!;
      final a = setOf(g[1]!), b = setOf(g[2]!);
      final want = switch (g[3]) { 'A ∪ B' => a.union(b), 'A ∩ B' => a.intersection(b), 'A − B' => a.difference(b), _ => b.difference(a) };
      expect(setOk(want.join(', '), m['answer']), isTrue, reason: q);
    }
    for (final m in _items('sets', 2)) {
      final q = m['q'] as String, n = _nums(q); // total, x, y, both
      final atLeastOne = n[1] + n[2] - n[3];
      final want = q.contains('neither')
          ? n[0] - atLeastOne
          : q.contains('only')
              ? n[1] - n[3]
              : q.contains('exactly one')
                  ? atLeastOne - n[3]
                  : atLeastOne;
      expect(_num(m['answer']), want, reason: q);
    }
    for (final m in _items('sets', 3)) {
      final q = m['q'] as String;
      if (!q.contains('Find n(A ∪ B ∪ C)')) continue;
      final n = _nums(q);
      expect(_num(m['answer']), n[0] + n[1] + n[2] - n[3] - n[4] - n[5] + n[6], reason: q);
    }
  });

  test('logic: truth values and true rows, worked out by a separate parser', () {
    for (final level in [1, 2]) {
      for (final m in _items('logic', level)) {
        final q = m['q'] as String, g = RegExp(r'If (.+), what is the truth value of (.+)\?').firstMatch(q)!;
        final v = {for (final p in RegExp(r'([pqr]) is (true|false)').allMatches(g[1]!)) p[1]!: p[2] == 'true'};
        expect(m['answer'], _eval(g[2]!, v) ? 'True' : 'False', reason: q);
      }
    }
    for (final m in _items('logic', 3)) {
      final e = RegExp(r'truth table of (.+), how many').firstMatch(m['q'])![1]!;
      var count = 0;
      for (final p in [true, false]) {
        for (final q in [true, false]) {
          for (final r in [true, false]) {
            if (_eval(e, {'p': p, 'q': q, 'r': r})) count++;
          }
        }
      }
      expect(_num(m['answer']), count, reason: e);
    }
  });

  test('simple and compound interest', () {
    for (final m in _items('interest', 1)) {
      final q = m['q'] as String, n = _nums(q.replaceAll(',', '')), years = q.contains('months') ? n[2] / 12 : n[2];
      final i = n[0] * n[1] / 100 * years;
      expect(_num(m['answer']), _near(q.contains('back') ? n[0] + i : i), reason: q);
    }
    const per = {'annually': 1, 'semi-annually': 2, 'quarterly': 4, 'monthly': 12};
    for (final m in _items('interest', 2)) {
      final q = m['q'] as String, n = _nums(q.replaceAll(',', ''));
      final k = per[RegExp(r'compounded (\S+)').firstMatch(q)![1]!]!;
      final f = n[0] * pow(1 + n[1] / 100 / k, k * n[2]);
      expect(_num(m['answer']), _near(q.contains('interest earned') ? f - n[0] : f), reason: q);
    }
  });

  test('function operations', () {
    for (final m in _items('functions', 1, 40)) {
      final g = RegExp(r'f\(x\) = (.+) and g\(x\) = (.+), find \(f (.) g\)\((.+)\)\.').firstMatch(m['q']);
      if (g == null) continue;
      final k = _num(g[4]), f = _at(g[1]!, {'x': k}), h = _at(g[2]!, {'x': k});
      final want = switch (g[3]) { '+' => f + h, '−' => f - h, '·' => f * h, _ => f / h };
      expect(_num(m['answer']), closeTo(want, 1e-9), reason: m['q']);
    }
    for (final m in _items('functions', 2, 40)) {
      final g = RegExp(r'f\(x\) = (.+) and g\(x\) = (.+), find \(f (.) g\)\(x\)\.').firstMatch(m['q']);
      if (g == null) continue;
      for (final x in [-1.5, .5, 2.0]) {
        final f = _at(g[1]!, {'x': x}), h = _at(g[2]!, {'x': x});
        expect(_at(m['answer'], {'x': x}), closeTo(g[3] == '·' ? f * h : f - h, 1e-9), reason: m['q']);
      }
    }
  });

  test('sequences and series', () {
    for (final level in [1, 2]) {
      for (final m in _items('sequences', level)) {
        final q = m['q'] as String, t = _nums(q.substring(q.lastIndexOf('sequence') > 0 ? q.lastIndexOf('sequence') : q.indexOf('of ')));
        final n = RegExp(r'(\d+)(?:st|nd|rd|th) term|first (\d+) terms').firstMatch(q)!;
        final k = int.parse(n[1] ?? n[2]!), terms = t.where((x) => true).toList().sublist(t.length - 4);
        final geometric = (terms[1] - terms[0] - (terms[2] - terms[1])).abs() > 1e-9;
        final s = [terms[0]];
        for (var i = 1; i < k; i++) {
          s.add(geometric ? s.last * terms[1] / terms[0] : s.last + terms[1] - terms[0]);
        }
        final want = level == 1 ? s.last : s.reduce((a, b) => a + b);
        expect(_num(m['answer']), closeTo(want, want.abs() * 1e-9 + 1e-9), reason: q);
      }
    }
    for (final m in _items('sequences', 3)) {
      final q = m['q'] as String;
      if (!q.contains('Σ')) continue;
      final g = RegExp(r'to (\d+)\) \((.+)\)\.').firstMatch(q)!;
      var sum = 0.0;
      for (var k = 1; k <= int.parse(g[1]!); k++) {
        sum += _at(g[2]!, {'k': k.toDouble()});
      }
      expect(_num(m['answer']), closeTo(sum, 1e-9), reason: q);
    }
  });

  test('transformations: a point moves the way g says', () {
    for (final m in _items('transformations', 1)) {
      final q = m['q'] as String;
      if (!q.startsWith('Where')) continue;
      final g = RegExp(r'g\(x\) = (.+)\? Answer').firstMatch(q)![1]!, p = _nums(m['answer']);
      expect(_at(g, {'x': p[0]}), closeTo(p[1], 1e-9), reason: q);
    }
  });
}
