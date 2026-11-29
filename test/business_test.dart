import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Accounting and economics (Nov 30). Inventory is checked one unit at a time off a shelf, equilibrium by solving
// the two lines again, and the rest from the question's own numbers.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) =>
    [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll(',', '').replaceAll('−', '-'))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .001, .01));

// Units bought in order, sold off the shelf one at a time: FIFO from the front, LIFO from the back.
double _shelf(String q, bool fifo) {
  final shelf = <double>[];
  for (final g in RegExp(r'(\d+) units at ₱([\d,]+\.\d\d)').allMatches(q)) {
    shelf.addAll(List.filled(int.parse(g[1]!), double.parse(g[2]!.replaceAll(',', ''))));
  }
  final sold = int.parse(RegExp(r'sold (\d+) units').firstMatch(q)![1]!);
  final left = fifo ? shelf.sublist(sold) : shelf.sublist(0, shelf.length - sold);
  return left.fold(0.0, (a, b) => a + b);
}

void main() {
  setUp(() => store.lang = 'en');

  test('accounting and economics modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Use the accounting equation. Compute the current ratio. Prepare the income statement. Use FIFO.')),
        containsAll(['acctequation', 'ratios', 'incomestmt', 'inventory']));
    expect(topicsIn(book('Find the price elasticity. Find the market equilibrium. Compute GDP and the inflation rate.')),
        containsAll(['elasticity', 'equilibrium', 'macro']));
  });

  test('assets = liabilities + equity', () {
    for (final m in _items('acctequation', 1)) {
      final q = m['q'] as String, n = _nums(q), x = _num(m['answer']);
      final ask = RegExp(r'Find its (.+)\.$').firstMatch(q)![1]!;
      final all = ask == 'assets' ? [x, n[0], n[1]] : ask == 'liabilities' ? [n[0], x, n[1]] : [n[0], n[1], x];
      expect(all[0], closeTo(all[1] + all[2], .01), reason: q);
    }
  });

  test('inventory: units taken off the shelf one at a time', () {
    for (final level in [1, 2, 3]) {
      for (final m in _items('inventory', level)) {
        final q = m['q'] as String;
        if (q.contains('cost of goods sold') || q.contains('average')) continue;
        expect(_num(m['answer']), _near(_shelf(q, q.contains('FIFO'))), reason: q);
      }
    }
  });

  test('partnership: shares follow the ratio', () {
    for (final m in _items('partnership', 1)) {
      final g = RegExp(r'(\d+):(\d+)').firstMatch(m['q'])!, a = double.parse(g[1]!), b = double.parse(g[2]!);
      final profit = _nums((m['q'] as String).substring((m['q'] as String).indexOf('profit is')))[0];
      expect(_num(m['answer']), _near(profit * a / (a + b)), reason: m['q']);
    }
  });

  test('equilibrium: Qd = Qs solved again', () {
    for (final m in _items('equilibrium', 1)) {
      final q = (m['q'] as String).replaceAll('−', '-');
      final d = RegExp(r'Qd = (\d+) - (\d*)P').firstMatch(q)!, s = RegExp(r'Qs = (?:(-?\d+) ([+-]) )?(\d*)P').firstMatch(q)!;
      final a = double.parse(d[1]!), b = d[2]!.isEmpty ? 1.0 : double.parse(d[2]!);
      final c = s[1] == null ? 0.0 : double.parse(s[1]!), k = s[3]!.isEmpty ? 1.0 : double.parse(s[3]!);
      final p = (a - c) / (b + k);
      expect(_num(m['answer']), closeTo(q.contains('quantity.') ? a - b * p : p, 1e-6), reason: q);
    }
  });

  test('elasticity by the midpoint method', () {
    for (final m in _items('elasticity', 2)) {
      final n = _nums(m['q']); // p1, p2, q1, q2
      final e = ((n[3] - n[2]) / ((n[2] + n[3]) / 2)) / ((n[1] - n[0]) / ((n[0] + n[1]) / 2));
      expect(_num(m['answer']), closeTo(e.abs(), .006), reason: m['q']);
    }
  });
}
