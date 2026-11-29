part of 'algebra.dart';

// ----- Discrete mathematics (Nov 29): number bases, modular arithmetic, GCD and LCM, graphs, recurrences, the
// binomial theorem. Whole-number answers use the 'exact' check (1% off is a wrong remainder here); base answers
// like "1F" use 'word'.

String _inBase(int v, int b) => v.toRadixString(b).toUpperCase();
String _baseName(int b) => switch (b) { 2 => _l('binary', 'binary'), 8 => _l('octal', 'octal'), 16 => _l('hexadecimal', 'hexadecimal'), _ => '${_l('base', 'base')} $b' };
int _powMod(int a, int e, int n) {
  var r = 1 % n, x = a % n;
  for (; e > 0; e >>= 1) {
    if (e.isOdd) r = r * x % n;
    x = x * x % n;
  }
  return r;
}

// ----- Number bases -----
Map? _bases(int level) {
  if (level == 1) {
    final v = _in(2, 1000), b = _pick(const [2, 2, 8, 16]);
    return {
      'q': '${_l('Write', 'Isulat ang')} $v ${_l('in', 'sa')} ${_baseName(b)}.',
      'answer': _inBase(v, b),
      'check': 'word',
      'hint': _l('Divide by $b again and again; the remainders, read from the last, are the digits.', 'I-divide sa $b nang paulit-ulit; ang mga remainder, binasa mula sa huli, ang mga digit.'),
      'why': [
        for (var x = v; x > 0; x ~/= b) '$x ÷ $b = ${x ~/ b} r ${_inBase(x % b, b)}',
        '$v = ${_inBase(v, b)}${_sub(b)}',
      ].join('\n'),
    };
  }
  if (level == 2) {
    final b = _pick(const [2, 3, 4, 5, 6, 7, 8, 9, 12, 16]), v = _in(b, 4000), digits = _inBase(v, b);
    return {
      'q': '${_l('Change', 'Gawing decimal ang')} $digits${_sub(b)} ${_l('to decimal (base 10).', '(base 10).')}',
      'answer': '$v',
      'check': 'exact',
      'hint': _l('Multiply each digit by its place value (powers of $b) and add.', 'I-multiply ang bawat digit sa place value nito (powers ng $b) at i-add.'),
      'why': '${[for (var i = 0; i < digits.length; i++) '${int.parse(digits[i], radix: b)}×$b^${digits.length - 1 - i}'].join(' + ')} = $v',
    };
  }
  if (_rng.nextBool()) {
    // Binary to hexadecimal and back: groups of 4 bits.
    final v = _in(16, 65535), toHex = _rng.nextBool();
    return {
      'q': toHex
          ? '${_l('Change the binary number', 'Gawing hexadecimal ang binary number na')} ${_inBase(v, 2)} ${_l('to hexadecimal.', '.')}'
          : '${_l('Change the hexadecimal number', 'Gawing binary ang hexadecimal number na')} ${_inBase(v, 16)} ${_l('to binary.', '.')}',
      'answer': _inBase(v, toHex ? 16 : 2),
      'check': 'word',
      'hint': _l('Each hex digit is exactly 4 bits: group the bits in fours from the right.', 'Bawat hex digit ay eksaktong 4 bits: pagsama-samahin ang bits nang tig-apat mula sa kanan.'),
      'why': '${_inBase(v, 2)}₂ = ${_inBase(v, 16)}₁₆ (= $v)',
    };
  }
  // Binary arithmetic.
  final a = _in(5, 500), b = _in(5, 500), add = _rng.nextBool() || a < b, v = add ? a + b : a - b;
  return {
    'q': '${_l('Work out in binary', 'Kalkulahin sa binary')}: ${_inBase(a, 2)} ${add ? '+' : '−'} ${_inBase(b, 2)}',
    'answer': _inBase(v, 2),
    'check': 'word',
    'hint': add ? _l('1 + 1 = 10: write 0, carry 1.', '1 + 1 = 10: isulat ang 0, i-carry ang 1.') : _l('0 − 1: borrow from the next place (10 − 1 = 1).', '0 − 1: humiram sa susunod na place (10 − 1 = 1).'),
    'why': '$a ${add ? '+' : '−'} $b = $v = ${_inBase(v, 2)}₂',
  };
}

// ----- Modular arithmetic -----
Map? _modular(int level) {
  if (level == 1) {
    final a = _in(-500, 9999), n = _in(2, 60), r = a % n;
    return {
      'q': '${_l('Find', 'Hanapin ang')} ${a < 0 ? '(${_r(a).show})' : a} mod $n.',
      'answer': '$r',
      'check': 'exact',
      'hint': _l('The remainder after dividing by $n, from 0 to ${n - 1} (also for negative numbers).', 'Ang remainder pagkatapos i-divide sa $n, mula 0 hanggang ${n - 1} (pati sa negative).'),
      'why': '${_r(a).show} = $n × ${_r((a - r) ~/ n).show} + $r  →  $r',
    };
  }
  if (level == 2) {
    final a = _in(2, 99), e = _in(5, 400), n = _in(3, 60), r = _powMod(a, e, n);
    return {
      'q': '${_l('Find', 'Hanapin ang')} $a^$e mod $n.',
      'answer': '$r',
      'check': 'exact',
      'hint': _l('Square and reduce mod n at each step, so the numbers stay small.', 'I-square at i-reduce mod n bawat step, para manatiling maliit ang numero.'),
      'why': '${_l('Repeated squaring mod', 'Paulit-ulit na squaring mod')} $n: $a^$e ≡ $r (mod $n)',
    };
  }
  final n = _pick(const [7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97]), a = _in(2, n - 1);
  final inv = _powMod(a, n - 2, n); // Fermat: a^(p−2) is the inverse mod a prime p
  if (_rng.nextBool()) {
    return {
      'q': '${_l('Find the inverse of', 'Hanapin ang inverse ng')} $a ${_l('mod', 'mod')} $n (${_l('a number from 1 to', 'numero mula 1 hanggang')} ${n - 1}).',
      'answer': '$inv',
      'check': 'exact',
      'hint': _l('Find x with a·x ≡ 1 (mod n): the extended Euclidean algorithm, or try multiples.', 'Hanapin ang x na a·x ≡ 1 (mod n): extended Euclidean algorithm, o subukan ang multiples.'),
      'why': '$a × $inv = ${a * inv} = $n × ${a * inv ~/ n} + 1  →  $inv',
    };
  }
  final b = _in(1, n - 1), x = b * inv % n;
  return {
    'q': '${_l('Solve', 'Lutasin ang')} ${a}x ≡ $b (mod $n) ${_l('for x from 0 to', 'para sa x mula 0 hanggang')} ${n - 1}.',
    'answer': '$x',
    'check': 'exact',
    'hint': _l('Multiply both sides by the inverse of $a mod $n.', 'I-multiply ang dalawang panig sa inverse ng $a mod $n.'),
    'why': '$a⁻¹ ≡ $inv (mod $n)\nx ≡ $b × $inv = ${b * inv} ≡ $x (mod $n)',
  };
}

// ----- GCD and LCM -----
Map? _gcdLcm(int level) {
  if (level < 3) {
    final g = _in(1, level == 1 ? 15 : 60), a = g * _in(2, level == 1 ? 20 : 90), b = g * _in(2, level == 1 ? 20 : 90);
    if (a == b) return null;
    final gcd = _gcd(a, b), lcm = a ~/ gcd * b, askLcm = _rng.nextBool();
    final steps = <String>[];
    var x = max(a, b), y = min(a, b);
    while (y != 0) {
      steps.add('$x = $y × ${x ~/ y} + ${x % y}');
      final rest = x % y;
      x = y;
      y = rest;
    }
    return {
      'q': '${_l('Find the', 'Hanapin ang')} ${askLcm ? 'LCM' : 'GCD'} ${_l('of', 'ng')} $a ${_l('and', 'at')} $b.',
      'answer': '${askLcm ? lcm : gcd}',
      'check': 'exact',
      'hint': askLcm ? 'LCM = a × b ÷ GCD' : _l('Euclid: divide, keep the remainder, repeat until it is 0.', 'Euclid: i-divide, itabi ang remainder, ulitin hanggang 0.'),
      'why': '${steps.join('\n')}\nGCD = $gcd${askLcm ? '\nLCM = $a × $b ÷ $gcd = $lcm' : ''}',
    };
  }
  final nums = [for (var i = 0; i < 3; i++) _in(2, 60)], askLcm = _rng.nextBool();
  final gcd = _gcd(_gcd(nums[0], nums[1]), nums[2]), lcm = _lcm(_lcm(nums[0], nums[1]), nums[2]);
  return {
    'q': '${_l('Find the', 'Hanapin ang')} ${askLcm ? 'LCM' : 'GCD'} ${_l('of', 'ng')} ${nums.join(', ')}.',
    'answer': '${askLcm ? lcm : gcd}',
    'check': 'exact',
    'hint': askLcm ? _l('LCM(a, b, c) = LCM(LCM(a, b), c)', 'LCM(a, b, c) = LCM(LCM(a, b), c)') : _l('GCD(a, b, c) = GCD(GCD(a, b), c)', 'GCD(a, b, c) = GCD(GCD(a, b), c)'),
    'why': askLcm
        ? 'LCM(${nums[0]}, ${nums[1]}) = ${_lcm(nums[0], nums[1])}; LCM(${_lcm(nums[0], nums[1])}, ${nums[2]}) = $lcm'
        : 'GCD(${nums[0]}, ${nums[1]}) = ${_gcd(nums[0], nums[1])}; GCD(${_gcd(nums[0], nums[1])}, ${nums[2]}) = $gcd',
  };
}

// ----- Graphs -----
Map? _graphs(int level) {
  if (level == 1) {
    if (_rng.nextBool()) {
      final n = _in(3, 60);
      return {
        'q': '${_l('How many edges does the complete graph', 'Ilang edge mayroon ang complete graph na')} K$n ${_l('have?', '?')}',
        'answer': '${n * (n - 1) ~/ 2}',
        'check': 'exact',
        'hint': _l('Every pair of vertices is joined once: n(n − 1)/2.', 'Bawat pares ng vertex ay pinagdugtong nang isang beses: n(n − 1)/2.'),
        'why': '$n × ${n - 1} / 2 = ${n * (n - 1) ~/ 2}',
      };
    }
    final count = _in(4, 8), degrees = [for (var i = 0; i < count; i++) _in(1, 7)];
    if (degrees.reduce((a, b) => a + b).isOdd) degrees[0]++;
    final sum = degrees.reduce((a, b) => a + b);
    return {
      'q': '${_l('A graph has vertices of degrees', 'Ang graph ay may mga vertex na may degree na')} ${degrees.join(', ')}. ${_l('How many edges does it have?', 'Ilang edge mayroon ito?')}',
      'answer': '${sum ~/ 2}',
      'check': 'exact',
      'hint': _l('Handshake lemma: the degrees add up to twice the edges.', 'Handshake lemma: ang sum ng degrees ay doble ng edges.'),
      'why': '${degrees.join(' + ')} = $sum = 2E  →  E = ${sum ~/ 2}',
    };
  }
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final n = _in(3, 40), k = _in(2, n - 1);
        if ((n * k).isOdd) return null;
        return {
          'q': '${_l('A', 'Ang')} $k-regular ${_l('graph has', 'na graph ay may')} $n ${_l('vertices. How many edges does it have?', 'na vertex. Ilang edge mayroon ito?')}',
          'answer': '${n * k ~/ 2}',
          'check': 'exact',
          'hint': _l('Every vertex has degree k, so 2E = n·k.', 'Bawat vertex ay may degree na k, kaya 2E = n·k.'),
          'why': '2E = $n × $k = ${n * k}  →  E = ${n * k ~/ 2}',
        };
      case 1:
        final m = _in(1, 30), n = _in(1, 30);
        return {
          'q': '${_l('How many edges does the complete bipartite graph', 'Ilang edge mayroon ang complete bipartite graph na')} K($m, $n) ${_l('have?', '?')}',
          'answer': '${m * n}',
          'check': 'exact',
          'hint': _l('Every vertex on one side joins every vertex on the other: m × n.', 'Bawat vertex sa isang panig ay dugtong sa bawat vertex sa kabila: m × n.'),
          'why': '$m × $n = ${m * n}',
        };
      default:
        final e = _in(3, 200);
        return {
          'q': '${_l('A tree has', 'Ang tree ay may')} $e ${_l('edges. How many vertices does it have?', 'na edge. Ilang vertex mayroon ito?')}',
          'answer': '${e + 1}',
          'check': 'exact',
          'hint': _l('A tree with n vertices has n − 1 edges.', 'Ang tree na may n vertex ay may n − 1 edge.'),
          'why': 'V = E + 1 = ${e + 1}',
        };
    }
  }
  if (_rng.nextBool()) {
    // Euler's formula for connected planar graphs.
    final v = _in(4, 60), f = _in(2, 60), e = v + f - 2, ask = _in(0, 2);
    final shown = [if (ask != 0) 'V = $v', if (ask != 1) 'E = $e', if (ask != 2) 'F = $f'].join(', ');
    return {
      'q': '${_l('A connected planar graph has', 'Ang connected planar graph ay may')} $shown. ${_l('Find', 'Hanapin ang')} ${['V', 'E', 'F'][ask]}.',
      'answer': '${[v, e, f][ask]}',
      'check': 'exact',
      'hint': "Euler: V − E + F = 2",
      'why': '$v − $e + $f = 2  →  ${['V', 'E', 'F'][ask]} = ${[v, e, f][ask]}',
    };
  }
  // How many edges must go to make a connected graph a spanning tree.
  final v = _in(4, 200), e = _in(v, v * 3);
  return {
    'q': '${_l('A connected graph has', 'Ang connected graph ay may')} $v ${_l('vertices and', 'na vertex at')} $e ${_l('edges. How many edges must be removed to leave a spanning tree?', 'na edge. Ilang edge ang dapat alisin para maiwan ang spanning tree?')}',
    'answer': '${e - (v - 1)}',
    'check': 'exact',
    'hint': _l('A spanning tree keeps all n vertices and n − 1 edges.', 'Ang spanning tree ay may lahat ng n vertex at n − 1 edge.'),
    'why': '$e − ($v − 1) = ${e - (v - 1)}',
  };
}

// ----- Recurrence relations -----
Map? _recurrence(int level) {
  if (level == 1) {
    final c = _nz(-3, 4), d = _in(-9, 9), a0 = _in(-5, 9), n = _in(3, 6);
    var a = a0;
    final terms = ['a₀ = $a0'];
    for (var i = 1; i <= n; i++) {
      a = c * a + d;
      terms.add('a${_sub(i)} = $a');
    }
    return {
      'q': '${_l('If', 'Kung')} a₀ = $a0 ${_l('and', 'at')} aₙ = ${_sum([(_r(c), 'aₙ₋₁'), (_r(d), '')])}, ${_l('find', 'hanapin ang')} a${_sub(n)}.',
      'answer': '$a',
      'check': 'exact',
      'hint': _l('Work forward one term at a time.', 'Umusad nang isang term sa bawat pagkakataon.'),
      'why': terms.join(', '),
    };
  }
  final r1 = _nz(-9, 9), r2 = _nz(-9, 9), p = r1 + r2, q = -r1 * r2, a0 = _in(-5, 9), a1 = _in(-5, 9);
  if (level == 2) {
    final n = _in(4, 7), terms = [a0, a1];
    for (var i = 2; i <= n; i++) {
      terms.add(p * terms[i - 1] + q * terms[i - 2]);
    }
    return {
      'q': '${_l('If', 'Kung')} a₀ = $a0, a₁ = $a1 ${_l('and', 'at')} aₙ = ${_sum([(_r(p), 'aₙ₋₁'), (_r(q), 'aₙ₋₂')])}, ${_l('find', 'hanapin ang')} a${_sub(n)}.',
      'answer': '${terms[n]}',
      'check': 'exact',
      'hint': _l('Each term uses the two before it.', 'Bawat term ay gumagamit ng dalawang nauna.'),
      'why': [for (var i = 0; i <= n; i++) 'a${_sub(i)} = ${terms[i]}'].join(', '),
    };
  }
  if (_rng.nextBool()) {
    // A later term: small roots so the numbers stay readable.
    final s1 = _nz(-3, 3), s2 = _nz(-3, 3), n = _in(8, 12), terms = [a0, a1];
    for (var i = 2; i <= n; i++) {
      terms.add((s1 + s2) * terms[i - 1] - s1 * s2 * terms[i - 2]);
    }
    return {
      'q': '${_l('If', 'Kung')} a₀ = $a0, a₁ = $a1 ${_l('and', 'at')} aₙ = ${_sum([(_r(s1 + s2), 'aₙ₋₁'), (_r(-s1 * s2), 'aₙ₋₂')])}, ${_l('find', 'hanapin ang')} a${_sub(n)}.',
      'answer': '${terms[n]}',
      'check': 'exact',
      'hint': _l('Work forward, or use the closed form A·r₁ⁿ + B·r₂ⁿ from the characteristic roots.', 'Umusad, o gamitin ang closed form na A·r₁ⁿ + B·r₂ⁿ mula sa characteristic roots.'),
      'why': [for (var i = 0; i <= n; i++) 'a${_sub(i)} = ${terms[i]}'].join(', '),
    };
  }
  if (p == 0 && q == 0) return null;
  return {
    'q': '${_l('Find the roots of the characteristic equation of', 'Hanapin ang roots ng characteristic equation ng')} aₙ = ${_sum([(_r(p), 'aₙ₋₁'), (_r(q), 'aₙ₋₂')])}. ${_l('(give both)', '(ibigay pareho)')}',
    'answer': '$r1, $r2',
    'check': 'set',
    'hint': _l('Put aₙ = rⁿ: r² = p·r + q, then solve the quadratic.', 'Ilagay ang aₙ = rⁿ: r² = p·r + q, tapos lutasin ang quadratic.'),
    'why': '${_sum([(_r(1), 'r²'), (_r(-p), 'r'), (_r(-q), '')])} = 0  →  ${_bracketR(r1)}${_bracketR(r2)} = 0  →  r = $r1, $r2\n'
        'aₙ = A(${_r(r1).show})ⁿ + B(${_r(r2).show})ⁿ',
  };
}

String _bracketR(int r) => '(r ${r < 0 ? '+' : '−'} ${r.abs()})';

// ----- The binomial theorem -----
Map? _binomialTheorem(int level) {
  if (level == 1) {
    final n = _in(2, 25), k = _in(0, n);
    return {
      'q': k == 0
          ? '${_l('Find the constant term (the term with no x) in', 'Hanapin ang constant term (term na walang x) sa')} (x + 1)^$n.'
          : '${_l('Find the coefficient of', 'Hanapin ang coefficient ng')} ${k == 1 ? 'x' : 'x^$k'} ${_l('in', 'sa')} (x + 1)^$n.',
      'answer': '${_choose(n, k)}',
      'check': 'exact',
      'hint': _l('The coefficient of xᵏ in (x + 1)ⁿ is C(n, k).', 'Ang coefficient ng xᵏ sa (x + 1)ⁿ ay C(n, k).'),
      'why': 'C($n, $k) = ${_choose(n, k)}',
    };
  }
  if (level == 2) {
    final a = _nz(-5, 5), b = _nz(-5, 5), n = _in(2, 10), k = _in(0, n);
    final v = _choose(n, k) * pow(a, k).toInt() * pow(b, n - k).toInt();
    return {
      'q': k == 0
          ? '${_l('Find the constant term (the term with no x) in', 'Hanapin ang constant term (term na walang x) sa')} (${_sum([(_r(a), 'x'), (_r(b), '')])})^$n.'
          : '${_l('Find the coefficient of', 'Hanapin ang coefficient ng')} ${k == 1 ? 'x' : 'x^$k'} ${_l('in', 'sa')} (${_sum([(_r(a), 'x'), (_r(b), '')])})^$n.',
      'answer': '$v',
      'check': 'exact',
      'hint': _l('Term: C(n, k)(ax)ᵏ bⁿ⁻ᵏ.', 'Term: C(n, k)(ax)ᵏ bⁿ⁻ᵏ.'),
      'why': 'C($n, $k) × (${_r(a).show})^$k × (${_r(b).show})^${n - k} = ${_choose(n, k)} × ${pow(a, k)} × ${pow(b, n - k)} = $v',
    };
  }
  // The term with no x in (a·x^p + b/x^q)^n: x^(p(n−k) − qk) = x⁰, so k = pn / (p + q).
  final p = _in(1, 3), q = _in(1, 3), a = _nz(-4, 4), b = _nz(-4, 4), n = _in(2, 12);
  if (p * n % (p + q) != 0) return null;
  final k = p * n ~/ (p + q), v = _choose(n, k) * pow(a, n - k).toInt() * pow(b, k).toInt();
  String part(int c, String body) => c == 1 ? body : c == -1 ? '−$body' : '$c$body';
  return {
    'q': '${_l('Find the term with no x in', 'Hanapin ang term na walang x sa')} (${part(a, _px(p))} ${b < 0 ? '−' : '+'} ${b.abs()}/${_px(q)})^$n.',
    'answer': '$v',
    'check': 'exact',
    'hint': _l('In term k the power of x is p(n − k) − qk; set it to 0.', 'Sa term k ang power ng x ay p(n − k) − qk; gawing 0.'),
    'why': '$p($n − k) − ${q}k = 0  →  k = $k\nC($n, $k) × (${_r(a).show})^${n - k} × (${_r(b).show})^$k = $v',
  };
}
