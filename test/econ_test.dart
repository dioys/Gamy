import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Engineering economy and business math (Nov 30). Answers are worked out again here by stepping through the
// years and payments one at a time, not with the closed formulas the app uses.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
double _num(Object? s) => numberOf('$s')!;
List<double> _nums(String s) =>
    [for (final m in RegExp(r'-?\d+(?:\.\d+)?').allMatches(s.replaceAll(',', '').replaceAll('−', '-'))) double.parse(m[0]!)];
Matcher _near(double v) => closeTo(v, max(v.abs() * .001, .01));
const _perYear = {'annually': 1, 'semi-annually': 2, 'quarterly': 4, 'monthly': 12};

void main() {
  setUp(() => store.lang = 'en');

  test('economy and business modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Find the present worth and the effective rate. Compute the sinking fund deposit. Find the book value and salvage value.')),
        containsAll(['timevalue', 'annuity', 'depreciation']));
    expect(topicsIn(book('Find the break-even point from fixed costs. Apply the markup and the VAT.')), containsAll(['breakeven', 'bizpercent']));
  });

  test('effective rates: compound one period at a time', () {
    for (final m in _items('timevalue', 1)) {
      final q = m['q'] as String, r = _nums(q)[0] / 100, k = _perYear[RegExp(r'compounded (\S+)\.').firstMatch(q)![1]!]!;
      var grow = 1.0;
      for (var i = 0; i < k; i++) {
        grow *= 1 + r / k;
      }
      expect(_num(m['answer']), closeTo((grow - 1) * 100, 6e-5), reason: q);
    }
  });

  test('annuities: deposits added up year by year; a loan paid off by its payments', () {
    for (final m in _items('annuity', 1)) {
      final n = _nums(m['q']), a = n[0], years = n[1].toInt(), i = n[2] / 100;
      var total = 0.0;
      for (var y = 0; y < years; y++) {
        total = total * (1 + i) + a;
      }
      expect(_num(m['answer']), _near(total), reason: m['q']);
    }
    for (final m in _items('annuity', 2, 40)) {
      final q = m['q'] as String;
      if (q.contains('interest is paid')) continue;
      final n = _nums(q), i = n[1] / 100 / 12, months = n[2].toInt() * 12, pay = _num(m['answer']);
      var owed = n[0];
      for (var k = 0; k < months; k++) {
        owed = owed * (1 + i) - pay;
      }
      // The payment is rounded to the centavo; that half-centavo grows with the loan's interest.
      final grown = .005 * (pow(1 + i, months) - 1) / i;
      expect(owed.abs(), lessThan(grown + .01), reason: '$q -> left $owed');
    }
  });

  test('depreciation: book values year by year', () {
    for (final m in _items('depreciation', 1)) {
      final q = m['q'] as String, n = _nums(q); // cost, life, salvage, (years)
      final d = (n[0] - n[2]) / n[1];
      expect(_num(m['answer']), _near(q.contains('book value after') ? n[0] - d * n[3] : d), reason: q);
    }
    for (final m in _items('depreciation', 2, 40)) {
      final q = m['q'] as String;
      if (!q.contains('double declining')) continue;
      final n = _nums(q); // cost, life, years
      var bv = n[0];
      for (var y = 0; y < n[2]; y++) {
        bv -= bv * 2 / n[1];
      }
      expect(_num(m['answer']), _near(bv), reason: q);
    }
  });

  test('break-even: the units cover the fixed costs, and one fewer does not', () {
    for (final m in _items('breakeven', 1)) {
      final n = _nums(m['q']), margin = n[1] - n[2], units = _num(m['answer']);
      expect(units * margin, greaterThanOrEqualTo(n[0]), reason: m['q']);
      expect((units - 1) * margin, lessThan(n[0]), reason: m['q']);
    }
  });

  test('VAT inside a price: what is left, plus its VAT, is the price again', () {
    for (final m in _items('bizpercent', 2, 40)) {
      final q = m['q'] as String;
      if (!q.contains('already includes')) continue;
      final n = _nums(q), tax = _num(m['answer']);
      expect((n[0] - tax) * (1 + n[1] / 100), closeTo(n[0], .02), reason: q);
    }
  });
}
