part of 'algebra.dart';

// ----- Civil engineering (Nov 29): statics, strength of materials, beams, surveying, hydraulics, soil mechanics,
// construction estimates. SI units, g = 9.81 m/s², water 9.81 kN/m³. Every level mixes kinds of problem built from
// random parts (the no-repeat rule).

const _gammaW = 9.81; // kN/m³
double _rad2(num deg) => deg * pi / 180;

// ----- Statics -----
Map? _statics(int level) {
  if (level == 1) {
    // A simply supported beam with one point load: take moments about a support.
    final span = _in(2, 20), a = _in(1, span - 1), p = _in(1, 200), left = _rng.nextBool();
    final rb = p * a / span, ra = p - rb;
    return {
      'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long carries', 'ang haba ay may')} $p kN ${_l('at', 'sa')} $a m ${_l('from the left support', 'mula sa kaliwang support')}. '
          '${_l('Find the reaction at the', 'Hanapin ang reaction sa')} ${left ? _l('left', 'kaliwang') : _l('right', 'kanang')} ${_l('support, in kN', 'support, sa kN')} ($_twoDp).',
      'answer': _dec(left ? ra : rb),
      'hint': _l('Take moments about the other support: ΣM = 0.', 'Kumuha ng moments sa kabilang support: ΣM = 0.'),
      'why': 'ΣM_A = 0: R_B × $span = $p × $a  →  R_B = ${_dec(rb)} kN\nR_A = $p − ${_dec(rb)} = ${_dec(ra)} kN',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final span = _in(4, 20), a = _in(1, span - 2), b = _in(a + 1, span - 1), p = _in(1, 150), q = _in(1, 150);
      final rb = (p * a + q * b) / span, ra = p + q - rb, left = _rng.nextBool();
      return {
        'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long carries', 'ang haba ay may')} $p kN ${_l('at', 'sa')} $a m ${_l('and', 'at')} $q kN ${_l('at', 'sa')} $b m ${_l('from the left support', 'mula sa kaliwang support')}. '
            '${_l('Find the', 'Hanapin ang')} ${left ? _l('left', 'kaliwang') : _l('right', 'kanang')} ${_l('reaction, in kN', 'reaction, sa kN')} ($_twoDp).',
        'answer': _dec(left ? ra : rb),
        'hint': _l('ΣM about the left support gives the right reaction; ΣFy = 0 gives the other.', 'Ang ΣM sa kaliwang support ay nagbibigay ng kanang reaction; ang ΣFy = 0 ang isa pa.'),
        'why': 'R_B = ($p × $a + $q × $b) / $span = ${_dec(rb)} kN\nR_A = $p + $q − ${_dec(rb)} = ${_dec(ra)} kN',
      };
    }
    // The resultant of two forces.
    final f1 = _in(5, 300), f2 = _in(5, 300), t1 = _in(0, 17) * 5, t2 = t1 + _in(2, 30) * 5;
    final x = f1 * cos(_rad2(t1)) + f2 * cos(_rad2(t2)), y = f1 * sin(_rad2(t1)) + f2 * sin(_rad2(t2)), r = sqrt(x * x + y * y);
    return {
      'q': '${_l('Two forces act on a point', 'Dalawang force ang kumikilos sa isang punto')}: $f1 N ${_l('at', 'sa')} $t1° ${_l('and', 'at')} $f2 N ${_l('at', 'sa')} $t2° (${_l('from the +x axis', 'mula sa +x axis')}). '
          '${_l('Find the size of the resultant, in N', 'Hanapin ang laki ng resultant, sa N')} ($_twoDp).',
      'answer': _dec(r),
      'hint': _l('Add the x parts (F cos θ) and the y parts (F sin θ), then R = √(Rx² + Ry²).', 'I-add ang x parts (F cos θ) at y parts (F sin θ), tapos R = √(Rx² + Ry²).'),
      'why': 'Rx = ${_dec(x)}, Ry = ${_dec(y)}\nR = √(${_dec(x)}² + ${_dec(y)}²) = ${_dec(r)} N',
    };
  }
  if (_rng.nextBool()) {
    // A uniform load over the whole span plus a point load.
    final span = _in(3, 15), w = _in(1, 40), a = _in(1, span - 1), p = _in(1, 150), total = w * span;
    final rb = (total * span / 2 + p * a) / span, ra = total + p - rb, left = _rng.nextBool();
    return {
      'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long carries a uniform load of', 'ang haba ay may uniform load na')} $w kN/m ${_l('and', 'at')} $p kN ${_l('at', 'sa')} $a m ${_l('from the left', 'mula sa kaliwa')}. '
          '${_l('Find the', 'Hanapin ang')} ${left ? _l('left', 'kaliwang') : _l('right', 'kanang')} ${_l('reaction, in kN', 'reaction, sa kN')} ($_twoDp).',
      'answer': _dec(left ? ra : rb),
      'hint': _l('Replace the uniform load by its total (w × L) at the middle.', 'Palitan ang uniform load ng kabuuan nito (w × L) sa gitna.'),
      'why': '$w × $span = $total kN ${_l('at', 'sa')} ${_dec(span / 2)} m\nR_B = ($total × ${_dec(span / 2)} + $p × $a) / $span = ${_dec(rb)} kN\nR_A = $total + $p − ${_dec(rb)} = ${_dec(ra)} kN',
    };
  }
  // Three forces: the direction of the resultant.
  final fs = [for (var i = 0; i < 3; i++) _in(5, 200)], ts = [for (var i = 0; i < 3; i++) _in(0, 71) * 5];
  var x = 0.0, y = 0.0;
  for (var i = 0; i < 3; i++) {
    x += fs[i] * cos(_rad2(ts[i]));
    y += fs[i] * sin(_rad2(ts[i]));
  }
  if (sqrt(x * x + y * y) < 1) return null;
  final angle = (atan2(y, x) * 180 / pi + 360) % 360;
  return {
    'q': '${_l('Three forces act on a point', 'Tatlong force ang kumikilos sa isang punto')}: ${[for (var i = 0; i < 3; i++) '${fs[i]} N ${_l('at', 'sa')} ${ts[i]}°'].join(', ')} (${_l('from the +x axis', 'mula sa +x axis')}). '
        '${_l('Find the direction of the resultant, in degrees from +x (0 to 360)', 'Hanapin ang direksyon ng resultant, sa degrees mula +x (0 hanggang 360)')} ($_oneDp).',
    'answer': _dec(angle, 1),
    'hint': _l('θ = atan(Ry / Rx), then pick the quadrant from the signs of Rx and Ry.', 'θ = atan(Ry / Rx), tapos piliin ang quadrant mula sa sign ng Rx at Ry.'),
    'why': 'Rx = ${_dec(x)}, Ry = ${_dec(y)}\nθ = ${_dec(angle, 1)}°',
  };
}

// ----- Strength of materials -----
Map? _stress(int level) {
  if (level == 1) {
    final d = _in(5, 60), p = _in(1, 300), area = pi * d * d / 4, s = p * 1000 / area;
    if (_rng.nextBool()) {
      return {
        'q': '${_l('A round steel rod', 'Ang bilog na steel rod na')} $d mm ${_l('in diameter carries a pull of', 'ang diameter ay may hila na')} $p kN. ${_l('Find the normal stress, in MPa', 'Hanapin ang normal stress, sa MPa')} ($_twoDp).',
        'answer': _dec(s),
        'hint': 'σ = P / A, A = πd²/4; 1 N/mm² = 1 MPa',
        'why': 'A = π × $d² / 4 = ${_dec(area)} mm²\nσ = ${p * 1000} N ÷ ${_dec(area)} mm² = ${_dec(s)} MPa',
      };
    }
    final length = _in(1, 50) / 2, stretch = _in(1, 100) / 10, strain = stretch / (length * 1000);
    return {
      // In microstrain (× 10⁻⁶): a plain 0.000123 would let almost any small number pass the 1% check.
      'q': '${_l('A bar', 'Ang bar na')} ${_dec(length)} m ${_l('long stretches', 'ang haba ay humaba ng')} ${_dec(stretch, 1)} mm. ${_l('Find the strain, in microstrain (× 10⁻⁶)', 'Hanapin ang strain, sa microstrain (× 10⁻⁶)')} ($_twoDp).',
      'answer': _dec(strain * 1e6),
      'hint': 'ε = δ / L (${_l('same units', 'parehong units')}); × 10⁶',
      'why': 'ε = ${_dec(stretch, 1)} mm ÷ ${_dec(length * 1000)} mm = ${_dec(strain, 8)} = ${_dec(strain * 1e6)} × 10⁻⁶',
    };
  }
  if (level == 2) {
    // δ = PL / (AE)
    final p = _in(5, 300), length = _in(1, 20) / 2, area = _in(50, 2000), e = _pick(const [200, 70, 105, 210, 100]);
    final delta = p * 1000 * length * 1000 / (area * e * 1000);
    return {
      'q': '${_l('A bar', 'Ang bar na')} ${_dec(length)} m ${_l('long with area', 'ang haba at may area na')} $area mm² ${_l('carries', 'ay may')} $p kN. E = $e GPa. ${_l('How much does it stretch, in mm?', 'Gaano ito hahaba, sa mm?')} ($_fourDp)',
      'answer': _dec(delta, 4),
      'hint': 'δ = PL / (AE); 1 GPa = 1000 N/mm²',
      'why': 'δ = ${p * 1000} × ${_dec(length * 1000)} ÷ ($area × ${e * 1000}) = ${_dec(delta, 4)} mm',
    };
  }
  final alpha = _pick(const [11.7, 12.0, 23.0, 17.0, 10.0]), dt = _in(5, 80), e = _pick(const [200, 70, 105, 210, 100]);
  if (_rng.nextBool()) {
    final length = _in(2, 100), delta = alpha * 1e-6 * length * 1000 * dt;
    return {
      'q': '${_l('A', 'Ang')} $length-m ${_l('rail heats up by', 'na riles ay uminit ng')} $dt °C. α = $alpha × 10⁻⁶ /°C. ${_l('How much longer does it get, in mm?', 'Gaano ito hahaba, sa mm?')} ($_twoDp)',
      'answer': _dec(delta),
      'hint': 'δ = αLΔT',
      'why': 'δ = $alpha × 10⁻⁶ × ${length * 1000} mm × $dt = ${_dec(delta)} mm',
    };
  }
  final s = e * 1000 * alpha * 1e-6 * dt;
  return {
    'q': '${_l('A bar held between two walls (it cannot grow) heats up by', 'Ang bar na nakaipit sa dalawang pader (hindi makahaba) ay uminit ng')} $dt °C. '
        'α = $alpha × 10⁻⁶ /°C, E = $e GPa. ${_l('Find the stress, in MPa', 'Hanapin ang stress, sa MPa')} ($_twoDp).',
    'answer': _dec(s),
    'hint': 'σ = EαΔT',
    'why': 'σ = ${e * 1000} MPa × $alpha × 10⁻⁶ × $dt = ${_dec(s)} MPa',
  };
}

// ----- Shear and bending moment -----
Map? _beams(int level) {
  final span = _in(2, 20), p = _in(1, 200), w = _in(1, 50);
  if (level == 1) {
    switch (_rng.nextInt(4)) {
      case 0:
        return {
          'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long has', 'ang haba ay may')} $p kN ${_l('at midspan. Find the maximum bending moment, in kN·m', 'sa gitna. Hanapin ang maximum bending moment, sa kN·m')} ($_twoDp).',
          'answer': _dec(p * span / 4),
          'hint': 'M = PL / 4',
          'why': 'M = $p × $span / 4 = ${_dec(p * span / 4)} kN·m',
        };
      case 1:
        return {
          'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long carries', 'ang haba ay may')} $w kN/m ${_l('over its whole length. Find the maximum bending moment, in kN·m', 'sa buong haba. Hanapin ang maximum bending moment, sa kN·m')} ($_twoDp).',
          'answer': _dec(w * span * span / 8),
          'hint': 'M = wL² / 8',
          'why': 'M = $w × $span² / 8 = ${_dec(w * span * span / 8)} kN·m',
        };
      case 2:
        return {
          'q': '${_l('A cantilever', 'Ang cantilever na')} $span m ${_l('long has', 'ang haba ay may')} $p kN ${_l('at its free end. Find the bending moment at the wall, in kN·m.', 'sa dulo nito. Hanapin ang bending moment sa pader, sa kN·m.')}',
          'answer': '${p * span}',
          'hint': 'M = PL',
          'why': 'M = $p × $span = ${p * span} kN·m',
        };
      default:
        return {
          'q': '${_l('A cantilever', 'Ang cantilever na')} $span m ${_l('long carries', 'ang haba ay may')} $w kN/m ${_l('along its length. Find the bending moment at the wall, in kN·m', 'sa buong haba. Hanapin ang bending moment sa pader, sa kN·m')} ($_twoDp).',
          'answer': _dec(w * span * span / 2),
          'hint': 'M = wL² / 2',
          'why': 'M = $w × $span² / 2 = ${_dec(w * span * span / 2)} kN·m',
        };
    }
  }
  if (level == 2) {
    final a = _in(1, span - 1), x = _in(1, 2 * span - 1) / 2, rb = p * a / span, ra = p - rb;
    final m = x <= a ? ra * x : ra * x - p * (x - a), shear = _rng.nextBool();
    if (shear) {
      if (x == a) return null;
      final v = x < a ? ra : ra - p;
      return {
        'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long has', 'ang haba ay may')} $p kN ${_l('at', 'sa')} $a m ${_l('from the left. Find the shear at', 'mula sa kaliwa. Hanapin ang shear sa')} x = ${_dec(x)} m, ${_l('in kN', 'sa kN')} ($_twoDp).',
        'answer': _dec(v),
        'hint': _l('Shear = the up forces minus the down forces to the left of the section.', 'Shear = ang pataas na force bawas ang pababa sa kaliwa ng section.'),
        'why': 'R_A = ${_dec(ra)} kN\nV = ${x < a ? _dec(ra) : '${_dec(ra)} − $p'} = ${_dec(v)} kN',
      };
    }
    return {
      'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long has', 'ang haba ay may')} $p kN ${_l('at', 'sa')} $a m ${_l('from the left. Find the bending moment at', 'mula sa kaliwa. Hanapin ang bending moment sa')} x = ${_dec(x)} m, ${_l('in kN·m', 'sa kN·m')} ($_twoDp).',
      'answer': _dec(m),
      'hint': _l('Moment = the sum of (force × distance) for the forces left of the section.', 'Moment = sum ng (force × distance) ng mga force sa kaliwa ng section.'),
      'why': 'R_A = $p × ${span - a} / $span = ${_dec(ra)} kN\nM = ${_dec(ra)} × ${_dec(x)}${x > a ? ' − $p × ${_dec(x - a)}' : ''} = ${_dec(m)} kN·m',
    };
  }
  // Bending stress in a rectangular beam: σ = Mc/I = 6M / (bh²)
  final b = _in(10, 40) * 10, h = _in(20, 80) * 10, m = w * span * span / 8, s = 6 * m * 1e6 / (b * h * h);
  return {
    'q': '${_l('A simply supported beam', 'Ang simply supported beam na')} $span m ${_l('long carries', 'ang haba ay may')} $w kN/m. ${_l('Its section is', 'Ang section nito ay')} $b mm ${_l('wide and', 'ang lapad at')} $h mm ${_l('deep. Find the maximum bending stress, in MPa', 'ang lalim. Hanapin ang maximum bending stress, sa MPa')} ($_twoDp).',
    'answer': _dec(s),
    'hint': 'M = wL²/8; σ = Mc/I = 6M / (bh²)',
    'why': 'M = $w × $span² / 8 = ${_dec(m)} kN·m = ${_dec(m * 1e6)} N·mm\nσ = 6 × ${_dec(m * 1e6)} ÷ ($b × $h²) = ${_dec(s)} MPa',
  };
}

// ----- Surveying -----
String _bearing(int deg) => switch (deg ~/ 90) {
      0 => 'N $deg° E',
      1 => 'S ${180 - deg}° E',
      2 => 'S ${deg - 180}° W',
      _ => 'N ${360 - deg}° W',
    };

Map? _surveying(int level) {
  if (level == 1) {
    final bm = _in(1000, 50000) / 100, bs = _in(50, 400) / 100, fs = _in(50, 400) / 100, hi = bm + bs, elev = hi - fs;
    return {
      'q': '${_l('A benchmark has elevation', 'Ang benchmark ay may elevation na')} ${_dec(bm)} m. ${_l('The backsight on it is', 'Ang backsight dito ay')} ${_dec(bs)} m ${_l('and the foresight on point B is', 'at ang foresight sa point B ay')} ${_dec(fs)} m. ${_l('Find the elevation of B, in m', 'Hanapin ang elevation ng B, sa m')} ($_twoDp).',
      'answer': _dec(elev),
      'hint': 'HI = BM + BS; Elev = HI − FS',
      'why': 'HI = ${_dec(bm)} + ${_dec(bs)} = ${_dec(hi)}\nElev B = ${_dec(hi)} − ${_dec(fs)} = ${_dec(elev)} m',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      // A level run with turning points.
      final n = _in(2, 4), bm = _in(1000, 50000) / 100;
      final bss = [for (var i = 0; i < n; i++) _in(50, 400) / 100], fss = [for (var i = 0; i < n; i++) _in(50, 400) / 100];
      final elev = bm + bss.reduce((a, b) => a + b) - fss.reduce((a, b) => a + b);
      return {
        'q': '${_l('From a benchmark at', 'Mula sa benchmark na')} ${_dec(bm)} m, ${_l('a level run has backsights', 'ang level run ay may backsights')} ${bss.map(_dec).join(', ')} ${_l('and foresights', 'at foresights')} ${fss.map(_dec).join(', ')} m. '
            '${_l('Find the elevation of the last point, in m', 'Hanapin ang elevation ng huling punto, sa m')} ($_twoDp).',
        'answer': _dec(elev),
        'hint': 'Elev = BM + ΣBS − ΣFS',
        'why': '${_dec(bm)} + ${_dec(bss.reduce((a, b) => a + b))} − ${_dec(fss.reduce((a, b) => a + b))} = ${_dec(elev)} m',
      };
    }
    final d = _in(100, 9999) / 10, deg = _in(1, 359), lat = _rng.nextBool();
    if (deg % 90 == 0) return null;
    final v = lat ? d * cos(_rad2(deg)) : d * sin(_rad2(deg));
    return {
      'q': '${_l('A traverse line is', 'Ang traverse line ay')} ${_dec(d, 1)} m ${_l('long with bearing', 'ang haba na may bearing na')} ${_bearing(deg)}. ${_l('Find its', 'Hanapin ang')} ${lat ? _l('latitude', 'latitude') : _l('departure', 'departure')} ${_l('(+ for N/E, − for S/W), in m', '(+ sa N/E, − sa S/W), sa m')} ($_twoDp).',
      'answer': _dec(v),
      'hint': lat ? 'Lat = d cos(bearing)' : 'Dep = d sin(bearing)',
      'why': '${_l('Azimuth from north', 'Azimuth mula north')} = $deg°\n${lat ? 'Lat' : 'Dep'} = ${_dec(d, 1)} × ${lat ? 'cos' : 'sin'}($deg°) = ${_dec(v)} m',
    };
  }
  // Area of a lot from the corners' coordinates (the shoelace rule).
  final n = _in(4, 5), pts = <(int, int)>[];
  final angles = [for (var i = 0; i < n; i++) 360 / n * i + _in(-15, 15)];
  for (final a in angles) {
    final r = _in(20, 120);
    pts.add(((r * cos(_rad2(a))).round(), (r * sin(_rad2(a))).round()));
  }
  var twice = 0;
  for (var i = 0; i < n; i++) {
    final (x1, y1) = pts[i];
    final (x2, y2) = pts[(i + 1) % n];
    twice += x1 * y2 - x2 * y1;
  }
  if (twice <= 0) return null;
  return {
    'q': '${_l('A lot has corners at', 'Ang lote ay may mga sulok sa')} ${pts.map((p) => '(${p.$1}, ${p.$2})'.replaceAll('-', '−')).join(', ')} (m). ${_l('Find its area, in m².', 'Hanapin ang area nito, sa m².')}',
    'answer': _dec(twice / 2, 1),
    'hint': _l('Area = ½ |Σ (xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ)| (coordinate method).', 'Area = ½ |Σ (xᵢ·yᵢ₊₁ − xᵢ₊₁·yᵢ)| (coordinate method).'),
    'why': '2A = $twice\nA = ${_dec(twice / 2, 1)} m²',
  };
}

// ----- Hydraulics -----
Map? _hydraulics(int level) {
  if (level == 1) {
    final d = _in(50, 1000), v = _in(5, 60) / 10, area = pi * pow(d / 1000, 2) / 4, q = area * v;
    if (_rng.nextBool()) {
      return {
        'q': '${_l('Water flows at', 'Dumadaloy ang tubig sa')} ${_dec(v, 1)} m/s ${_l('in a pipe', 'sa tubo na')} $d mm ${_l('across. Find the discharge, in L/s', 'ang lapad. Hanapin ang discharge, sa L/s')} ($_twoDp).',
        'answer': _dec(q * 1000),
        'hint': 'Q = AV, A = πd²/4; 1 m³/s = 1000 L/s',
        'why': 'A = π × ${_dec(d / 1000, 3)}² / 4 = ${_dec(area, 5)} m²\nQ = ${_dec(area, 5)} × ${_dec(v, 1)} = ${_dec(q, 5)} m³/s = ${_dec(q * 1000)} L/s',
      };
    }
    final h = _in(1, 200) / 2, p = _gammaW * h;
    return {
      'q': '${_l('Find the water pressure', 'Hanapin ang presyon ng tubig')} ${_dec(h)} m ${_l('below the surface, in kPa', 'sa ilalim ng surface, sa kPa')} ($_twoDp).',
      'answer': _dec(p),
      'hint': 'p = γh, γ = 9.81 kN/m³',
      'why': 'p = 9.81 × ${_dec(h)} = ${_dec(p)} kPa',
    };
  }
  if (level == 2) {
    final d1 = _in(50, 600), d2 = _in(50, 600), v1 = _in(5, 50) / 10;
    if (d1 == d2) return null;
    final v2 = v1 * pow(d1 / d2, 2);
    return {
      'q': '${_l('A pipe narrows from', 'Ang tubo ay kumikitid mula')} $d1 mm ${_l('to', 'hanggang')} $d2 mm. ${_l('The speed in the', 'Ang bilis sa')} $d1-mm ${_l('part is', 'na bahagi ay')} ${_dec(v1, 1)} m/s. ${_l('Find the speed in the other part, in m/s', 'Hanapin ang bilis sa kabilang bahagi, sa m/s')} ($_twoDp).',
      'answer': _dec(v2),
      'hint': _l('Continuity: A₁V₁ = A₂V₂, so V₂ = V₁ (d₁/d₂)².', 'Continuity: A₁V₁ = A₂V₂, kaya V₂ = V₁ (d₁/d₂)².'),
      'why': 'V₂ = ${_dec(v1, 1)} × ($d1/$d2)² = ${_dec(v2)} m/s',
    };
  }
  // Manning's formula for a rectangular channel.
  final b = _in(5, 60) / 10, y = _in(2, 30) / 10, n = _pick(const [0.012, 0.013, 0.015, 0.017, 0.020, 0.025, 0.030]), s = _in(1, 50) / 10000;
  final area = b * y, r = area / (b + 2 * y), v = pow(r, 2 / 3) * sqrt(s) / n, q = area * v;
  return {
    'q': '${_l('A rectangular channel is', 'Ang rectangular channel ay')} ${_dec(b, 1)} m ${_l('wide with water', 'ang lapad na may tubig na')} ${_dec(y, 1)} m ${_l('deep', 'ang lalim')}, n = $n, ${_l('slope', 'slope')} S = ${_dec(s, 4)}. '
        '${_l('Find the discharge, in m³/s', 'Hanapin ang discharge, sa m³/s')} ($_twoDp).',
    'answer': _dec(q),
    'hint': "Manning: V = (1/n) R^(2/3) S^(1/2), R = A / P, Q = AV",
    'why': 'A = ${_dec(area)} m², P = ${_dec(b + 2 * y)} m, R = ${_dec(r, 4)} m\nV = (1/$n) × ${_dec(r, 4)}^(2/3) × √${_dec(s, 4)} = ${_dec(v, 4)} m/s\nQ = ${_dec(q)} m³/s',
  };
}

// ----- Soil mechanics -----
Map? _soil(int level) {
  final gs = _in(260, 280) / 100, e = _in(30, 120) / 100;
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        final vv = _in(10, 500) / 10, vs = _in(10, 500) / 10;
        return {
          'q': '${_l('A soil sample has', 'Ang soil sample ay may')} ${_dec(vv, 1)} cm³ ${_l('of voids and', 'ng voids at')} ${_dec(vs, 1)} cm³ ${_l('of solids. Find the void ratio', 'ng solids. Hanapin ang void ratio')} ($_fourDp).',
          'answer': _dec(vv / vs, 4),
          'hint': 'e = Vv / Vs',
          'why': 'e = ${_dec(vv, 1)} / ${_dec(vs, 1)} = ${_dec(vv / vs, 4)}',
        };
      case 1:
        return {
          'q': '${_l('A soil has a void ratio of', 'Ang lupa ay may void ratio na')} ${_dec(e)}. ${_l('Find its porosity', 'Hanapin ang porosity nito')} ($_fourDp).',
          'answer': _dec(e / (1 + e), 4),
          'hint': 'n = e / (1 + e)',
          'why': 'n = ${_dec(e)} / ${_dec(1 + e)} = ${_dec(e / (1 + e), 4)}',
        };
      default:
        final wet = _in(1000, 5000) / 10, dry = wet * _in(60, 95) / 100;
        return {
          'q': '${_l('A soil sample weighs', 'Ang soil sample ay tumitimbang ng')} ${_dec(wet, 1)} g ${_l('wet and', 'basa at')} ${_dec(dry, 1)} g ${_l('after oven drying. Find the water content, in %', 'pagkatapos patuyuin sa oven. Hanapin ang water content, sa %')} ($_twoDp).',
          'answer': _dec((wet - _r1(dry)) / _r1(dry) * 100),
          'hint': 'w = (wet − dry) / dry × 100',
          'why': 'w = (${_dec(wet, 1)} − ${_dec(dry, 1)}) / ${_dec(dry, 1)} × 100 = ${_dec((wet - _r1(dry)) / _r1(dry) * 100)} %',
        };
    }
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final g = gs * _gammaW / (1 + e);
      return {
        'q': 'Gs = ${_dec(gs)}, e = ${_dec(e)}. ${_l('Find the dry unit weight, in kN/m³', 'Hanapin ang dry unit weight, sa kN/m³')} ($_twoDp).',
        'answer': _dec(g),
        'hint': 'γd = Gs γw / (1 + e), γw = 9.81 kN/m³',
        'why': 'γd = ${_dec(gs)} × 9.81 / ${_dec(1 + e)} = ${_dec(g)} kN/m³',
      };
    }
    final moist = _in(150, 220) / 10, w = _in(5, 40);
    return {
      'q': '${_l('A soil has a moist unit weight of', 'Ang lupa ay may moist unit weight na')} ${_dec(moist, 1)} kN/m³ ${_l('and water content', 'at water content na')} $w %. ${_l('Find the dry unit weight, in kN/m³', 'Hanapin ang dry unit weight, sa kN/m³')} ($_twoDp).',
      'answer': _dec(moist / (1 + w / 100)),
      'hint': 'γd = γ / (1 + w)',
      'why': 'γd = ${_dec(moist, 1)} / ${_dec(1 + w / 100)} = ${_dec(moist / (1 + w / 100))} kN/m³',
    };
  }
  if (_rng.nextBool()) {
    final w = _in(5, 40), s = w / 100 * gs / e * 100;
    if (s > 100) return null;
    return {
      'q': 'Gs = ${_dec(gs)}, e = ${_dec(e)}, w = $w %. ${_l('Find the degree of saturation, in %', 'Hanapin ang degree of saturation, sa %')} ($_twoDp).',
      'answer': _dec(s),
      'hint': 'S e = w Gs',
      'why': 'S = ${_dec(w / 100)} × ${_dec(gs)} / ${_dec(e)} = ${_dec(s)} %',
    };
  }
  final sat = (gs + e) * _gammaW / (1 + e);
  return {
    'q': 'Gs = ${_dec(gs)}, e = ${_dec(e)}. ${_l('Find the saturated unit weight, in kN/m³', 'Hanapin ang saturated unit weight, sa kN/m³')} ($_twoDp).',
    'answer': _dec(sat),
    'hint': 'γsat = (Gs + e) γw / (1 + e)',
    'why': 'γsat = (${_dec(gs)} + ${_dec(e)}) × 9.81 / ${_dec(1 + e)} = ${_dec(sat)} kN/m³',
  };
}

double _r1(double v) => (v * 10).round() / 10; // the weight as shown, to 1 place

// ----- Construction estimates -----
// Cement (40-kg bags), sand and gravel per m³ of concrete, the usual table in Philippine estimating.
const _mixes = {'AA': (12.0, '1:1.5:3'), 'A': (9.0, '1:2:4'), 'B': (7.5, '1:2.5:5'), 'C': (6.0, '1:3:6')};

Map? _estimates(int level) {
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        final l = _in(10, 200) / 10, w = _in(10, 100) / 10, t = _in(8, 25) * 10, v = l * w * t / 1000;
        return {
          'q': '${_l('A concrete slab is', 'Ang concrete slab ay')} ${_dec(l, 1)} m × ${_dec(w, 1)} m ${_l('and', 'at')} $t mm ${_l('thick. Find its volume, in m³', 'ang kapal. Hanapin ang volume nito, sa m³')} ($_fourDp).',
          'answer': _dec(v, 4),
          'hint': _l('V = length × width × thickness (change mm to m first).', 'V = haba × lapad × kapal (gawing m muna ang mm).'),
          'why': 'V = ${_dec(l, 1)} × ${_dec(w, 1)} × ${_dec(t / 1000, 3)} = ${_dec(v, 4)} m³',
        };
      case 1:
        final b = _in(20, 60) * 10, h = _in(2, 8) / 2, n = _in(1, 30), v = b * b / 1e6 * h * n;
        return {
          'q': '$n ${_l('square columns', 'na square columns')}, ${_l('each', 'bawat isa ay')} $b mm × $b mm ${_l('and', 'at')} ${_dec(h, 1)} m ${_l('tall. Find the total concrete, in m³', 'ang taas. Hanapin ang kabuuang concrete, sa m³')} ($_fourDp).',
          'answer': _dec(v, 4),
          'hint': 'V = n × b × b × h',
          'why': 'V = $n × ${_dec(b / 1000, 2)} × ${_dec(b / 1000, 2)} × ${_dec(h, 1)} = ${_dec(v, 4)} m³',
        };
      default:
        final l = _in(5, 300) / 10, h = _in(10, 40) / 10, blocks = (l * h * 12.5).ceil();
        return {
          'q': '${_l('A wall is', 'Ang pader ay')} ${_dec(l, 1)} m ${_l('long and', 'ang haba at')} ${_dec(h, 1)} m ${_l('high. At 12.5 hollow blocks per m², how many blocks are needed? (round up)', 'ang taas. Sa 12.5 hollow blocks bawat m², ilang blocks ang kailangan? (round up)')}',
          'answer': '$blocks',
          'hint': _l('Blocks = wall area × 12.5, rounded up.', 'Blocks = area ng pader × 12.5, i-round up.'),
          'why': '${_dec(l, 1)} × ${_dec(h, 1)} = ${_dec(l * h)} m² × 12.5 = ${_dec(l * h * 12.5)}  →  $blocks',
        };
    }
  }
  if (level == 2) {
    final cls = _pick(_mixes.keys.toList());
    final (bags, ratio) = _mixes[cls]!;
    final v = _in(5, 500) / 10, sandAsk = _rng.nextBool();
    if (sandAsk) {
      return {
        'q': '${_l('How many m³ of sand are needed for', 'Ilang m³ ng buhangin ang kailangan para sa')} ${_dec(v, 1)} m³ ${_l('of class', 'ng class')} $cls ${_l('concrete', 'concrete')} ($ratio)? ${_l('Use 0.5 m³ of sand per m³ of concrete.', 'Gamitin ang 0.5 m³ ng buhangin bawat m³ ng concrete.')} ($_twoDp)',
        'answer': _dec(v * 0.5),
        'hint': _l('Sand = volume × 0.5', 'Buhangin = volume × 0.5'),
        'why': '${_dec(v, 1)} × 0.5 = ${_dec(v * 0.5)} m³',
      };
    }
    final need = (v * bags).ceil();
    return {
      'q': '${_l('How many 40-kg bags of cement are needed for', 'Ilang 40-kg bag ng semento ang kailangan para sa')} ${_dec(v, 1)} m³ ${_l('of class', 'ng class')} $cls ${_l('concrete', 'concrete')} ($ratio, ${_dec(bags, 1)} ${_l('bags per m³', 'bag bawat m³')})? (${_l('round up', 'i-round up')})',
      'answer': '$need',
      'hint': _l('Bags = volume × bags per m³, rounded up.', 'Bags = volume × bags bawat m³, i-round up.'),
      'why': '${_dec(v, 1)} × ${_dec(bags, 1)} = ${_dec(v * bags)}  →  $need ${_l('bags', 'bags')}',
    };
  }
  // Rebar: mass per metre = d² / 162 kg (d in mm).
  final d = _pick(const [10, 12, 16, 20, 25, 28, 32, 36]), length = _pick(const [6, 7.5, 9, 10.5, 12]), n = _in(2, 200);
  final kg = d * d / 162 * length * n;
  return {
    'q': '$n ${_l('pieces of', 'na piraso ng')} $d-mm ${_l('rebar, each', 'na rebar, bawat isa ay')} ${_dec(length, 1)} m ${_l('long. Find the total weight, in kg', 'ang haba. Hanapin ang kabuuang bigat, sa kg')} ($_twoDp).',
    'answer': _dec(kg),
    'hint': _l('Mass per metre ≈ d² / 162 kg (d in mm).', 'Bigat bawat metro ≈ d² / 162 kg (d sa mm).'),
    'why': '$d² / 162 = ${_dec(d * d / 162, 4)} kg/m\n× ${_dec(length, 1)} m × $n = ${_dec(kg)} kg',
  };
}
