part of 'algebra.dart';

// ----- Numerical methods, part IV (Nov 29): Newton-Raphson, secant, interpolation, trapezoidal and Simpson's
// rule. Made from random parts like the other packs; a numerical methods module still gets its own false position,
// bisection, Jacobi and successive substitution problems first (packItems).

double _d(Rat r) => r.n / r.d;
String get _fourDp => _l('to 4 decimal places', 'hanggang 4 decimal places');

// A function with no exact roots, its derivative and a good place to start.
typedef _Fn = ({String text, double Function(double) f, double Function(double) df, double x0});

_Fn _hardFn() {
  switch (_rng.nextInt(4)) {
    case 0:
      final p = _in(1, 9), q = _in(1, 30); // always rising: one real root
      return (text: 'x³ + ${p == 1 ? '' : p}x − $q', f: (x) => x * x * x + p * x - q, df: (x) => 3 * x * x + p, x0: 1);
    case 1:
      final k = _in(1, 10) / 2;
      return (text: 'e^(−x) − ${k == 1 ? '' : _dec(k)}x', f: (x) => exp(-x) - k * x, df: (x) => -exp(-x) - k, x0: 0);
    case 2:
      final k = _in(1, 10) / 2;
      return (text: 'cos(x) − ${k == 1 ? '' : _dec(k)}x', f: (x) => cos(x) - k * x, df: (x) => -sin(x) - k, x0: 0.5);
    default:
      final k = _in(2, 30) / 2;
      return (text: 'ln(x) + x − ${_dec(k)}', f: (x) => log(x) + x - k, df: (x) => 1 / x + 1, x0: 1);
  }
}

// Newton's steps from x0 until two are within 0.0001 (and a few more, so the 4th place is settled).
List<double>? _newtonSteps(double Function(double) f, double Function(double) df, double x0) {
  final xs = [x0];
  for (var k = 0; k < 50; k++) {
    final x = xs.last, slope = df(x);
    if (slope == 0 || !slope.isFinite) return null;
    xs.add(x - f(x) / slope);
    if (!xs.last.isFinite) return null;
    if ((xs.last - x).abs() < 1e-10) return xs;
  }
  return null;
}

List<double>? _secantSteps(double Function(double) f, double x0, double x1) {
  final xs = [x0, x1];
  for (var k = 0; k < 60; k++) {
    final a = xs[xs.length - 2], b = xs.last, fa = f(a), fb = f(b);
    if (fb == fa) return (fb.abs() < 1e-12) ? xs : null;
    xs.add(b - fb * (b - a) / (fb - fa));
    if (!xs.last.isFinite) return null;
    if ((xs.last - b).abs() < 1e-10) return xs;
  }
  return null;
}

// The steps shown in the solution: until two in a row agree to 4 places.
String _stepsText(List<double> xs, int first) {
  final shown = <String>[];
  for (var i = first; i < xs.length; i++) {
    shown.add('x${_sub(i)} = ${_dec(xs[i], 6)}');
    if (i > first && (xs[i] - xs[i - 1]).abs() < 1e-5) break;
  }
  return shown.join('\n');
}

String _sub(int i) => '$i'.split('').map((c) => '₀₁₂₃₄₅₆₇₈₉'[int.parse(c)]).join();

// ----- Newton-Raphson -----
Map? _newtonRaphson(int level) {
  final hint = _l("x₍ₙ₊₁₎ = xₙ − f(xₙ) / f'(xₙ)", "x₍ₙ₊₁₎ = xₙ − f(xₙ) / f'(xₙ)");
  if (level == 1) {
    final c = _randPoly(_in(2, 3), 6), d = _deriv(c), x0 = _r(_in(-4, 4)), slope = _at(d, x0);
    if (slope.isZero) return null;
    final x1 = x0 - _at(c, x0) / slope;
    return {
      'q': "${_l('Do one step of Newton\'s method on', 'Gumawa ng isang step ng Newton\'s method sa')} f(x) = ${_poly(c)} ${_l('from', 'mula sa')} x₀ = ${x0.show}. ${_l('What is', 'Ano ang')} x₁? ($_fourDp)",
      'answer': _dec(_d(x1), 4),
      'hint': hint,
      'why': "f'(x) = ${_poly(d)}\nf(${x0.show}) = ${_at(c, x0).show}, f'(${x0.show}) = ${slope.show}\n"
          'x₁ = ${x0.show} − (${_at(c, x0).show}) / (${slope.show}) = ${_dec(_d(x1), 4)}',
    };
  }
  if (level == 2) {
    // Square and cube roots, the classic use.
    final cube = _rng.nextBool(), n = cube ? _in(2, 400) : _in(2, 600), root = pow(n, cube ? 1 / 3 : 1 / 2).toDouble();
    if ((root - root.round()).abs() < 1e-9) return null;
    final x0 = root.round().toDouble(), p = cube ? 3 : 2;
    final xs = _newtonSteps((x) => (pow(x, p) - n).toDouble(), (x) => p * pow(x, p - 1).toDouble(), x0)!;
    return {
      'q': "${_l('Use Newton\'s method on', 'Gamitin ang Newton\'s method sa')} f(x) = x${cube ? '³' : '²'} − $n ${_l('from', 'mula sa')} x₀ = ${_dec(x0)} ${_l('to find', 'para hanapin ang')} ${cube ? '∛' : '√'}$n ($_fourDp).",
      'answer': _dec(xs.last, 4),
      'hint': cube ? 'x₍ₙ₊₁₎ = xₙ − (xₙ³ − $n) / (3xₙ²)' : 'x₍ₙ₊₁₎ = xₙ − (xₙ² − $n) / (2xₙ) = (xₙ + $n/xₙ) / 2',
      'why': '${_stepsText(xs, 1)}\n${cube ? '∛' : '√'}$n ≈ ${_dec(xs.last, 4)}',
    };
  }
  final g = _hardFn(), xs = _newtonSteps(g.f, g.df, g.x0);
  if (xs == null || g.f(xs.last).abs() > 1e-9) return null;
  return {
    'q': "${_l('Use Newton\'s method to find the root of', 'Gamitin ang Newton\'s method para hanapin ang root ng')} f(x) = ${g.text}, ${_l('starting at', 'simula sa')} x₀ = ${_dec(g.x0)} ($_fourDp).",
    'answer': _dec(xs.last, 4),
    'hint': '$hint ${_l('(radians for cos)', '(radians para sa cos)')}',
    'why': '${_stepsText(xs, 1)}\n${_l('Root', 'Root')} ≈ ${_dec(xs.last, 4)}',
  };
}

// ----- Secant method -----
Map? _secant(int level) {
  const hint = 'x₍ₙ₊₁₎ = xₙ − f(xₙ)(xₙ − xₙ₋₁) / (f(xₙ) − f(xₙ₋₁))';
  if (level == 1) {
    final c = _randPoly(_in(2, 3), 6), x0 = _r(_in(-4, 3)), x1 = x0 + _r(_in(1, 3)), f0 = _at(c, x0), f1 = _at(c, x1);
    if (f0 == f1) return null;
    final x2 = x1 - f1 * (x1 - x0) / (f1 - f0);
    return {
      'q': '${_l('Do one step of the secant method on', 'Gumawa ng isang step ng secant method sa')} f(x) = ${_poly(c)} ${_l('with', 'gamit ang')} x₀ = ${x0.show} ${_l('and', 'at')} x₁ = ${x1.show}. ${_l('What is', 'Ano ang')} x₂? ($_fourDp)',
      'answer': _dec(_d(x2), 4),
      'hint': hint,
      'why': 'f(${x0.show}) = ${f0.show}, f(${x1.show}) = ${f1.show}\n'
          'x₂ = ${x1.show} − (${f1.show})(${(x1 - x0).show}) / (${(f1 - f0).show}) = ${_dec(_d(x2), 4)}',
    };
  }
  if (level == 2) {
    final n = _in(2, 600), root = sqrt(n);
    if (root == root.roundToDouble()) return null;
    final x0 = root.floor().toDouble(), xs = _secantSteps((x) => x * x - n, x0, x0 + 1)!;
    return {
      'q': '${_l('Use the secant method on', 'Gamitin ang secant method sa')} f(x) = x² − $n ${_l('with', 'gamit ang')} x₀ = ${_dec(x0)} ${_l('and', 'at')} x₁ = ${_dec(x0 + 1)} ${_l('to find', 'para hanapin ang')} √$n ($_fourDp).',
      'answer': _dec(xs.last, 4),
      'hint': hint,
      'why': '${_stepsText(xs, 2)}\n√$n ≈ ${_dec(xs.last, 4)}',
    };
  }
  final g = _hardFn(), xs = _secantSteps(g.f, g.x0, g.x0 + 1);
  if (xs == null || g.f(xs.last).abs() > 1e-9) return null;
  return {
    'q': '${_l('Use the secant method to find the root of', 'Gamitin ang secant method para hanapin ang root ng')} f(x) = ${g.text}, ${_l('with', 'gamit ang')} x₀ = ${_dec(g.x0)} ${_l('and', 'at')} x₁ = ${_dec(g.x0 + 1)} ($_fourDp).',
    'answer': _dec(xs.last, 4),
    'hint': '$hint ${_l('(radians for cos)', '(radians para sa cos)')}',
    'why': '${_stepsText(xs, 2)}\n${_l('Root', 'Root')} ≈ ${_dec(xs.last, 4)}',
  };
}

// ----- Interpolation -----
Rat _lagrange(List<Rat> xs, List<Rat> ys, Rat x) {
  var sum = _r(0);
  for (var i = 0; i < xs.length; i++) {
    var term = ys[i];
    for (var j = 0; j < xs.length; j++) {
      if (j != i) term = term * (x - xs[j]) / (xs[i] - xs[j]);
    }
    sum = sum + term;
  }
  return sum;
}

String _points(List<Rat> xs, List<Rat> ys) => [for (var i = 0; i < xs.length; i++) 'f(${xs[i].show}) = ${ys[i].show}'].join(', ');

Map? _interpolation(int level) {
  if (level == 1) {
    final x0 = _in(0, 20), h = _in(1, 10), y0 = _in(-50, 50), y1 = _in(-50, 50), at = _r(x0 * 10 + _in(1, 10 * h - 1), 10);
    if (at.whole) return null;
    final xs = [_r(x0), _r(x0 + h)], ys = [_r(y0), _r(y1)], v = _lagrange(xs, ys, at);
    return {
      'q': '${_points(xs, ys)}. ${_l('Estimate', 'Tantiyahin ang')} f(${_dec(_d(at), 1)}) ${_l('by linear interpolation', 'gamit ang linear interpolation')} ($_fourDp).',
      'answer': _dec(_d(v), 4),
      'hint': 'f(x) ≈ y₀ + (y₁ − y₀)(x − x₀) / (x₁ − x₀)',
      'why': '${ys[0].show} + (${(ys[1] - ys[0]).show})(${_dec(_d(at - xs[0]), 1)}) / $h = ${_dec(_d(v), 4)}',
    };
  }
  final n = level == 2 ? 3 : 4, start = _in(-3, 5), gaps = [for (var i = 1; i < n; i++) _in(1, 3)];
  final xs = [_r(start)];
  for (final g in gaps) {
    xs.add(xs.last + _r(g));
  }
  final ys = [for (var i = 0; i < n; i++) _r(_in(-20, 20))];
  if (level == 3 && _rng.nextBool()) {
    // Newton's divided difference f[x₀, x₁, x₂]
    final d01 = (ys[1] - ys[0]) / (xs[1] - xs[0]), d12 = (ys[2] - ys[1]) / (xs[2] - xs[1]), v = (d12 - d01) / (xs[2] - xs[0]);
    return {
      'q': '${_points(xs.sublist(0, 3), ys.sublist(0, 3))}. ${_l('Find the divided difference', 'Hanapin ang divided difference')} f[x₀, x₁, x₂].',
      'answer': '$v',
      'hint': 'f[x₀, x₁] = (f₁ − f₀)/(x₁ − x₀); f[x₀, x₁, x₂] = (f[x₁, x₂] − f[x₀, x₁]) / (x₂ − x₀)',
      'why': 'f[x₀, x₁] = ${d01.show}, f[x₁, x₂] = ${d12.show}\nf[x₀, x₁, x₂] = (${d12.show} − ${_times(d01)}) / ${(xs[2] - xs[0]).show} = ${v.show}',
    };
  }
  // Somewhere inside the table, not on a given point.
  final at = xs[0] + _r(_in(1, 2 * (_d(xs.last - xs[0]) ~/ 1) - 1), 2);
  if (xs.contains(at)) return null;
  final v = _lagrange(xs, ys, at);
  return {
    'q': '${_points(xs, ys)}. ${_l('Use the Lagrange interpolating polynomial to estimate', 'Gamitin ang Lagrange interpolating polynomial para tantiyahin ang')} f(${_dec(_d(at), 1)}) ($_fourDp).',
    'answer': _dec(_d(v), 4),
    'hint': _l('P(x) = Σ yᵢ · Lᵢ(x), with Lᵢ(x) = Π (x − xⱼ)/(xᵢ − xⱼ) over j ≠ i.', 'P(x) = Σ yᵢ · Lᵢ(x), kung saan Lᵢ(x) = Π (x − xⱼ)/(xᵢ − xⱼ) sa j ≠ i.'),
    'why': [
      for (var i = 0; i < n; i++)
        'L${_sub(i)}(${_dec(_d(at), 1)}) = ${_dec(_d(_lagrange(xs, [for (var j = 0; j < n; j++) _r(j == i ? 1 : 0)], at)), 4)}',
      'P(${_dec(_d(at), 1)}) = ${_dec(_d(v), 4)}',
    ].join('\n'),
  };
}

// ----- Trapezoidal and Simpson's rule -----
// Simpson needs an even number of strips.
double _rule(bool simpson, double Function(double) f, double a, double b, int n) {
  final h = (b - a) / n;
  var s = f(a) + f(b);
  for (var i = 1; i < n; i++) {
    s += (simpson ? (i.isOdd ? 4 : 2) : 2) * f(a + i * h);
  }
  return s * h / (simpson ? 3 : 2);
}

Map? _numIntegration(int level) {
  final simpson = level == 2 || (level == 3 && _rng.nextBool());
  final name = simpson ? _l("Simpson's 1/3 rule", "Simpson's 1/3 rule") : _l('the trapezoidal rule', 'trapezoidal rule');
  final hint = simpson ? '(h/3)[y₀ + 4y₁ + 2y₂ + 4y₃ + … + yₙ]' : '(h/2)[y₀ + 2y₁ + 2y₂ + … + yₙ]';
  if (level < 3) {
    if (level == 2 && _rng.nextBool()) {
      // Readings from a table: a car's speed every few seconds; the distance is the area under it.
      final n = _pick(const [4, 6, 8]), h = _in(1, 10), speeds = [for (var i = 0; i <= n; i++) _in(0, 40)];
      final v = _rule(true, (x) => speeds[(x / h).round()].toDouble(), 0, (n * h).toDouble(), n);
      return {
        'q': '${_l('A car\'s speed (m/s) is read every', 'Ang bilis ng kotse (m/s) ay binabasa bawat')} $h s: ${speeds.join(', ')}. '
            '${_l('Estimate the distance it went, in m, with', 'Tantiyahin ang layo na narating nito, sa m, gamit ang')} $name ($_twoDp).',
        'answer': _dec(v),
        'hint': '$hint, h = $h',
        'why': '($h/3)[${[for (var i = 0; i <= n; i++) i == 0 || i == n ? '${speeds[i]}' : '${i.isOdd ? 4 : 2}(${speeds[i]})'].join(' + ')}] = ${_dec(v)} m',
      };
    }
    final c = _randPoly(_in(2, level == 2 ? 4 : 3), 5), a = _in(-2, 2), b = a + _in(1, 4);
    final n = simpson ? _pick(const [2, 4, 6]) : _in(2, 6), h = _r(b - a, n);
    final ys = [for (var i = 0; i <= n; i++) _at(c, _r(a) + h * _r(i))];
    var s = ys.first + ys.last;
    for (var i = 1; i < n; i++) {
      s = s + ys[i] * _r(simpson ? (i.isOdd ? 4 : 2) : 2);
    }
    final v = s * h / _r(simpson ? 3 : 2);
    return {
      'q': '${_l('Estimate', 'Tantiyahin ang')} ∫ ${_l('from', 'mula')} $a ${_l('to', 'hanggang')} $b ${_l('of', 'ng')} (${_poly(c)}) dx ${_l('with', 'gamit ang')} $name, n = $n ($_fourDp).',
      'answer': _dec(_d(v), 4),
      'hint': '$hint, h = (b − a)/n',
      'why': 'h = ${h.show}\ny = ${ys.map((y) => y.show).join(', ')}\n≈ ${_dec(_d(v), 4)}',
    };
  }
  // Integrals with no easy antiderivative: the reason these rules exist.
  final k = _in(1, 9), b = _in(1, 3), n = _pick(const [2, 4, 6, 8]);
  final (String text, double Function(double) f) = switch (_rng.nextInt(4)) {
    0 => ('1 / (1 + ${_term(_r(k), 'x²')})', (double x) => 1 / (1 + k * x * x)),
    1 => ('√(1 + ${_term(_r(k), 'x³')})', (double x) => sqrt(1 + k * x * x * x)),
    2 => ('e^(−${_term(_r(k), 'x²')})', (double x) => exp(-k * x * x)),
    _ => ('sin(${_term(_r(k), 'x²')})', (double x) => sin(k * x * x)),
  };
  final v = _rule(simpson, f, 0, b.toDouble(), n), h = b / n;
  return {
    'q': '${_l('Estimate', 'Tantiyahin ang')} ∫ ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} $b ${_l('of', 'ng')} $text dx ${_l('with', 'gamit ang')} $name, n = $n ($_fourDp).',
    'answer': _dec(v, 4),
    'hint': '$hint, h = $b/$n',
    'why': 'h = ${_dec(h, 4)}\ny = ${[for (var i = 0; i <= n; i++) _dec(f(i * h), 4)].join(', ')}\n≈ ${_dec(v, 4)}',
  };
}
