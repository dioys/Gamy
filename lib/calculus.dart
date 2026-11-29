part of 'algebra.dart';

// ----- Calculus (Nov 29): limits, derivatives, tangent lines, optimization, related rates, antiderivatives,
// definite integrals, volumes. Expression answers are checked by value at sample points, so any correct form
// counts; antiderivatives may differ by a constant ("+ C"). Every level mixes several kinds of problem built from
// random parts (the no-repeat rule).

String _px(int n) => switch (n) { 0 => '', 1 => 'x', 2 => 'x²', 3 => 'x³', _ => 'x^$n' };
// Coefficients by power (c[0] + c[1]x + …), written highest power first.
String _poly(List<Rat> c) => _sum([for (var i = c.length - 1; i >= 0; i--) (c[i], _px(i))]);
List<Rat> _randPoly(int degree, [int big = 9]) => [for (var i = 0; i <= degree; i++) i == degree ? _r(_nz(-big, big)) : _r(_in(-big, big))];
List<Rat> _deriv(List<Rat> c) => [for (var i = 1; i < c.length; i++) c[i] * _r(i)];
List<Rat> _integ(List<Rat> c) => [_r(0), for (var i = 0; i < c.length; i++) c[i] / _r(i + 1)];
Rat _at(List<Rat> c, Rat x) {
  var v = _r(0), p = _r(1);
  for (final k in c) {
    v = v + k * p;
    p = p * x;
  }
  return v;
}

// ----- Limits -----
Map? _limits(int level) {
  if (level == 1) {
    if (_rng.nextBool()) {
      final c = _randPoly(_in(2, 3)), k = _r(_in(-4, 4));
      return {
        'q': '${_l('Find', 'Hanapin ang')} lim (x → ${k.show}) (${_poly(c)}).',
        'answer': '${_at(c, k)}',
        'hint': _l('A polynomial is continuous: just put the number in.', 'Tuloy-tuloy ang polynomial: ilagay lang ang numero.'),
        'why': '${_l('Put in', 'Ilagay ang')} x = ${k.show}: ${_at(c, k).show}',
      };
    }
    final p = _nz(-9, 9), q = _in(-9, 9);
    if (p == q) return null;
    return {
      'q': '${_l('Find', 'Hanapin ang')} lim (x → ${_r(p).show}) (${_x2(_r(1), _r(-(p + q)), _r(p * q))}) / ${_bracket(_r(1), _r(-p))}.',
      'answer': '${p - q}',
      'hint': _l('Putting in the number gives 0/0: factor the top and cancel.', 'Ang paglagay ng numero ay 0/0: i-factor ang itaas at i-cancel.'),
      'why': '${_bracket(_r(1), _r(-p))}${_bracket(_r(1), _r(-q))} / ${_bracket(_r(1), _r(-p))} = ${_sum([(_r(1), 'x'), (_r(-q), '')])}\n'
          '${_l('Put in', 'Ilagay ang')} x = ${_r(p).show}: ${_r(p - q).show}',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final n = _in(1, 4), m = n + _in(-1, 0), top = _randPoly(n), bottom = _randPoly(m);
      final v = n == m ? top[n] / bottom[m] : null; // the top's degree is never smaller here
      if (v == null) return null;
      return {
        'q': '${_l('Find', 'Hanapin ang')} lim (x → ∞) (${_poly(top)}) / (${_poly(bottom)}).',
        'answer': '$v',
        'hint': _l('Same highest power on top and bottom: the limit is the ratio of their leading numbers.', 'Parehong pinakamataas na power sa itaas at ibaba: ang limit ay ratio ng nangungunang numero nila.'),
        'why': '${top[n].show} / ${bottom[m].show} = ${v.show}',
      };
    }
    final p = _nz(-6, 6), q = _in(-6, 6), r = _in(-6, 6);
    if (p == q || p == r || q == r) return null;
    final v = _r(p - q, p - r);
    return {
      'q': '${_l('Find', 'Hanapin ang')} lim (x → ${_r(p).show}) (${_x2(_r(1), _r(-(p + q)), _r(p * q))}) / (${_x2(_r(1), _r(-(p + r)), _r(p * r))}).',
      'answer': '$v',
      'hint': _l('Factor both, cancel the common factor, then put the number in.', 'I-factor pareho, i-cancel ang magkaparehong factor, tapos ilagay ang numero.'),
      'why': '${_bracket(_r(1), _r(-q))} / ${_bracket(_r(1), _r(-r))} ${_l('at', 'sa')} x = ${_r(p).show}: ${_r(p - q).show} / ${_r(p - r).show} = ${v.show}',
    };
  }
  final k = _in(1, 9), m = _in(1, 9);
  switch (_rng.nextInt(3)) {
    case 0:
      return {
        'q': '${_l('Find', 'Hanapin ang')} lim (x → 0) sin(${k}x) / (${m}x).',
        'answer': '${_r(k, m)}',
        'hint': 'lim (u → 0) sin(u)/u = 1',
        'why': 'sin(${k}x)/(${m}x) = ($k/$m) × sin(${k}x)/(${k}x)  →  ${_r(k, m).show}',
      };
    case 1:
      final a = _in(1, 20);
      return {
        'q': '${_l('Find', 'Hanapin ang')} lim (x → 0) (√(x + ${a * a}) − $a) / (${_term(_r(m), 'x')}).',
        'answer': '${_r(1, 2 * a * m)}',
        'hint': _l('Multiply top and bottom by the conjugate √(x + a²) + a.', 'I-multiply ang itaas at ibaba sa conjugate √(x + a²) + a.'),
        'why': '= 1 / ($m(√(x + ${a * a}) + $a))  →  1 / ${2 * a * m}',
      };
    default:
      return {
        'q': '${_l('Find', 'Hanapin ang')} lim (x → 0) (1 − cos(${k}x)) / (${_term(_r(m), 'x²')}).',
        'answer': '${_r(k * k, 2 * m)}',
        'hint': '1 − cos u ≈ u²/2 ${_l('for small u', 'kapag maliit ang u')}',
        'why': '(${k}x)²/2 ÷ ${_term(_r(m), 'x²')} = ${k * k}/${2 * m} = ${_r(k * k, 2 * m).show}',
      };
  }
}

// ----- Derivatives -----
Map? _derivatives(int level) {
  final dfdx = _l('Find the derivative of', 'Hanapin ang derivative ng');
  if (level == 1) {
    final c = _randPoly(_in(2, 5)), d = _deriv(c);
    if (_rng.nextBool()) {
      return {
        'q': '$dfdx f(x) = ${_poly(c)}.',
        'answer': _poly(d),
        'check': 'expr',
        'hint': _l('Power rule: d/dx xⁿ = n·xⁿ⁻¹. Numbers alone become 0.', 'Power rule: d/dx xⁿ = n·xⁿ⁻¹. Ang numero lang ay nagiging 0.'),
        'why': "f'(x) = ${_poly(d)}",
      };
    }
    final k = _r(_in(-3, 3));
    return {
      'q': "${_l('If', 'Kung')} f(x) = ${_poly(c)}, ${_l('find', 'hanapin ang')} f'(${k.show}).",
      'answer': '${_at(d, k)}',
      'hint': _l('Take the derivative, then put the number in.', 'Kunin ang derivative, tapos ilagay ang numero.'),
      'why': "f'(x) = ${_poly(d)}\nf'(${k.show}) = ${_at(d, k).show}",
    };
  }
  final a = _nz(-6, 6), b = _in(-9, 9), c = _nz(-6, 6), d = _in(-9, 9);
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0: // product: (ax + b)(cx² + d)
        final poly = [_r(b * d), _r(a * d), _r(b * c), _r(a * c)];
        return {
          'q': '$dfdx f(x) = (${_sum([(_r(a), 'x'), (_r(b), '')])})(${_sum([(_r(c), 'x²'), (_r(d), '')])}).',
          'answer': _poly(_deriv(poly)),
          'check': 'expr',
          'hint': _l("Product rule: (uv)' = u'v + uv'.", "Product rule: (uv)' = u'v + uv'."),
          'why': "u' = ${_r(a).show}, v' = ${_term(_r(2 * c), 'x')}\nf'(x) = ${_r(a).show}(${_sum([(_r(c), 'x²'), (_r(d), '')])}) + (${_sum([(_r(a), 'x'), (_r(b), '')])})(${_term(_r(2 * c), 'x')}) = ${_poly(_deriv(poly))}",
        };
      case 1: // quotient: (ax + b)/(cx + d)  →  (ad − bc)/(cx + d)²
        if (a * d - b * c == 0) return null;
        final bottom = _sum([(_r(c), 'x'), (_r(d), '')]);
        return {
          'q': '$dfdx f(x) = (${_sum([(_r(a), 'x'), (_r(b), '')])}) / ($bottom).',
          'answer': '${a * d - b * c}/($bottom)²',
          'check': 'expr',
          'hint': _l("Quotient rule: (u/v)' = (u'v − uv') / v².", "Quotient rule: (u/v)' = (u'v − uv') / v²."),
          'why': "(${_r(a).show}($bottom) − (${_sum([(_r(a), 'x'), (_r(b), '')])})(${_r(c).show})) / ($bottom)² = ${a * d - b * c}/($bottom)²",
        };
      default: // chain: (ax + b)^n
        final n = _in(2, 7), inside = _sum([(_r(a), 'x'), (_r(b), '')]);
        return {
          'q': '$dfdx f(x) = ($inside)^$n.',
          'answer': '${n * a}($inside)^${n - 1}',
          'check': 'expr',
          'hint': _l('Chain rule: bring down the power, lower it by 1, then multiply by the inside\'s derivative.', 'Chain rule: ibaba ang power, bawasan ng 1, tapos i-multiply sa derivative ng nasa loob.'),
          'why': '$n($inside)^${n - 1} × ${_r(a).show} = ${n * a}($inside)^${n - 1}',
        };
    }
  }
  final k = _nz(-5, 5), inner = _sum([(_r(a), 'x²'), (_r(b), '')]);
  switch (_rng.nextInt(3)) {
    case 0:
      final fn = _pick(const ['sin', 'cos']);
      return {
        'q': '$dfdx f(x) = $fn($inner).',
        'answer': fn == 'sin' ? '${2 * a}x cos($inner)' : '${-2 * a}x sin($inner)',
        'check': 'expr',
        'hint': fn == 'sin' ? "d/dx sin(u) = cos(u)·u'" : "d/dx cos(u) = −sin(u)·u'",
        'why': "u = $inner, u' = ${_term(_r(2 * a), 'x')}\nf'(x) = ${fn == 'sin' ? '${2 * a}x cos($inner)' : '${-2 * a}x sin($inner)'}",
      };
    case 1:
      return {
        'q': '$dfdx f(x) = e^(${k}x) sin(x).',
        'answer': '$k·e^(${k}x) sin(x) + e^(${k}x) cos(x)',
        'check': 'expr',
        'hint': _l("Product rule with d/dx e^(kx) = k·e^(kx).", "Product rule gamit ang d/dx e^(kx) = k·e^(kx)."),
        'why': "f'(x) = $k·e^(${k}x) sin(x) + e^(${k}x) cos(x)",
      };
    default:
      // Small powers only: e^(5x⁵) is too big to check at x = 3.
      final n = _in(2, 3), j = _nz(-2, 2);
      return {
        'q': '$dfdx f(x) = e^(${_term(_r(j), _px(n))}).',
        'answer': '${j * n}${_px(n - 1)} e^(${_term(_r(j), _px(n))})',
        'check': 'expr',
        'hint': "d/dx e^u = e^u · u'",
        'why': "u' = ${_term(_r(j * n), _px(n - 1))}\nf'(x) = ${j * n}${_px(n - 1)} e^(${_term(_r(j), _px(n))})",
      };
  }
}

// ----- Tangent lines -----
Map? _tangent(int level) {
  final c = _randPoly(_in(2, 3), 6), x0 = _r(_in(-3, 3)), d = _deriv(c), m = _at(d, x0), y0 = _at(c, x0);
  if (level == 1) {
    return {
      'q': '${_l('Find the slope of the tangent line to', 'Hanapin ang slope ng tangent line sa')} y = ${_poly(c)} ${_l('at', 'sa')} x = ${x0.show}.',
      'answer': '$m',
      'hint': _l('The slope of the tangent is the derivative at that x.', 'Ang slope ng tangent ay ang derivative sa x na iyon.'),
      'why': "y' = ${_poly(d)}\ny'(${x0.show}) = ${m.show}",
    };
  }
  if (level == 2) {
    final normal = _rng.nextBool() && !m.isZero, slope = normal ? -_r(1) / m : m;
    final line = _sum([(slope, 'x'), (y0 - slope * x0, '')]);
    return {
      'q': '${_l('Find the equation of the', 'Hanapin ang equation ng')} ${normal ? _l('normal line', 'normal line') : _l('tangent line', 'tangent line')} ${_l('to', 'sa')} y = ${_poly(c)} ${_l('at', 'sa')} x = ${x0.show}. (y = mx + b)',
      'answer': 'y = $line',
      'check': 'expr',
      'hint': normal
          ? _l('The normal is perpendicular to the tangent: its slope is −1 / (tangent slope).', 'Ang normal ay perpendicular sa tangent: ang slope nito ay −1 / (slope ng tangent).')
          : _l('Point (x₀, f(x₀)), slope f\'(x₀): y − y₀ = m(x − x₀).', 'Point (x₀, f(x₀)), slope f\'(x₀): y − y₀ = m(x − x₀).'),
      'why': "${_l('Point', 'Point')} (${x0.show}, ${y0.show}); ${_l('tangent slope', 'slope ng tangent')} ${m.show}${normal ? '; ${_l('normal slope', 'slope ng normal')} ${slope.show}' : ''}\ny = $line",
    };
  }
  // Where is the tangent horizontal? f = x³ − (3/2)(p + q)x² + 3pqx + e, so f' = 3(x − p)(x − q).
  final p = _in(-6, 6), q = _in(-6, 6), e = _in(-9, 9);
  if (p == q || (p + q).isOdd) return null;
  final f = [_r(e), _r(3 * p * q), _r(-3 * (p + q), 2), _r(1)];
  return {
    'q': '${_l('At which x values is the tangent to', 'Sa aling mga x horizontal ang tangent sa')} y = ${_poly(f)} ${_l('horizontal? Give both.', '? Ibigay pareho.')}',
    'answer': '${min(p, q)}, ${max(p, q)}',
    'check': 'set',
    'hint': _l("Horizontal means slope 0: solve y' = 0.", "Horizontal ay slope 0: lutasin ang y' = 0."),
    'why': "y' = ${_poly(_deriv(f))} = 3${_bracket(_r(1), _r(-p))}${_bracket(_r(1), _r(-q))} = 0\nx = $p ${_l('or', 'o')} x = $q",
  };
}

// ----- Optimization (maxima and minima) -----
Map? _optimization(int level) {
  if (level == 1) {
    final p = _in(-6, 6), q = _in(-6, 6), e = _in(-9, 9);
    if (p >= q || (p + q).isOdd) return null;
    final f = [_r(e), _r(3 * p * q), _r(-3 * (p + q), 2), _r(1)], maxAsk = _rng.nextBool();
    return {
      'q': '${_l('At what x does', 'Sa anong x may')} f(x) = ${_poly(f)} ${maxAsk ? _l('have a local maximum?', 'local maximum?') : _l('have a local minimum?', 'local minimum?')}',
      'answer': '${maxAsk ? p : q}',
      'hint': _l("Solve f'(x) = 0, then check: f'' < 0 is a maximum, f'' > 0 a minimum.", "Lutasin ang f'(x) = 0, tapos tingnan: f'' < 0 ay maximum, f'' > 0 ay minimum."),
      'why': "f'(x) = 3${_bracket(_r(1), _r(-p))}${_bracket(_r(1), _r(-q))}  →  x = $p, $q\n"
          "f''(x) = 6x ${-3 * (p + q) < 0 ? '−' : '+'} ${(3 * (p + q)).abs()}: f''($p) < 0 (max), f''($q) > 0 (min)",
    };
  }
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final perimeter = _in(10, 400) * 2, side = perimeter / 4;
        return {
          'q': '${_l('A rectangle has a perimeter of', 'Ang rectangle ay may perimeter na')} $perimeter m. ${_l('What is the largest area it can have, in m²?', 'Ano ang pinakamalaking area nito, sa m²?')} ($_twoDp)',
          'answer': _dec(side * side),
          'hint': _l('Area = x(P/2 − x); set the derivative to 0.', 'Area = x(P/2 − x); gawing 0 ang derivative.'),
          'why': 'A = x(${perimeter ~/ 2} − x), A\' = ${perimeter ~/ 2} − 2x = 0  →  x = ${_dec(side)}\nA = ${_dec(side)}² = ${_dec(side * side)} m²',
        };
      case 1:
        final fence = _in(20, 1000), area = fence * fence / 8;
        return {
          'q': '$fence m ${_l('of fencing encloses a rectangle along a river (no fence on the river side). What is the largest area, in m²?', 'na bakod ang ginamit sa rectangle sa tabi ng ilog (walang bakod sa gilid ng ilog). Ano ang pinakamalaking area, sa m²?')} ($_twoDp)',
          'answer': _dec(area),
          'hint': _l('With two sides x and one side L − 2x: A = x(L − 2x).', 'Dalawang gilid x at isang gilid L − 2x: A = x(L − 2x).'),
          'why': 'A = x($fence − 2x), A\' = $fence − 4x = 0  →  x = ${_dec(fence / 4)}\nA = ${_dec(fence / 4)} × ${_dec(fence / 2)} = ${_dec(area)} m²',
        };
      default:
        final s = _in(4, 300), product = s * s / 4;
        return {
          'q': '${_l('Two positive numbers add up to', 'Ang dalawang positive na numero ay may sum na')} $s. ${_l('What is the largest possible product?', 'Ano ang pinakamalaking posibleng product?')} ($_twoDp)',
          'answer': _dec(product),
          'hint': _l('P = x(S − x); set P\' = 0.', 'P = x(S − x); gawing 0 ang P\'.'),
          'why': 'P = x($s − x), P\' = $s − 2x = 0  →  x = ${_dec(s / 2)}\nP = ${_dec(s / 2)}² = ${_dec(product)}',
        };
    }
  }
  if (_rng.nextBool()) {
    final sheet = _in(6, 120), x = sheet / 6, v = pow(sheet - 2 * x, 2) * x;
    return {
      'q': '${_l('Squares are cut from the corners of a', 'Mga square ang ginupit sa mga sulok ng')} $sheet × $sheet cm ${_l('sheet to fold an open box. What is the largest volume, in cm³?', 'na sheet para tiklupin bilang bukas na kahon. Ano ang pinakamalaking volume, sa cm³?')} ($_twoDp)',
      'answer': _dec(v),
      'hint': _l('V = (L − 2x)²x; the best cut is x = L/6.', 'V = (L − 2x)²x; ang pinakamainam na gupit ay x = L/6.'),
      'why': "V' = (L − 2x)(L − 6x) = 0  →  x = $sheet/6 = ${_dec(x)}\nV = (${_dec(sheet - 2 * x)})² × ${_dec(x)} = ${_dec(v)} cm³",
    };
  }
  final volume = _in(100, 2000), r = pow(volume / (2 * pi), 1 / 3).toDouble();
  return {
    'q': '${_l('A closed can must hold', 'Ang saradong lata ay dapat maglaman ng')} $volume cm³. ${_l('What radius uses the least metal, in cm?', 'Anong radius ang gumagamit ng pinakakaunting metal, sa cm?')} ($_twoDp)',
    'answer': _dec(r),
    'hint': _l('S = 2πr² + 2V/r; S\' = 0 gives r = ∛(V / 2π).', 'S = 2πr² + 2V/r; S\' = 0 ay r = ∛(V / 2π).'),
    'why': 'r = ∛($volume / 2π) = ${_dec(r)} cm',
  };
}

// ----- Related rates -----
Map? _related(int level) {
  if (level == 1) {
    final r = _in(1, 50), dr = _in(1, 20) / 2, rate = 2 * pi * r * dr;
    return {
      'q': '${_l('A circle\'s radius grows at', 'Ang radius ng bilog ay lumalaki ng')} ${_dec(dr)} cm/s. ${_l('How fast is the area growing when r =', 'Gaano kabilis lumalaki ang area kapag r =')} $r cm, ${_l('in cm²/s?', 'sa cm²/s?')} ($_twoDp)',
      'answer': _dec(rate),
      'hint': 'A = πr²  →  dA/dt = 2πr · dr/dt',
      'why': '2π × $r × ${_dec(dr)} = ${_dec(rate)} cm²/s',
    };
  }
  if (level == 2) {
    final r = _in(1, 40), dv = _in(10, 500), dr = dv / (4 * pi * r * r);
    return {
      'q': '${_l('Air is pumped into a balloon at', 'Ang hangin ay pinapasok sa lobo sa')} $dv cm³/s. ${_l('How fast is the radius growing when r =', 'Gaano kabilis lumalaki ang radius kapag r =')} $r cm, ${_l('in cm/s?', 'sa cm/s?')} (${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
      'answer': _dec(dr, 4),
      'hint': 'V = (4/3)πr³  →  dV/dt = 4πr² · dr/dt',
      'why': 'dr/dt = $dv ÷ (4π × $r²) = ${_dec(dr, 4)} cm/s',
    };
  }
  final ladder = _in(5, 30), x = _in(1, ladder - 1), rate = _in(1, 20) / 4, y = sqrt(ladder * ladder - x * x), down = x * rate / y;
  return {
    'q': '${_l('A', 'Ang')} $ladder-m ${_l('ladder leans on a wall. Its foot slides away at', 'na hagdan ay nakasandal sa pader. Ang paanan nito ay dumudulas palayo sa')} ${_dec(rate)} m/s. '
        '${_l('How fast is the top sliding down when the foot is', 'Gaano kabilis bumababa ang itaas kapag ang paanan ay')} $x m ${_l('from the wall, in m/s?', 'mula sa pader, sa m/s?')} ($_twoDp)',
    'answer': _dec(down),
    'hint': _l('x² + y² = L², so x·dx/dt + y·dy/dt = 0.', 'x² + y² = L², kaya x·dx/dt + y·dy/dt = 0.'),
    'why': 'y = √($ladder² − $x²) = ${_dec(y)}\ndy/dt = −$x × ${_dec(rate)} ÷ ${_dec(y)} = −${_dec(down)}  →  ${_dec(down)} m/s ${_l('down', 'pababa')}',
  };
}

// ----- Antiderivatives (indefinite integrals) -----
Map? _integrals(int level) {
  final integ = _l('Find the antiderivative (indefinite integral)', 'Hanapin ang antiderivative (indefinite integral)');
  if (level == 1) {
    final c = _randPoly(_in(1, 4)), i = _integ(c);
    return {
      'q': '$integ: ∫ (${_poly(c)}) dx',
      'answer': '${_poly(i)} + C',
      'check': 'plusc',
      'hint': _l('Power rule backwards: ∫ xⁿ dx = xⁿ⁺¹ / (n + 1). Add + C.', 'Power rule pabaligtad: ∫ xⁿ dx = xⁿ⁺¹ / (n + 1). Idagdag ang + C.'),
      'why': '${_poly(i)} + C',
    };
  }
  final a = _nz(-6, 6), b = _in(-9, 9), k = _nz(-6, 6);
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final n = _in(2, 6), inside = _sum([(_r(a), 'x'), (_r(b), '')]), coef = _r(1, a * (n + 1));
        return {
          'q': '$integ: ∫ ($inside)^$n dx',
          'answer': '(${coef.show})($inside)^${n + 1} + C',
          'check': 'plusc',
          'hint': _l('∫ (ax + b)ⁿ dx = (ax + b)ⁿ⁺¹ / (a(n + 1)) + C', '∫ (ax + b)ⁿ dx = (ax + b)ⁿ⁺¹ / (a(n + 1)) + C'),
          'why': '($inside)^${n + 1} / (${_r(a).show} × ${n + 1}) + C',
        };
      case 1:
        final fn = _pick(const ['sin', 'cos']);
        return {
          'q': '$integ: ∫ $fn(${k}x) dx',
          'answer': fn == 'sin' ? '(${_r(-1, k).show}) cos(${k}x) + C' : '(${_r(1, k).show}) sin(${k}x) + C',
          'check': 'plusc',
          'hint': fn == 'sin' ? '∫ sin(kx) dx = −cos(kx)/k + C' : '∫ cos(kx) dx = sin(kx)/k + C',
          'why': fn == 'sin' ? '−cos(${k}x)/$k + C' : 'sin(${k}x)/$k + C',
        };
      default:
        return {
          'q': '$integ: ∫ e^(${k}x) dx',
          'answer': '(${_r(1, k).show}) e^(${k}x) + C',
          'check': 'plusc',
          'hint': '∫ e^(kx) dx = e^(kx)/k + C',
          'why': 'e^(${k}x)/$k + C',
        };
    }
  }
  // Substitution: ∫ x(ax² + b)ⁿ dx and ∫ x e^(ax²) dx
  if (_rng.nextBool()) {
    final n = _in(1, 5), inside = _sum([(_r(a), 'x²'), (_r(b), '')]), coef = _r(1, 2 * a * (n + 1));
    return {
      'q': '$integ: ∫ x($inside)^$n dx',
      'answer': '(${coef.show})($inside)^${n + 1} + C',
      'check': 'plusc',
      'hint': _l('Let u = ax² + b, so du = 2ax dx.', 'Hayaang u = ax² + b, kaya du = 2ax dx.'),
      'why': 'u = $inside, du = ${_term(_r(2 * a), 'x')} dx\n∫ uⁿ du / ${2 * a} = u^${n + 1} / (${2 * a} × ${n + 1}) + C = (${coef.show})($inside)^${n + 1} + C',
    };
  }
  return {
    'q': '$integ: ∫ x e^(${_term(_r(k), 'x²')}) dx',
    'answer': '(${_r(1, 2 * k).show}) e^(${_term(_r(k), 'x²')}) + C',
    'check': 'plusc',
    'hint': _l('Let u = kx², so du = 2kx dx.', 'Hayaang u = kx², kaya du = 2kx dx.'),
    'why': 'u = ${_term(_r(k), 'x²')}, du = ${_term(_r(2 * k), 'x')} dx\n= e^u / ${2 * k} + C',
  };
}

// ----- Definite integrals and area -----
Map? _definite(int level) {
  final lo = _in(-3, 2), hi = lo + _in(1, 4);
  if (level == 1) {
    final c = _randPoly(_in(1, 3), 6), i = _integ(c), v = _at(i, _r(hi)) - _at(i, _r(lo));
    return {
      'q': '${_l('Find', 'Hanapin ang')} ∫ ${_l('from', 'mula')} $lo ${_l('to', 'hanggang')} $hi ${_l('of', 'ng')} (${_poly(c)}) dx.',
      'answer': '$v',
      'hint': _l('Antiderivative F, then F(b) − F(a).', 'Antiderivative F, tapos F(b) − F(a).'),
      'why': 'F(x) = ${_poly(i)}\nF($hi) − F($lo) = ${_at(i, _r(hi)).show} − ${_times(_at(i, _r(lo)))} = ${v.show}',
    };
  }
  if (level == 2) {
    // Between y = x² + … (a parabola) and a line, which cross at p and q: the gap is (x − p)(q − x).
    final p = _in(-5, 3), q = p + _in(1, 6), b = _in(-5, 5), c = _in(-9, 9);
    final parabola = [_r(c), _r(b), _r(1)], line = [_r(c - p * q), _r(b + p + q)];
    final gap = [_r(-p * q), _r(p + q), _r(-1)], area = _at(_integ(gap), _r(q)) - _at(_integ(gap), _r(p));
    return {
      'q': '${_l('Find the area between', 'Hanapin ang area sa pagitan ng')} y = ${_poly(parabola)} ${_l('and', 'at')} y = ${_poly(line)}.',
      'answer': '$area',
      'hint': _l('Find where they cross, then integrate (top − bottom) between those x values.', 'Hanapin kung saan sila nagtatagpo, tapos i-integrate ang (itaas − ibaba) sa pagitan ng mga x na iyon.'),
      'why': '${_l('They cross at', 'Nagtatagpo sa')} x = $p ${_l('and', 'at')} x = $q\n∫ ${_l('from', 'mula')} $p ${_l('to', 'hanggang')} $q (${_poly(gap)}) dx = ${area.show}',
    };
  }
  final k = _in(1, 6), s = _in(1, 9);
  switch (_rng.nextInt(3)) {
    case 0:
      return {
        'q': '${_l('Find', 'Hanapin ang')} ∫ ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} π/$k ${_l('of', 'ng')} ${s == 1 ? '' : s}sin(${k}x) dx.',
        'answer': '${_r(2 * s, k)}',
        'hint': '∫ sin(kx) dx = −cos(kx)/k',
        'why': '$s[−cos(${k}x)/$k] ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} π/$k = $s(1 + 1)/$k = ${_r(2 * s, k).show}',
      };
    case 1:
      final c = _randPoly(_in(1, 3), 6), avg = (_at(_integ(c), _r(hi)) - _at(_integ(c), _r(lo))) / _r(hi - lo);
      return {
        'q': '${_l('Find the average value of', 'Hanapin ang average value ng')} f(x) = ${_poly(c)} ${_l('on', 'sa')} [$lo, $hi].',
        'answer': '$avg',
        'hint': _l('Average = (1 / (b − a)) ∫ f(x) dx from a to b.', 'Average = (1 / (b − a)) ∫ f(x) dx mula a hanggang b.'),
        'why': '∫ = ${(avg * _r(hi - lo)).show}; ÷ ${hi - lo} = ${avg.show}',
      };
    default:
      final a = _in(1, 9), b = _in(0, 9), n = _in(1, 3);
      final upper = pow(a * 1 + b, n + 1) - pow(b, n + 1), v = _r(upper.toInt(), 2 * a * (n + 1)) * _r(1); // u = ax² + b from x = 0 to 1
      return {
        'q': '${_l('Find', 'Hanapin ang')} ∫ ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} 1 ${_l('of', 'ng')} x(${_sum([(_r(a), 'x²'), (_r(b), '')])})^$n dx.',
        'answer': '$v',
        'hint': _l('Let u = ax² + b: the limits become u = b and u = a + b.', 'Hayaang u = ax² + b: ang limits ay nagiging u = b at u = a + b.'),
        'why': '= (1/${2 * a}) ∫ ${_l('from', 'mula')} $b ${_l('to', 'hanggang')} ${a + b} uⁿ du = (${a + b}^${n + 1} − $b^${n + 1}) / ${2 * a * (n + 1)} = ${v.show}',
      };
  }
}

// ----- Volumes of revolution -----
Map? _volumes(int level) {
  final around = _l('is turned around the x-axis. Find the volume (in terms of π).', 'ay pinaikot sa x-axis. Hanapin ang volume (gamit ang π).');
  final disk = _l('Disk method: V = π ∫ y² dx.', 'Disk method: V = π ∫ y² dx.');
  final lo = _in(0, 5), hi = lo + _in(1, 6), k = _in(1, 9), from = '${_l('from x =', 'mula x =')} $lo ${_l('to x =', 'hanggang x =')} $hi';
  if (level == 1) {
    // y = kx: a cone (or part of one). V = πk²(b³ − a³)/3
    final v = _r(k * k * (hi * hi * hi - lo * lo * lo), 3);
    return {
      'q': '${_l('The region under', 'Ang rehiyon sa ilalim ng')} y = ${_term(_r(k), 'x')} $from $around',
      'answer': _piText(v),
      'hint': disk,
      'why': 'π ∫ ${_l('from', 'mula')} $lo ${_l('to', 'hanggang')} $hi ${_term(_r(k * k), 'x²')} dx = π × ${k * k}($hi³ − $lo³)/3 = ${_piText(v)}',
    };
  }
  if (level == 2) {
    final root = _rng.nextBool();
    final v = root ? _r(k * (hi * hi - lo * lo), 2) : _r(k * k * (pow(hi, 5) - pow(lo, 5)).toInt(), 5);
    return {
      'q': '${_l('The region under', 'Ang rehiyon sa ilalim ng')} y = ${root ? (k == 1 ? '√x' : '√(${k}x)') : _term(_r(k), 'x²')} $from $around',
      'answer': _piText(v),
      'hint': disk,
      'why': root
          ? 'y² = ${_term(_r(k), 'x')}\nπ ∫ ${_term(_r(k), 'x')} dx = π × $k($hi² − $lo²)/2 = ${_piText(v)}'
          : 'y² = ${_term(_r(k * k), 'x^4')}\nπ ∫ ${_term(_r(k * k), 'x^4')} dx = π × ${k * k}($hi^5 − $lo^5)/5 = ${_piText(v)}',
    };
  }
  if (_rng.nextBool()) {
    // Washer: between y = mx and y = kx², which cross at x = 0 and x = m/k. V = 2πm⁵ / (15k³)
    final m = _in(1, 9), v = _r(2 * pow(m, 5).toInt(), 15 * k * k * k), cross = _r(m, k);
    return {
      'q': '${_l('The region between', 'Ang rehiyon sa pagitan ng')} y = ${_term(_r(m), 'x')} ${_l('and', 'at')} y = ${_term(_r(k), 'x²')} $around',
      'answer': _piText(v),
      'hint': _l('Washer method: V = π ∫ (outer² − inner²) dx, between where they cross.', 'Washer method: V = π ∫ (outer² − inner²) dx, sa pagitan ng pagtatagpo nila.'),
      'why': '${_l('They cross at', 'Nagtatagpo sa')} x = 0 ${_l('and', 'at')} x = ${cross.show}\n'
          'π ∫ ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} ${cross.show} (${_term(_r(m * m), 'x²')} − ${_term(_r(k * k), 'x^4')}) dx = ${_piText(v)}',
    };
  }
  // Shells: the region under y = x² + c from x = 0 to x = a, turned around the y-axis. V = 2π ∫ x(x² + c) dx
  final a = _in(1, 9), c = _in(0, 15), v = _r(a * a * a * a + 2 * c * a * a, 2);
  return {
    'q': '${_l('The region under', 'Ang rehiyon sa ilalim ng')} y = ${_sum([(_r(1), 'x²'), (_r(c), '')])} ${_l('from x = 0 to x =', 'mula x = 0 hanggang x =')} $a '
        '${_l('is turned around the y-axis. Find the volume (in terms of π).', 'ay pinaikot sa y-axis. Hanapin ang volume (gamit ang π).')}',
    'answer': _piText(v),
    'hint': _l('Shell method: V = 2π ∫ x · y dx.', 'Shell method: V = 2π ∫ x · y dx.'),
    'why': '2π ∫ ${_l('from', 'mula')} 0 ${_l('to', 'hanggang')} $a (${_sum([(_r(1), 'x³'), (_r(c), 'x')])}) dx = 2π($a^4/4 + $c × $a²/2) = ${_piText(v)}',
  };
}
