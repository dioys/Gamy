part of 'algebra.dart';

// ----- Circuits and electronics (Nov 30): Kirchhoff's laws, AC reactance and impedance, power factor, RC and RL
// time constants, transformers. Ohm's law and series/parallel resistors are in physics.dart (_circuits).

// ----- Kirchhoff's laws -----
Map? _kirchhoff(int level) {
  if (level == 1) {
    // A voltage divider: two resistors in series across a source.
    final v = _in(1, 48), r1 = _in(1, 100) * 10, r2 = _in(1, 100) * 10, out = v * r2 / (r1 + r2);
    return {
      'q': '${_l('A', 'Ang')} $v V ${_l('source feeds', 'na source ay nakakabit sa')} $r1 Ω ${_l('and', 'at')} $r2 Ω ${_l('in series. Find the voltage across the', 'na naka-series. Hanapin ang voltage sa')} $r2 Ω ${_l('resistor', 'na resistor')} ($_twoDp).',
      'answer': _dec(out),
      'hint': _l('Voltage divider: V₂ = V × R₂ / (R₁ + R₂). (KVL: the drops add up to the source.)', 'Voltage divider: V₂ = V × R₂ / (R₁ + R₂). (KVL: ang mga drop ay kabuuan ng source.)'),
      'why': 'I = $v ÷ ${r1 + r2} = ${_dec(v / (r1 + r2), 4)} A\nV₂ = ${_dec(v / (r1 + r2), 4)} × $r2 = ${_dec(out)} V',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      // A current divider: two branches in parallel.
      final i = _in(1, 100) / 10, r1 = _in(1, 100) * 10, r2 = _in(1, 100) * 10, i1 = i * r2 / (r1 + r2);
      return {
        'q': '${_dec(i, 1)} A ${_l('splits between', 'ay nahahati sa')} $r1 Ω ${_l('and', 'at')} $r2 Ω ${_l('in parallel. Find the current through the', 'na naka-parallel. Hanapin ang current sa')} $r1 Ω ${_l('resistor, in mA', 'na resistor, sa mA')} ($_twoDp).',
        'answer': _dec(i1 * 1000),
        'hint': _l('Current divider: I₁ = I × R₂ / (R₁ + R₂): more current takes the smaller resistor.', 'Current divider: I₁ = I × R₂ / (R₁ + R₂): mas maraming current sa mas maliit na resistor.'),
        'why': 'I₁ = ${_dec(i, 1)} × $r2 / ${r1 + r2} = ${_dec(i1, 6)} A = ${_dec(i1 * 1000)} mA',
      };
    }
    // KCL at a node: what flows in flows out.
    final nIn = _in(2, 3), nOut = _in(1, 2);
    final ins = [for (var k = 0; k < nIn; k++) _in(1, 50) / 10], outs = [for (var k = 0; k < nOut; k++) _in(1, 30) / 10];
    final rest = ins.reduce((a, b) => a + b) - outs.reduce((a, b) => a + b);
    if (rest.abs() < .05) return null;
    return {
      'q': '${_l('Currents of', 'Mga current na')} ${ins.map((v) => '${_dec(v, 1)} A').join(', ')} ${_l('flow into a node and', 'ang pumapasok sa node at')} ${outs.map((v) => '${_dec(v, 1)} A').join(', ')} ${_l('flow out. Find the current in the last wire, in A (+ out of the node, − into it)', 'ang lumalabas. Hanapin ang current sa huling wire, sa A (+ palabas ng node, − papasok)')} ($_oneDp).',
      'answer': _dec(rest, 1),
      'hint': _l('KCL: the currents into a node equal the currents out.', 'KCL: ang current na pumapasok sa node ay katumbas ng lumalabas.'),
      'why': '${ins.map((v) => _dec(v, 1)).join(' + ')} − (${outs.map((v) => _dec(v, 1)).join(' + ')}) = ${_dec(rest, 1)} A',
    };
  }
  // Two meshes sharing a resistor: R1 and R3 in the left loop, R2 and R3 in the right, R3 in the middle.
  // Built from whole-number mesh currents so the source voltages come out whole.
  final r1 = _in(1, 20), r2 = _in(1, 20), r3 = _in(1, 20), i1 = _nz(-5, 5), i2 = _nz(-5, 5);
  final v1 = (r1 + r3) * i1 - r3 * i2, v2 = (r2 + r3) * i2 - r3 * i1, askFirst = _rng.nextBool();
  if (v1 == 0 || v2 == 0) return null;
  return {
    'q': '${_l('Two meshes share a', 'Dalawang mesh ang may iisang')} $r3 Ω ${_l('resistor. The left mesh has', 'na resistor. Ang kaliwang mesh ay may')} $r1 Ω ${_l('and a', 'at')} $v1 V ${_l('source; the right mesh has', 'na source; ang kanang mesh ay may')} $r2 Ω ${_l('and a', 'at')} $v2 V ${_l('source (both currents taken clockwise). '
        'Find the', 'na source (parehong current ay clockwise). Hanapin ang')} ${askFirst ? _l('left', 'kaliwang') : _l('right', 'kanang')} ${_l('mesh current, in A.', 'mesh current, sa A.')}',
    'answer': '${askFirst ? i1 : i2}',
    'hint': _l('KVL in each mesh: (R₁ + R₃)I₁ − R₃I₂ = V₁ and −R₃I₁ + (R₂ + R₃)I₂ = V₂; solve the pair.', 'KVL sa bawat mesh: (R₁ + R₃)I₁ − R₃I₂ = V₁ at −R₃I₁ + (R₂ + R₃)I₂ = V₂; lutasin ang pares.'),
    'why': '${r1 + r3}I₁ − ${r3}I₂ = $v1\n−${r3}I₁ + ${r2 + r3}I₂ = $v2\nI₁ = $i1 A, I₂ = $i2 A',
  };
}

// ----- AC: reactance and impedance -----
Map? _impedance(int level) {
  final f = _pick(const [50, 60, 100, 400, 1000, 5000]), l = _in(1, 500) / 1000, c = _in(1, 500) / 1e6; // H and F
  final xl = 2 * pi * f * l, xc = 1 / (2 * pi * f * c), r = _in(1, 200);
  if (level == 1) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('Find the reactance of a', 'Hanapin ang reactance ng')} ${_dec(l * 1000, 0)} mH ${_l('inductor at', 'na inductor sa')} $f Hz, ${_l('in Ω', 'sa Ω')} ($_twoDp).',
        'answer': _dec(xl),
        'hint': 'X_L = 2πfL',
        'why': 'X_L = 2π × $f × ${_dec(l, 3)} = ${_dec(xl)} Ω',
      };
    }
    return {
      'q': '${_l('Find the reactance of a', 'Hanapin ang reactance ng')} ${_dec(c * 1e6, 0)} μF ${_l('capacitor at', 'na capacitor sa')} $f Hz, ${_l('in Ω', 'sa Ω')} ($_twoDp).',
      'answer': _dec(xc),
      'hint': 'X_C = 1 / (2πfC)',
      'why': 'X_C = 1 / (2π × $f × ${_dec(c * 1e6, 0)} × 10⁻⁶) = ${_dec(xc)} Ω',
    };
  }
  final x = _in(1, 200), kind = _pick(const ['RL', 'RC']), z = sqrt(r * r + x * x);
  if (level == 2) {
    return {
      'q': '${_l('A series', 'Ang series')} $kind ${_l('circuit has', 'circuit ay may')} R = $r Ω ${_l('and', 'at')} ${kind == 'RL' ? 'X_L' : 'X_C'} = $x Ω. ${_l('Find the impedance, in Ω', 'Hanapin ang impedance, sa Ω')} ($_twoDp).',
      'answer': _dec(z),
      'hint': 'Z = √(R² + X²)',
      'why': 'Z = √($r² + $x²) = ${_dec(z)} Ω',
    };
  }
  switch (_rng.nextInt(3)) {
    case 0:
      final hz = 1 / (2 * pi * sqrt(l * c));
      return {
        'q': '${_l('Find the resonant frequency of a', 'Hanapin ang resonant frequency ng')} ${_dec(l * 1000, 0)} mH ${_l('inductor and a', 'na inductor at')} ${_dec(c * 1e6, 0)} μF ${_l('capacitor, in Hz', 'na capacitor, sa Hz')} ($_twoDp).',
        'answer': _dec(hz),
        'hint': 'f₀ = 1 / (2π√(LC))',
        'why': 'f₀ = 1 / (2π√(${_dec(l, 3)} × ${_dec(c * 1e6, 0)} × 10⁻⁶)) = ${_dec(hz)} Hz',
      };
    case 1:
      final xL = _in(1, 300), xC = _in(1, 300), zz = sqrt(r * r + pow(xL - xC, 2)), v = _in(10, 240), askAngle = _rng.nextBool();
      final angle = atan2(xL - xC, r) * 180 / pi;
      return {
        'q': '${_l('A series RLC circuit has', 'Ang series RLC circuit ay may')} R = $r Ω, X_L = $xL Ω, X_C = $xC Ω ${_l('across', 'sa')} $v V. '
            '${askAngle ? _l('Find the phase angle, in degrees (+ when the current lags)', 'Hanapin ang phase angle, sa degrees (+ kapag nahuhuli ang current)') : _l('Find the current, in mA', 'Hanapin ang current, sa mA')} ($_twoDp).',
        'answer': _dec(askAngle ? angle : v / zz * 1000),
        'hint': 'Z = √(R² + (X_L − X_C)²); I = V/Z; θ = atan((X_L − X_C)/R)',
        'why': 'Z = √($r² + ${xL - xC}²) = ${_dec(zz, 4)} Ω\n${askAngle ? 'θ = atan(${xL - xC}/$r) = ${_dec(angle)}°' : 'I = $v ÷ ${_dec(zz, 4)} = ${_dec(v / zz, 6)} A = ${_dec(v / zz * 1000)} mA'}',
      };
    default:
      final zz = sqrt(r * r + pow(xl - xc, 2));
      return {
        'q': '${_l('A series circuit has', 'Ang series circuit ay may')} R = $r Ω, L = ${_dec(l * 1000, 0)} mH ${_l('and', 'at')} C = ${_dec(c * 1e6, 0)} μF ${_l('at', 'sa')} $f Hz. ${_l('Find the impedance, in Ω', 'Hanapin ang impedance, sa Ω')} ($_twoDp).',
        'answer': _dec(zz),
        'hint': 'X_L = 2πfL, X_C = 1/(2πfC), Z = √(R² + (X_L − X_C)²)',
        'why': 'X_L = ${_dec(xl, 4)} Ω, X_C = ${_dec(xc, 4)} Ω\nZ = √($r² + ${_dec(xl - xc, 4)}²) = ${_dec(zz)} Ω',
      };
  }
}

// ----- Power factor -----
Map? _powerFactor(int level) {
  final v = _pick(const [110, 120, 220, 230, 240, 380, 440]), amps = _in(1, 500) / 10, pf = _in(50, 99) / 100;
  if (level == 1) {
    final p = v * amps * pf;
    return {
      'q': '${_l('A load draws', 'Ang load ay kumukuha ng')} ${_dec(amps, 1)} A ${_l('at', 'sa')} $v V ${_l('with a power factor of', 'na may power factor na')} ${_dec(pf)}. ${_l('Find the real power, in W', 'Hanapin ang real power, sa W')} ($_twoDp).',
      'answer': _dec(p),
      'hint': 'P = V × I × pf',
      'why': 'P = $v × ${_dec(amps, 1)} × ${_dec(pf)} = ${_dec(p)} W',
    };
  }
  final s = v * amps, p = s * pf, q = sqrt(s * s - p * p);
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final r = _in(1, 200), x = _in(1, 200), f = r / sqrt(r * r + x * x);
        return {
          'q': '${_l('A circuit has', 'Ang circuit ay may')} R = $r Ω ${_l('and', 'at')} X = $x Ω. ${_l('Find its power factor', 'Hanapin ang power factor nito')} ($_fourDp).',
          'answer': _dec(f, 4),
          'hint': 'pf = cos θ = R / Z',
          'why': 'Z = √($r² + $x²) = ${_dec(sqrt(r * r + x * x), 4)}\npf = $r ÷ ${_dec(sqrt(r * r + x * x), 4)} = ${_dec(f, 4)}',
        };
      case 1:
        return {
          'q': '${_l('A load draws', 'Ang load ay kumukuha ng')} ${_dec(amps, 1)} A ${_l('at', 'sa')} $v V, pf ${_dec(pf)}. ${_l('Find the reactive power, in VAR', 'Hanapin ang reactive power, sa VAR')} ($_twoDp).',
          'answer': _dec(q),
          'hint': 'S = VI; P = S·pf; Q = √(S² − P²)',
          'why': 'S = ${_dec(s)} VA, P = ${_dec(p)} W\nQ = √(${_dec(s)}² − ${_dec(p)}²) = ${_dec(q)} VAR',
        };
      default:
        final watts = _in(100, 20000);
        return {
          'q': '${_l('A motor uses', 'Ang motor ay gumagamit ng')} $watts W ${_l('at a power factor of', 'sa power factor na')} ${_dec(pf)}. ${_l('Find the apparent power, in VA', 'Hanapin ang apparent power, sa VA')} ($_twoDp).',
          'answer': _dec(watts / pf),
          'hint': 'S = P / pf',
          'why': 'S = $watts ÷ ${_dec(pf)} = ${_dec(watts / pf)} VA',
        };
    }
  }
  // Power factor correction: the capacitor kVAR needed.
  final kw = _in(5, 500), target = _in((pf * 100).round() + 1, 100) / 100, qc = kw * (tan(acos(pf)) - tan(acos(target)));
  return {
    'q': '${_l('A', 'Ang')} $kw kW ${_l('load runs at power factor', 'na load ay tumatakbo sa power factor na')} ${_dec(pf)}. ${_l('How many kVAR of capacitors raise it to', 'Ilang kVAR ng capacitor ang magpapataas nito sa')} ${_dec(target)}? ($_twoDp)',
    'answer': _dec(qc),
    'hint': 'Qc = P(tan θ₁ − tan θ₂), θ = acos(pf)',
    'why': 'tan(acos(${_dec(pf)})) = ${_dec(tan(acos(pf)), 4)}, tan(acos(${_dec(target)})) = ${_dec(tan(acos(target)), 4)}\nQc = $kw × (${_dec(tan(acos(pf)), 4)} − ${_dec(tan(acos(target)), 4)}) = ${_dec(qc)} kVAR',
  };
}

// ----- RC and RL time constants -----
Map? _timeConstant(int level) {
  final r = _in(1, 500) * 100, c = _in(1, 1000) / 1e6, tau = r * c; // Ω, F, s
  if (level == 1) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('Find the time constant of', 'Hanapin ang time constant ng')} $r Ω ${_l('and', 'at')} ${_dec(c * 1e6, 0)} μF ${_l('in series, in milliseconds', 'na naka-series, sa milliseconds')} ($_twoDp).',
        'answer': _dec(tau * 1000),
        'hint': 'τ = RC',
        'why': 'τ = $r × ${_dec(c * 1e6, 0)} × 10⁻⁶ = ${_dec(tau, 6)} s = ${_dec(tau * 1000)} ms',
      };
    }
    final l = _in(10, 2000) / 1000, rl = _in(1, 100);
    return {
      'q': '${_l('Find the time constant of a', 'Hanapin ang time constant ng')} ${_dec(l * 1000, 0)} mH ${_l('inductor with', 'na inductor na may')} $rl Ω, ${_l('in milliseconds', 'sa milliseconds')} ($_twoDp).',
      'answer': _dec(l / rl * 1000),
      'hint': 'τ = L / R',
      'why': 'τ = ${_dec(l, 3)} ÷ $rl = ${_dec(l / rl, 6)} s = ${_dec(l / rl * 1000)} ms',
    };
  }
  final v0 = _in(1, 48), charging = _rng.nextBool();
  // The time as shown, in ms to 2 places, so the answer uses exactly the number in the question.
  final ms = (tau * 1000 * _in(1, 30) / 10 * 100).round() / 100, t = ms / 1000;
  if (ms <= 0) return null;
  if (level == 2) {
    final v = charging ? v0 * (1 - exp(-t / tau)) : v0 * exp(-t / tau);
    return {
      'q': '${charging ? _l('A capacitor charges from 0 V through', 'Ang capacitor ay nagcha-charge mula 0 V sa pamamagitan ng') : _l('A capacitor charged to', 'Ang capacitor na naka-charge sa')}'
          '${charging ? ' $r Ω ${_l('from a', 'mula sa')} $v0 V ${_l('source', 'na source')}' : ' $v0 V ${_l('discharges through', 'ay nagdi-discharge sa')} $r Ω'}; C = ${_dec(c * 1e6, 0)} μF. '
          '${_l('Find the capacitor voltage after', 'Hanapin ang voltage ng capacitor pagkatapos ng')} ${_dec(ms)} ms ($_fourDp).',
      'answer': _dec(v, 4),
      'hint': charging ? 'V = V₀(1 − e^(−t/τ)), τ = RC' : 'V = V₀·e^(−t/τ), τ = RC',
      'why': 'τ = ${_dec(tau * 1000)} ms, t/τ = ${_dec(t / tau, 4)}\nV = $v0 × ${charging ? '(1 − e^(−${_dec(t / tau, 4)}))' : 'e^(−${_dec(t / tau, 4)})'} = ${_dec(v, 4)} V',
    };
  }
  // How long until the capacitor reaches a given voltage.
  final frac = _in(5, 95) / 100, target = v0 * frac, time = charging ? -tau * log(1 - frac) : -tau * log(frac);
  return {
    'q': '${charging ? '${_l('A capacitor charges from 0 V toward', 'Ang capacitor ay nagcha-charge mula 0 V papunta sa')} $v0 V' : '${_l('A capacitor discharges from', 'Ang capacitor ay nagdi-discharge mula')} $v0 V'} '
        '${_l('through', 'sa pamamagitan ng')} $r Ω, C = ${_dec(c * 1e6, 0)} μF. ${_l('How long until it reaches', 'Gaano katagal bago umabot sa')} ${_dec(target, 4)} V, ${_l('in milliseconds?', 'sa milliseconds?')} ($_twoDp)',
    'answer': _dec(time * 1000),
    'hint': charging ? 't = −τ ln(1 − V/V₀)' : 't = −τ ln(V/V₀)',
    'why': 'τ = ${_dec(tau * 1000)} ms\nt = −${_dec(tau * 1000)} × ln(${charging ? '1 − ' : ''}${_dec(frac)}) = ${_dec(time * 1000)} ms',
  };
}

// ----- Transformers -----
Map? _transformer(int level) {
  final n1 = _in(10, 2000), n2 = _in(10, 2000), v1 = _pick(const [110, 120, 220, 230, 240, 480, 2400, 13200]);
  if (n1 == n2) return null;
  final v2 = v1 * n2 / n1;
  if (level == 1) {
    return {
      'q': '${_l('A transformer has', 'Ang transformer ay may')} $n1 ${_l('turns on the primary and', 'na turns sa primary at')} $n2 ${_l('on the secondary. The primary is at', 'sa secondary. Ang primary ay nasa')} $v1 V. ${_l('Find the secondary voltage', 'Hanapin ang secondary voltage')} ($_twoDp).',
      'answer': _dec(v2),
      'hint': 'V₂ / V₁ = N₂ / N₁',
      'why': 'V₂ = $v1 × $n2 / $n1 = ${_dec(v2)} V',
    };
  }
  final i2 = _in(1, 200) / 10;
  if (level == 2) {
    final i1 = i2 * n2 / n1;
    return {
      'q': '${_l('An ideal transformer has', 'Ang ideal transformer ay may')} $n1 ${_l('primary and', 'na primary at')} $n2 ${_l('secondary turns. The secondary current is', 'na secondary turns. Ang secondary current ay')} ${_dec(i2, 1)} A. ${_l('Find the primary current, in mA', 'Hanapin ang primary current, sa mA')} ($_twoDp).',
      'answer': _dec(i1 * 1000),
      'hint': _l('Ideal: power in = power out, so I₁ / I₂ = N₂ / N₁.', 'Ideal: power in = power out, kaya I₁ / I₂ = N₂ / N₁.'),
      'why': 'I₁ = ${_dec(i2, 1)} × $n2 / $n1 = ${_dec(i1, 6)} A = ${_dec(i1 * 1000)} mA',
    };
  }
  final eff = _in(80, 99), pOut = v2 * i2, pIn = pOut / (eff / 100), i1 = pIn / v1;
  return {
    'q': '${_l('A transformer with', 'Ang transformer na may')} $n1:$n2 ${_l('turns runs from', 'na turns ay pinapagana ng')} $v1 V ${_l('and delivers', 'at nagbibigay ng')} ${_dec(i2, 1)} A. ${_l('Its efficiency is', 'Ang efficiency nito ay')} $eff%. ${_l('Find the primary current, in mA', 'Hanapin ang primary current, sa mA')} ($_twoDp).',
    'answer': _dec(i1 * 1000),
    'hint': _l('V₂ from the turns ratio; P_out = V₂I₂; P_in = P_out ÷ efficiency; I₁ = P_in ÷ V₁.', 'V₂ mula sa turns ratio; P_out = V₂I₂; P_in = P_out ÷ efficiency; I₁ = P_in ÷ V₁.'),
    'why': 'V₂ = ${_dec(v2, 4)} V, P_out = ${_dec(pOut, 4)} W\nP_in = ${_dec(pOut, 4)} ÷ ${_dec(eff / 100)} = ${_dec(pIn, 4)} W\nI₁ = ${_dec(pIn, 4)} ÷ $v1 = ${_dec(i1, 6)} A = ${_dec(i1 * 1000)} mA',
  };
}
