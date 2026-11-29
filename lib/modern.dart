part of 'algebra.dart';

// ----- Mathematics in the Modern World and Precalculus (Nov 29): number patterns, Fibonacci, sets, logic,
// interest, function operations, transformations, sequences and series. Each level mixes several kinds of
// problem built from random parts, so a student doesn't see the same problem twice (the no-repeat rule).

String _terms(List<Rat> v) => v.map((t) => t.show).join(', ');
String _peso(num v) => _pesos(v); // "₱91,000.00" like the other money lessons (Nov 30: was "₱91000")
// "21st" in English, "ika-21" in Filipino.
String _ord(int n) => store.lang == 'fil'
    ? 'ika-$n'
    : '$n${n % 100 >= 11 && n % 100 <= 13 ? 'th' : const {1: 'st', 2: 'nd', 3: 'rd'}[n % 10] ?? 'th'}';

// ----- Number patterns -----
Map? _patterns(int level) {
  final kind = _rng.nextInt(level == 1 ? 3 : 2);
  if (level == 1) {
    if (kind == 0) {
      final a = _in(-20, 30), d = _nz(-9, 12), t = [for (var i = 0; i < 5; i++) _r(a + d * i)];
      return {
        'q': '${_l('What comes next', 'Ano ang susunod')}: ${_terms(t)}, …?',
        'answer': '${a + 5 * d}',
        'hint': _l('Look at what is added each time.', 'Tingnan kung ano ang idinadagdag bawat beses.'),
        'why': '${_l('Each term adds', 'Nadadagdagan ng')} ${_r(d).show}: ${t.last.show} + ${_times(_r(d))} = ${_r(a + 5 * d).show}',
      };
    }
    if (kind == 1) {
      final a = _nz(-5, 9), r = _pick(const [2, 3, -2, -3, 4]), t = [for (var i = 0; i < 5; i++) _r(a * pow(r, i).toInt())];
      final next = a * pow(r, 5).toInt();
      return {
        'q': '${_l('What comes next', 'Ano ang susunod')}: ${_terms(t)}, …?',
        'answer': '$next',
        'hint': _l('Divide a term by the one before it.', 'Hatiin ang isang term sa nauna rito.'),
        'why': '${_l('Each term is multiplied by', 'Bawat term ay pinarami ng')} ${_r(r).show}: ${t.last.show} × ${_times(_r(r))} = ${_r(next).show}',
      };
    }
    final c = _in(-10, 20), n0 = _in(1, 6), t = [for (var i = 0; i < 5; i++) _r((n0 + i) * (n0 + i) + c)];
    final next = (n0 + 5) * (n0 + 5) + c;
    return {
      'q': '${_l('What comes next', 'Ano ang susunod')}: ${_terms(t)}, …?',
      'answer': '$next',
      'hint': _l('The gaps grow by 2 each time. Compare the terms with square numbers.',
          'Lumalaki ng 2 ang agwat bawat beses. Ihambing ang mga term sa square numbers.'),
      'why': '${_l('The terms are', 'Ang mga term ay')} n² ${c < 0 ? '−' : '+'} ${c.abs()} ${_l('for', 'para sa')} n = $n0, ${n0 + 1}, …\n'
          '${n0 + 5}² ${c < 0 ? '−' : '+'} ${c.abs()} = ${_r(next).show}',
    };
  }
  // A pattern whose gaps grow by the same amount: t(n) = a + d(n − 1) + s(n − 1)(n − 2)/2
  final a = _in(-10, 20), d = _in(-6, 9), s = _nz(-4, 5);
  int t(int n) => a + d * (n - 1) + s * (n - 1) * (n - 2) ~/ 2;
  final shown = [for (var n = 1; n <= 5; n++) _r(t(n))];
  final gaps = [for (var n = 1; n < 5; n++) _r(t(n + 1) - t(n))];
  if (level == 2) {
    if (kind == 0) {
      return {
        'q': '${_l('What comes next', 'Ano ang susunod')}: ${_terms(shown)}, …?',
        'answer': '${t(6)}',
        'hint': _l('Find the gaps, then the gaps between the gaps.', 'Hanapin ang mga agwat, tapos ang agwat ng mga agwat.'),
        'why': '${_l('Gaps', 'Mga agwat')}: ${_terms(gaps)} (${_l('each grows by', 'lumalaki ng')} ${_r(s).show})\n'
            '${_l('Next gap', 'Susunod na agwat')}: ${_r(t(6) - t(5)).show}, ${_l('so', 'kaya')} ${shown.last.show} + ${_times(_r(t(6) - t(5)))} = ${_r(t(6)).show}',
      };
    }
    final a1 = _in(-20, 30), dd = _nz(-9, 12), n = _in(15, 60), an = a1 + (n - 1) * dd;
    return {
      'q': '${_l('Find the ${_ord(n)} term of', 'Hanapin ang ${_ord(n)} na term ng')} ${_terms([for (var i = 0; i < 4; i++) _r(a1 + i * dd)])}, …',
      'answer': '$an',
      'hint': 'aₙ = a₁ + (n − 1)d',
      'why': 'a$n = ${_r(a1).show} + ($n − 1)(${_r(dd).show}) = ${_r(an).show}',
    };
  }
  if (kind == 0) {
    // The rule: (s/2)n² + (d − 3s/2)n + (a − d + s)
    final A = _r(s, 2), B = _r(d) - _r(3 * s, 2), C = _r(a - d + s);
    return {
      'q': '${_l('Find the rule for the nth term of', 'Hanapin ang rule ng nth term ng')} ${_terms(shown)}, … '
          '(${_l('in terms of n', 'gamit ang n')})',
      'answer': _sum([(A, 'n²'), (B, 'n'), (C, '')]),
      'check': 'expr',
      'hint': _l('The second gaps are equal, so the rule is an² + bn + c. Half the second gap is a.',
          'Pare-pareho ang pangalawang agwat, kaya ang rule ay an² + bn + c. Kalahati ng pangalawang agwat ang a.'),
      'why': '${_l('Gaps', 'Mga agwat')}: ${_terms(gaps)}; ${_l('second gap', 'pangalawang agwat')} ${_r(s).show}, ${_l('so', 'kaya')} a = ${A.show}\n'
          '${_l('Put in n = 1 and n = 2 to find b and c', 'Ilagay ang n = 1 at n = 2 para makuha ang b at c')}: b = ${B.show}, c = ${C.show}\n'
          '${_sum([(A, 'n²'), (B, 'n'), (C, '')])}',
    };
  }
  final a1 = _in(-20, 30), dd = _nz(-9, 12), k = _in(12, 80), v = a1 + (k - 1) * dd;
  return {
    'q': '${_l('Which term of', 'Pang-ilang term ng')} ${_terms([for (var i = 0; i < 4; i++) _r(a1 + i * dd)])}, … ${_l('is', 'ang')} ${_r(v).show}?',
    'answer': '$k',
    'hint': _l('Solve a₁ + (n − 1)d = the value for n.', 'Lutasin ang n sa a₁ + (n − 1)d = ang value.'),
    'why': '${_r(a1).show} + (n − 1)(${_r(dd).show}) = ${_r(v).show}  →  n − 1 = ${_r(v - a1).show} / ${_times(_r(dd))} = ${k - 1}  →  n = $k',
  };
}

// ----- Fibonacci -----
List<int> _fib(int a, int b, int n) {
  final s = [a, b];
  while (s.length < n) {
    s.add(s[s.length - 1] + s[s.length - 2]);
  }
  return s;
}

String _fibIntro(int a, int b) => '${_l('A sequence starts', 'Ang sequence ay nagsisimula sa')} $a, $b, '
    '${_l('and each term is the sum of the two before it.', 'at bawat term ay ang sum ng dalawang nauna rito.')}';

Map? _fibonacci(int level) {
  final a = _in(1, 15), b = _in(1, 15), kind = _rng.nextBool();
  if (level == 1) {
    final n = _in(7, 11), s = kind ? _fib(1, 1, n) : _fib(a, b, n);
    return {
      'q': kind
          ? _l('Fibonacci numbers start 1, 1, 2, 3, 5, … What is the ${_ord(n)} Fibonacci number?',
              'Ang Fibonacci numbers ay 1, 1, 2, 3, 5, … Ano ang ${_ord(n)} na Fibonacci number?')
          : '${_fibIntro(a, b)} ${_l('What is the ${_ord(n)} term?', 'Ano ang ${_ord(n)} na term?')}',
      'answer': '${s.last}',
      'hint': _l('Keep adding the last two terms.', 'Patuloy na pagsamahin ang huling dalawang term.'),
      'why': s.join(', '),
    };
  }
  final s = _fib(a, b, 14), i = _in(5, 11);
  if (level == 2) {
    if (kind) {
      return {
        'q': '${_l('In a Fibonacci-type sequence, two terms in a row are', 'Sa isang Fibonacci-type na sequence, magkasunod ang')} '
            '${s[i]} ${_l('and', 'at')} ${s[i + 1]}. ${_l('What is the term just before', 'Ano ang term bago ang')} ${s[i]}?',
        'answer': '${s[i - 1]}',
        'hint': _l('Each term is the sum of the two before it, so go backwards by subtracting.',
            'Bawat term ay sum ng dalawang nauna, kaya pabalik ay magbawas.'),
        'why': '${s[i + 1]} − ${s[i]} = ${s[i - 1]}',
      };
    }
    final ratio = s[i + 1] / s[i];
    return {
      'q': '${_fibIntro(a, b)} ${_l('Find the ratio of the ${_ord(i + 2)} term to the ${_ord(i + 1)} term',
          'Hanapin ang ratio ng ${_ord(i + 2)} na term sa ${_ord(i + 1)} na term')} (${_l('to 4 decimal places', 'hanggang 4 decimal places')}).',
      'answer': _dec(ratio, 4),
      'hint': _l('Write out the terms, then divide. The ratio gets close to the golden ratio, 1.618…',
          'Isulat ang mga term, tapos hatiin. Lumalapit ang ratio sa golden ratio, 1.618…'),
      'why': '${s.take(i + 2).join(', ')}\n${s[i + 1]} / ${s[i]} = ${_dec(ratio, 4)}',
    };
  }
  if (kind) {
    final n = _in(8, 12), sum = s.take(n).reduce((x, y) => x + y);
    return {
      'q': '${_fibIntro(a, b)} ${_l('Find the sum of the first', 'Hanapin ang sum ng unang')} $n ${_l('terms', 'term')}.',
      'answer': '$sum',
      'hint': _l('Write out the terms and add them. (Shortcut: the sum is the (n + 2)th term minus the 2nd term.)',
          'Isulat ang mga term at pagsamahin. (Shortcut: ang sum ay ang ika-(n + 2) na term bawas ang ika-2 term.)'),
      'why': '${s.take(n).join(' + ')} = $sum',
    };
  }
  final n = _in(18, 40), f = ((pow((1 + sqrt(5)) / 2, n) - pow((1 - sqrt(5)) / 2, n)) / sqrt(5)).round();
  return {
    'q': _l("Use Binet's formula to find the ${_ord(n)} Fibonacci number.", "Gamitin ang Binet's formula para hanapin ang ${_ord(n)} na Fibonacci number."),
    'answer': '$f',
    'hint': 'Fₙ = (φⁿ − ψⁿ) / √5, φ = (1 + √5)/2 ≈ 1.618034, ψ = (1 − √5)/2 ≈ −0.618034',
    'why': 'F$n = (1.618034^$n − (−0.618034)^$n) / √5 ≈ $f',
  };
}

// ----- Sets -----
String _setText(Iterable<int> v) => '{${([...v]..sort()).join(', ')}}';

Map? _sets(int level) {
  if (level == 1) {
    final a = ([for (var i = 1; i <= 15; i++) i]..shuffle(_rng)).take(_in(4, 7)).toSet();
    final b = ([for (var i = 1; i <= 15; i++) i]..shuffle(_rng)).take(_in(4, 7)).toSet();
    final (String op, Set<int> r, String how) = switch (_rng.nextInt(4)) {
      0 => ('A ∪ B', a.union(b), _l('everything in A or B (or both)', 'lahat ng nasa A o B (o pareho)')),
      1 => ('A ∩ B', a.intersection(b), _l('only what is in both', 'ang nasa pareho lang')),
      2 => ('A − B', a.difference(b), _l('what is in A but not in B', 'ang nasa A pero wala sa B')),
      _ => ('B − A', b.difference(a), _l('what is in B but not in A', 'ang nasa B pero wala sa A')),
    };
    if (r.isEmpty) return null;
    return {
      'q': 'A = ${_setText(a)}, B = ${_setText(b)}. ${_l('Find', 'Hanapin ang')} $op.',
      'answer': _setText(r),
      'check': 'set',
      'hint': '$op: $how',
      'why': '$op = $how = ${_setText(r)}',
    };
  }
  if (level == 2) {
    final both = _in(2, 20), onlyA = _in(1, 30), onlyB = _in(1, 30), none = _in(0, 20), n = both + onlyA + onlyB + none;
    final x = onlyA + both, y = onlyB + both;
    final subject = _pick([('Math', 'Science'), ('basketball', 'volleyball'), ('coffee', 'tea'), ('Facebook', 'TikTok')]);
    final (String ask, int v) = switch (_rng.nextInt(4)) {
      0 => (_l('like neither', 'walang gusto sa dalawa'), none),
      1 => (_l('like only ${subject.$1}', 'gusto lang ang ${subject.$1}'), onlyA),
      2 => (_l('like exactly one of the two', 'gusto ang isa lang sa dalawa'), onlyA + onlyB),
      _ => (_l('like at least one of the two', 'gusto ang kahit isa sa dalawa'), onlyA + onlyB + both),
    };
    return {
      'q': '${_l('Of', 'Sa')} $n ${_l('students,', 'estudyante,')} $x ${_l('like', 'ang may gusto sa')} ${subject.$1}, $y ${_l('like', 'ang may gusto sa')} ${subject.$2} '
          '${_l('and', 'at')} $both ${_l('like both. How many', 'ang may gusto sa pareho. Ilan ang')} $ask?',
      'answer': '$v',
      'hint': _l('Draw a Venn diagram. Fill in the middle (both) first.', 'Gumuhit ng Venn diagram. Punan muna ang gitna (pareho).'),
      'why': '${_l('Only', 'Lang')} ${subject.$1}: $x − $both = $onlyA; ${_l('only', 'lang')} ${subject.$2}: $y − $both = $onlyB\n'
          '${_l('At least one', 'Kahit isa')}: $onlyA + $onlyB + $both = ${onlyA + onlyB + both}; ${_l('neither', 'wala')}: $n − ${onlyA + onlyB + both} = $none\n'
          '${_l('Answer', 'Sagot')}: $v',
    };
  }
  if (_rng.nextInt(3) == 0) {
    final n = _in(3, 10), proper = _rng.nextBool(), v = pow(2, n).toInt() - (proper ? 1 : 0);
    return {
      'q': '${_l('A set has', 'Ang set ay may')} $n ${_l('elements. How many', 'na elements. Ilan ang')} ${proper ? _l('proper subsets', 'proper subsets') : _l('subsets', 'subsets')} ${_l('does it have?', 'nito?')}',
      'answer': '$v',
      'hint': _l('A set with n elements has 2ⁿ subsets; a proper subset leaves out the set itself.',
          'Ang set na may n elements ay may 2ⁿ na subsets; ang proper subset ay hindi kasama ang set mismo.'),
      'why': '2^$n${proper ? ' − 1' : ''} = $v',
    };
  }
  // Three sets: the seven regions of the Venn diagram
  final r = [for (var i = 0; i < 7; i++) _in(1, 15)]; // A only, B only, C only, AB, AC, BC, ABC
  final nA = r[0] + r[3] + r[4] + r[6], nB = r[1] + r[3] + r[5] + r[6], nC = r[2] + r[4] + r[5] + r[6];
  final ab = r[3] + r[6], ac = r[4] + r[6], bc = r[5] + r[6], abc = r[6], all = r.reduce((x, y) => x + y);
  final exactlyOne = _rng.nextBool();
  final v = exactlyOne ? r[0] + r[1] + r[2] : all;
  return {
    'q': 'n(A) = $nA, n(B) = $nB, n(C) = $nC, n(A ∩ B) = $ab, n(A ∩ C) = $ac, n(B ∩ C) = $bc, n(A ∩ B ∩ C) = $abc. '
        '${exactlyOne ? _l('How many are in exactly one of the sets?', 'Ilan ang nasa isang set lang?') : _l('Find n(A ∪ B ∪ C).', 'Hanapin ang n(A ∪ B ∪ C).')}',
    'answer': '$v',
    'hint': exactlyOne
        ? _l('Fill the Venn diagram from the middle out.', 'Punan ang Venn diagram mula sa gitna palabas.')
        : 'n(A ∪ B ∪ C) = n(A) + n(B) + n(C) − n(A∩B) − n(A∩C) − n(B∩C) + n(A∩B∩C)',
    'why': exactlyOne
        ? '${_l('Only A', 'A lang')}: $nA − $ab − $ac + $abc = ${r[0]}; ${_l('only B', 'B lang')}: ${r[1]}; ${_l('only C', 'C lang')}: ${r[2]}\n'
            '${r[0]} + ${r[1]} + ${r[2]} = $v'
        : '$nA + $nB + $nC − $ab − $ac − $bc + $abc = $all',
  };
}

// ----- Logic: truth values -----
typedef _Prop = ({String text, bool Function(Map<String, bool>) value, bool atom});

_Prop _leaf(List<String> vars) {
  final v = _pick(vars), not = _rng.nextInt(3) == 0;
  return (text: not ? '¬$v' : v, value: (m) => not ? !m[v]! : m[v]!, atom: true);
}

_Prop _join(_Prop l, _Prop r) {
  final op = _pick(const ['∧', '∨', '→', '↔']);
  String wrap(_Prop p) => p.atom ? p.text : '(${p.text})';
  bool f(Map<String, bool> m) => switch (op) {
        '∧' => l.value(m) && r.value(m),
        '∨' => l.value(m) || r.value(m),
        '→' => !l.value(m) || r.value(m),
        _ => l.value(m) == r.value(m),
      };
  return (text: '${wrap(l)} $op ${wrap(r)}', value: f, atom: false);
}

String _tf(bool v) => v ? _l('True', 'Tama') : _l('False', 'Mali');
const _connectives = '∧ and, ∨ or, → if…then (false only when T → F), ↔ if and only if (true when both match), ¬ not';

Map? _logic(int level) {
  final vars = level == 1 ? const ['p', 'q'] : const ['p', 'q', 'r'];
  final e = level == 1 ? _join(_leaf(vars), _leaf(vars)) : _join(_rng.nextBool() ? _join(_leaf(vars), _leaf(vars)) : _leaf(vars), _join(_leaf(vars), _leaf(vars)));
  if (!vars.every((v) => RegExp('\\b$v\\b').hasMatch(e.text)) && level == 3) return null; // use all three letters
  if (level < 3) {
    final m = {for (final v in vars) v: _rng.nextBool()};
    final given = [for (final v in vars) '$v ${_l('is', 'ay')} ${_tf(m[v]!).toLowerCase()}'].join(', ');
    return {
      'q': '${_l('If', 'Kung')} $given, ${_l('what is the truth value of', 'ano ang truth value ng')} ${e.text}?',
      'answer': _tf(e.value(m)),
      'check': 'truth',
      'hint': _connectives,
      'why': '${_l('Put in the values', 'Ilagay ang mga value')}: ${[for (final v in vars) '$v = ${m[v]! ? 'T' : 'F'}'].join(', ')}\n${e.text} = ${_tf(e.value(m))}',
    };
  }
  var count = 0;
  final rows = <String>[];
  for (var i = 0; i < 8; i++) {
    final m = {'p': i & 4 == 0, 'q': i & 2 == 0, 'r': i & 1 == 0};
    final v = e.value(m);
    if (v) count++;
    rows.add('${m['p']! ? 'T' : 'F'}${m['q']! ? 'T' : 'F'}${m['r']! ? 'T' : 'F'} → ${v ? 'T' : 'F'}');
  }
  return {
    'q': '${_l('In the truth table of', 'Sa truth table ng')} ${e.text}, ${_l('how many of the 8 rows are true?', 'ilan sa 8 rows ang true?')}',
    'answer': '$count',
    'hint': '${_l('List all 8 rows of p, q, r. Then work out the brackets first.', 'Ilista ang 8 rows ng p, q, r. Unahin ang nasa bracket.')} $_connectives',
    'why': 'p q r\n${rows.join('\n')}\n${_l('True rows', 'True na rows')}: $count',
  };
}

// ----- Simple and compound interest -----
const _periods = {1: ('annually', 'taun-taon'), 2: ('semi-annually', 'tuwing anim na buwan'), 4: ('quarterly', 'kada quarter'), 12: ('monthly', 'buwan-buwan')};

Map? _interest(int level) {
  final p = _in(2, 200) * 500, rate = _in(2, 12), r = rate / 100;
  if (level == 1) {
    final months = _rng.nextBool(), t = months ? _pick(const [3, 6, 9, 18, 30]) : _in(1, 10), years = months ? t / 12 : t * 1.0;
    final interest = p * r * years, total = _rng.nextBool();
    return {
      'q': '${_l('You lend', 'Nagpahiram ka ng')} ${_peso(p)} ${_l('at', 'sa')} $rate% ${_l('simple interest for', 'simple interest sa loob ng')} $t '
          '${months ? _l('months', 'buwan') : _l('years', 'taon')}. ${total ? _l('How much will you get back in all?', 'Magkano ang makukuha mo lahat?') : _l('How much interest is earned?', 'Magkano ang interest?')}',
      'answer': _dec(total ? p + interest : interest),
      'hint': 'I = Prt${months ? _l(' (t in years: months ÷ 12)', ' (t sa taon: buwan ÷ 12)') : ''}${total ? ', F = P + I' : ''}',
      'why': 'I = ${_peso(p)} × ${_dec(r, 4)} × ${_dec(years, 4)} = ${_peso(interest)}${total ? '\nF = ${_peso(p)} + ${_peso(interest)} = ${_peso(p + interest)}' : ''}',
    };
  }
  final m = _pick(_periods.keys.toList()), t = _in(1, 10);
  final (en, fil) = _periods[m]!;
  final grow = pow(1 + r / m, m * t).toDouble();
  if (level == 2) {
    final earned = _rng.nextBool(), f = p * grow;
    return {
      'q': '${_peso(p)} ${_l('is invested at', 'ay ini-invest sa')} $rate% ${_l('compounded', 'compounded')} ${_l(en, fil)} ${_l('for', 'sa loob ng')} $t '
          '${_l('years. Find the', 'taon. Hanapin ang')} ${earned ? _l('compound interest earned', 'compound interest na kinita') : _l('future value', 'future value')}.',
      'answer': _dec(earned ? f - p : f),
      'hint': 'F = P(1 + r/m)^(mt)${earned ? ', I = F − P' : ''}',
      'why': 'F = ${_peso(p)} × (1 + ${_dec(r, 4)}/$m)^(${m * t}) = ${_peso(f)}${earned ? '\nI = ${_peso(f)} − ${_peso(p)} = ${_peso(f - p)}' : ''}',
    };
  }
  switch (_rng.nextInt(3)) {
    case 0:
      final f = _in(5, 200) * 1000, pv = f / grow;
      return {
        'q': '${_l('How much must you invest now at', 'Magkano ang dapat i-invest ngayon sa')} $rate% ${_l('compounded', 'compounded')} ${_l(en, fil)} '
            '${_l('to have', 'para magkaroon ng')} ${_peso(f)} ${_l('in', 'sa loob ng')} $t ${_l('years?', 'taon?')}',
        'answer': _dec(pv),
        'hint': 'P = F / (1 + r/m)^(mt)',
        'why': 'P = ${_peso(f)} / (1 + ${_dec(r, 4)}/$m)^(${m * t}) = ${_peso(pv)}',
      };
    case 1:
      final f = p * exp(r * t);
      return {
        'q': '${_peso(p)} ${_l('is invested at', 'ay ini-invest sa')} $rate% ${_l('compounded continuously for', 'compounded continuously sa loob ng')} $t ${_l('years. Find the future value.', 'taon. Hanapin ang future value.')}',
        'answer': _dec(f),
        'hint': 'F = Pe^(rt)',
        'why': 'F = ${_peso(p)} × e^(${_dec(r, 4)} × $t) = ${_peso(f)}',
      };
    default:
      final years = log(2) / (m * log(1 + r / m));
      return {
        'q': '${_l('How many years will it take money to double at', 'Ilang taon bago dumoble ang pera sa')} $rate% ${_l('compounded', 'compounded')} ${_l(en, fil)}? '
            '(${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
        'answer': _dec(years),
        'hint': _l('Solve 2 = (1 + r/m)^(mt) for t with logarithms.', 'Lutasin ang t sa 2 = (1 + r/m)^(mt) gamit ang logarithms.'),
        'why': 't = ln 2 / ($m × ln(1 + ${_dec(r, 4)}/$m)) = ${_dec(years)}',
      };
  }
}

// ----- Function operations: (f + g)(x), (f − g)(x), (f · g)(x), (f / g)(x) -----
Map? _functionOps(int level) {
  final a = _r(_nz(-6, 6)), b = _r(_in(-9, 9)), c = _r(_nz(-5, 5)), d = _r(_in(-9, 9));
  final f = _sum([(a, 'x'), (b, '')]), g = _sum([(c, 'x'), (d, '')]);
  final intro = '${_l('If', 'Kung')} f(x) = $f ${_l('and', 'at')} g(x) = $g';
  if (level == 1) {
    final k = _r(_in(-6, 6)), fk = a * k + b, gk = c * k + d, op = _pick(const ['+', '−', '·', '/']);
    if (op == '/' && gk.isZero) return null;
    final v = switch (op) { '+' => fk + gk, '−' => fk - gk, '·' => fk * gk, _ => fk / gk };
    return {
      'q': '$intro, ${_l('find', 'hanapin ang')} (f $op g)(${k.show}).',
      'answer': '$v',
      'hint': '(f $op g)(x) = f(x) $op g(x)',
      'why': 'f(${k.show}) = ${fk.show}, g(${k.show}) = ${gk.show}\n(f $op g)(${k.show}) = ${fk.show} $op ${_times(gk)} = ${v.show}',
    };
  }
  if (level == 2) {
    final times = _rng.nextBool();
    final answer = times ? _x2(a * c, a * d + b * c, b * d) : _sum([(a - c, 'x'), (b - d, '')]);
    return {
      'q': '$intro, ${_l('find', 'hanapin ang')} ${times ? '(f · g)(x)' : '(f − g)(x)'}.',
      'answer': answer,
      'check': 'expr',
      'hint': times ? _l('Multiply the two expressions (FOIL).', 'I-multiply ang dalawang expression (FOIL).') : _l('Subtract every term of g.', 'Ibawas ang bawat term ng g.'),
      'why': times ? '($f)($g) = $answer' : '($f) − ($g) = $answer',
    };
  }
  final x = -d / c;
  return {
    'q': '$intro, ${_l('what value of x is not allowed in the domain of', 'anong x ang bawal sa domain ng')} (f / g)(x)?',
    'answer': '$x',
    'hint': _l('You can never divide by 0: find where g(x) = 0.', 'Hindi puwedeng mag-divide sa 0: hanapin kung kailan g(x) = 0.'),
    'why': '$g = 0  →  x = ${x.show}',
  };
}

// ----- Transformations of graphs -----
String _inside(int h) => h == 0 ? 'x' : '(x ${h > 0 ? '−' : '+'} ${h.abs()})';
String _shiftWords(int h, int k) => [
      if (h != 0) '${h.abs()} ${h > 0 ? _l('units right', 'units pakanan') : _l('units left', 'units pakaliwa')}',
      if (k != 0) '${k.abs()} ${k > 0 ? _l('units up', 'units pataas') : _l('units down', 'units pababa')}',
    ].join(_l(' and ', ' at '));

Map? _transformations(int level) {
  final h = _in(-6, 6), k = _in(-8, 8);
  if (h == 0 && k == 0) return null;
  if (level == 1) {
    final cube = _rng.nextBool(), power = cube ? '³' : '²';
    if (_rng.nextBool()) {
      final g = '${_inside(h)}$power${k == 0 ? '' : ' ${k > 0 ? '+' : '−'} ${k.abs()}'}';
      return {
        'q': '${_l('The graph of', 'Ang graph ng')} f(x) = x$power ${_l('is moved', 'ay inilipat nang')} ${_shiftWords(h, k)}. ${_l('Write g(x).', 'Isulat ang g(x).')}',
        'answer': g,
        'check': 'expr',
        'hint': _l('Right h: replace x with (x − h). Up k: add k.', 'Pakanan ng h: palitan ang x ng (x − h). Pataas ng k: idagdag ang k.'),
        'why': 'g(x) = $g',
      };
    }
    final g = '${_inside(h)}$power${k == 0 ? '' : ' ${k > 0 ? '+' : '−'} ${k.abs()}'}';
    return {
      'q': '${_l('Where does the point (0, 0) of', 'Saan napupunta ang point (0, 0) ng')} f(x) = x$power ${_l('move to on', 'sa')} g(x) = $g? '
          '${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
      'answer': '(${_r(h).show}, ${_r(k).show})',
      'check': 'pair',
      'hint': _l('(x − h) moves the graph h right; + k moves it k up.', 'Ang (x − h) ay nagpapakanan ng h; ang + k ay nagpapataas ng k.'),
      'why': '${_shiftWords(h, k)}: (0 + ${_times(_r(h))}, 0 + ${_times(_r(k))}) = (${_r(h).show}, ${_r(k).show})',
    };
  }
  if (level == 2) {
    final a = _pick([_r(-1), _r(2), _r(-2), _r(3), _r(-3), _r(1, 2), _r(-1, 2)]), x0 = _r(_in(-5, 5)), y0 = _r(_in(-6, 6));
    final shown = '${a == _r(-1) ? '−' : a.whole ? a.show : '(${a.show})'}f${_inside(h)}${k == 0 ? '' : ' ${k > 0 ? '+' : '−'} ${k.abs()}'}'
        .replaceFirst('fx', 'f(x)');
    final nx = x0 + _r(h), ny = a * y0 + _r(k);
    return {
      'q': '${_l('The point', 'Ang point na')} (${x0.show}, ${y0.show}) ${_l('is on the graph of f. Which point is on the graph of', 'ay nasa graph ng f. Aling point ang nasa graph ng')} g(x) = $shown? '
          '${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
      'answer': '(${nx.show}, ${ny.show})',
      'check': 'pair',
      'hint': _l('Inside the bracket moves x (the opposite way); outside multiplies y, then adds.',
          'Ang nasa loob ng bracket ay gumagalaw sa x (pasalungat); ang nasa labas ay nagmu-multiply sa y, tapos nagdadagdag.'),
      'why': 'x: ${x0.show} + ${_times(_r(h))} = ${nx.show};  y: ${_times(a)} × ${_times(y0)} + ${_times(_r(k))} = ${ny.show}',
    };
  }
  // g(x) = s·f(x − h) + k with f(x) = x² + bx + c, written out
  final b = _in(-6, 6), c = _in(-9, 9), s = _pick([_r(-1), _r(2), _r(-2), _r(3), _r(-3)]);
  final f = _x2(_r(1), _r(b), _r(c));
  final inner = [_r(1), _r(b - 2 * h), _r(h * h - b * h + c)]; // f(x − h)
  final answer = _x2(s * inner[0], s * inner[1], s * inner[2] + _r(k));
  final words = [
    if (s.n < 0) _l('reflected across the x-axis', 'ni-reflect sa x-axis'),
    if (s.n.abs() != 1) '${_l('stretched vertically by', 'ini-stretch pataas nang')} ${s.n.abs()}',
    _shiftWords(h, k),
  ].where((w) => w.isNotEmpty).join(', ${_l('then', 'tapos')} ');
  return {
    'q': 'f(x) = $f ${_l('is', 'ay')} $words. ${_l('Write g(x) in the form ax² + bx + c.', 'Isulat ang g(x) sa anyong ax² + bx + c.')}',
    'answer': answer,
    'check': 'expr',
    'hint': 'g(x) = a·f(x − h) + k',
    'why': 'g(x) = ${s.n == -1 ? '−' : _times(s)}f${_inside(h)}${k == 0 ? '' : ' ${k > 0 ? '+' : '−'} ${k.abs()}'}\n'
        'f${_inside(h)} = ${_x2(inner[0], inner[1], inner[2])}\ng(x) = $answer',
  };
}

// ----- Sequences and series -----
Map? _sequences(int level) {
  final arithmetic = _rng.nextBool();
  if (level < 3) {
    final n = arithmetic ? _in(10, 50) : _in(5, 9);
    final a1 = _r(arithmetic ? _in(-20, 30) : _nz(-6, 9));
    final d = _r(_nz(-9, 12)), r = _pick([_r(2), _r(3), _r(-2), _r(1, 2), _r(-1, 2)]);
    Rat term(int i) {
      if (arithmetic) return a1 + d * _r(i - 1);
      var t = a1;
      for (var j = 1; j < i; j++) {
        t = t * r;
      }
      return t;
    }

    final first = _terms([for (var i = 1; i <= 4; i++) term(i)]);
    if (level == 1) {
      return {
        'q': '${_l('Find the ${_ord(n)} term of the', 'Hanapin ang ${_ord(n)} na term ng')} ${arithmetic ? 'arithmetic' : 'geometric'} sequence $first, …',
        'answer': '${term(n)}',
        'hint': arithmetic ? 'aₙ = a₁ + (n − 1)d' : 'aₙ = a₁ · rⁿ⁻¹',
        'why': arithmetic
            ? 'd = ${d.show}; a$n = ${a1.show} + ($n − 1)(${d.show}) = ${term(n).show}'
            : 'r = ${r.show}; a$n = ${a1.show} × (${r.show})^${n - 1} = ${term(n).show}',
      };
    }
    var sum = _r(0);
    for (var i = 1; i <= n; i++) {
      sum = sum + term(i);
    }
    return {
      'q': '${_l('Find the sum of the first', 'Hanapin ang sum ng unang')} $n ${_l('terms of', 'term ng')} $first, …',
      'answer': '$sum',
      'hint': arithmetic ? 'Sₙ = n/2 · (2a₁ + (n − 1)d)' : 'Sₙ = a₁(1 − rⁿ) / (1 − r)',
      'why': arithmetic
          ? 'S$n = $n/2 × (2(${a1.show}) + ($n − 1)(${d.show})) = ${sum.show}'
          : 'S$n = ${a1.show}(1 − (${r.show})^$n) / (1 − ${_times(r)}) = ${sum.show}',
    };
  }
  switch (_rng.nextInt(3)) {
    case 0:
      final q = _in(2, 9), p = _nz(-(q - 1), q - 1), r = _r(p, q), a1 = _r(_nz(-12, 20)), s = a1 / (_r(1) - r);
      return {
        'q': '${_l('Find the sum of the infinite geometric series', 'Hanapin ang sum ng infinite geometric series')} '
            '${_terms([a1, a1 * r, a1 * r * r])} + …'.replaceAll(', ', ' + '),
        'answer': '$s',
        'hint': 'S = a₁ / (1 − r), ${_l('when', 'kapag')} |r| < 1',
        'why': 'r = ${r.show}; S = ${a1.show} / (1 − ${_times(r)}) = ${s.show}',
      };
    case 1:
      final a1 = _in(-20, 30), d = _nz(-9, 12), m = _in(3, 8), k = m + _in(3, 12), n = _in(20, 60);
      final am = a1 + (m - 1) * d, ak = a1 + (k - 1) * d, an = a1 + (n - 1) * d;
      return {
        'q': '${_l('In an arithmetic sequence, the ${_ord(m)} term is', 'Sa isang arithmetic sequence, ang ${_ord(m)} na term ay')} ${_r(am).show} '
            '${_l('and the ${_ord(k)} term is', 'at ang ${_ord(k)} na term ay')} ${_r(ak).show}. ${_l('Find the ${_ord(n)} term.', 'Hanapin ang ${_ord(n)} na term.')}',
        'answer': '$an',
        'hint': _l('The gap between two terms is (difference in position) × d.', 'Ang agwat ng dalawang term ay (layo ng posisyon) × d.'),
        'why': 'd = (${_r(ak).show} − ${_times(_r(am))}) / ($k − $m) = ${_r(d).show}\n'
            'a₁ = ${_r(am).show} − ($m − 1)(${_r(d).show}) = ${_r(a1).show}\na$n = ${_r(a1).show} + ($n − 1)(${_r(d).show}) = ${_r(an).show}',
      };
    default:
      final a = _nz(-6, 9), b = _in(-9, 9), n = _in(5, 40), sum = a * n * (n + 1) ~/ 2 + b * n;
      return {
        'q': '${_l('Find', 'Hanapin ang')} Σ (k = 1 ${_l('to', 'hanggang')} $n) (${_sum([(_r(a), 'k'), (_r(b), '')])}).',
        'answer': '$sum',
        'hint': 'Σk = n(n + 1)/2, Σc = cn',
        'why': '${_r(a).show} × $n($n + 1)/2 + ${_times(_r(b))} × $n = ${_r(a * n * (n + 1) ~/ 2).show} + ${_times(_r(b * n))} = ${_r(sum).show}',
      };
  }
}
