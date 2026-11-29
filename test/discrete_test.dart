import 'package:flutter_test/flutter_test.dart';
import 'package:gamy/algebra.dart';
import 'package:gamy/solve.dart';
import 'package:gamy/store.dart';

// Discrete math packs (Nov 29). Answers are worked out again here a different way: bases with Dart's own parser,
// powers mod n by plain repeated multiplying, inverses by trying every number, coefficients from Pascal's triangle.
List<Map> _items(String topic, int level, [int n = 30]) => algebraItems([topic], level, n);
int _int(Object? s) => int.parse('$s'.replaceAll('−', '-'));

int _pascal(int n, int k) {
  var row = [1];
  for (var i = 0; i < n; i++) {
    row = [1, for (var j = 1; j < row.length; j++) row[j - 1] + row[j], 1];
  }
  return row[k];
}

void main() {
  setUp(() => store.lang = 'en');

  test('base answers in any capitals, with or without 0x or leading zeros; whole numbers must be exact', () {
    expect(checkAnswer('word', '1f', '1F'), isTrue);
    expect(checkAnswer('word', '0x1F', '1F'), isTrue);
    expect(checkAnswer('word', '00101', '101'), isTrue);
    expect(checkAnswer('word', '1 0 1', '101'), isTrue);
    expect(checkAnswer('word', '110', '101'), isFalse);
    expect(checkAnswer('exact', '4570', '4567'), isFalse, reason: 'a remainder 3 off is wrong, even if it is within 1%');
  });

  test('discrete modules get their lessons', () {
    String book(String line) => List.filled(20, line).join('\n');
    expect(topicsIn(book('Convert to binary and hexadecimal. Use modular arithmetic. Apply the Euclidean algorithm.')),
        containsAll(['bases', 'modular', 'gcd']));
    expect(topicsIn(book('In graph theory, count the vertices and edges. Solve the recurrence relation. Use the binomial theorem.')),
        containsAll(['graphs', 'recurrence', 'bintheorem']));
  });

  test('bases', () {
    for (final m in _items('bases', 1)) {
      final g = RegExp(r'Write (\d+) in (\w+)').firstMatch(m['q'])!;
      final b = {'binary': 2, 'octal': 8, 'hexadecimal': 16}[g[2]]!;
      expect(int.parse(m['answer'], radix: b), int.parse(g[1]!), reason: m['q']);
    }
    for (final m in _items('bases', 2)) {
      final g = RegExp(r'Change (\w+)([₀-₉]+)').firstMatch(m['q'])!;
      final b = int.parse(g[2]!.split('').map((c) => '${c.codeUnitAt(0) - 0x2080}').join());
      expect(_int(m['answer']), int.parse(g[1]!, radix: b), reason: m['q']);
    }
  });

  test('modular arithmetic', () {
    for (final m in _items('modular', 2)) {
      final g = RegExp(r'(\d+)\^(\d+) mod (\d+)').firstMatch(m['q'])!;
      final a = int.parse(g[1]!), e = int.parse(g[2]!), n = int.parse(g[3]!);
      var r = 1 % n;
      for (var i = 0; i < e; i++) {
        r = r * a % n;
      }
      expect(_int(m['answer']), r, reason: m['q']);
    }
    for (final m in _items('modular', 3)) {
      final q = m['q'] as String, n = int.parse(RegExp(r'mod (\d+)').firstMatch(q)![1]!), x = _int(m['answer']);
      final inv = RegExp(r'inverse of (\d+)').firstMatch(q);
      if (inv != null) {
        expect(int.parse(inv[1]!) * x % n, 1, reason: q);
      } else {
        final g = RegExp(r'(\d+)x ≡ (\d+)').firstMatch(q)!;
        expect(int.parse(g[1]!) * x % n, int.parse(g[2]!) % n, reason: q);
      }
    }
  });

  test('binomial coefficients agree with Pascal\'s triangle', () {
    for (final m in _items('bintheorem', 1)) {
      // "x^5", plain "x" (k = 1) or "the constant term" (k = 0) in (x + 1)^n
      final q = m['q'] as String, n = int.parse(RegExp(r'\(x \+ 1\)\^(\d+)').firstMatch(q)![1]!);
      final k = q.contains('constant term') ? 0 : int.parse(RegExp(r'of x(?:\^(\d+))? in').firstMatch(q)![1] ?? '1');
      expect(_int(m['answer']), _pascal(n, k), reason: q);
    }
  });

  test('recurrences: the roots solve r² = p·r + q, with p and q read from the question', () {
    for (final m in _items('recurrence', 3, 40)) {
      final q = m['q'] as String;
      if (!q.contains('characteristic')) continue;
      final rule = RegExp(r'aₙ = (.+?)\. ').firstMatch(q)![1]!.replaceAll(' ', '').replaceAll('−', '-');
      final c = {'₁': 0, '₂': 0};
      for (final g in RegExp(r'([-+]?)(\d*)aₙ₋([₁₂])').allMatches(rule)) {
        c[g[3]!] = (g[1] == '-' ? -1 : 1) * (g[2]!.isEmpty ? 1 : int.parse(g[2]!));
      }
      for (final v in (m['answer'] as String).split(',')) {
        final r = _int(v.trim());
        expect(r * r, c['₁']! * r + c['₂']!, reason: q);
      }
    }
  });
}
