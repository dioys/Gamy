part of 'algebra.dart';

// ----- General physics (Nov 29): kinematics, projectile motion, Newton's laws, work and energy, momentum,
// electric circuits. g = 9.8 m/s² is written in every problem that needs it. Every level mixes several kinds
// of problem built from random parts (the no-repeat rule).

const _g = 9.8;
String get _gNote => '(g = 9.8 m/s²)';

// ----- Kinematics -----
Map? _kinematics(int level) {
  final u = _in(0, 30), a = _nz(-5, 8), t = _in(1, 15);
  if (level == 1) {
    final v = u + a * t;
    switch (_rng.nextInt(3)) {
      case 0:
        return {
          'q': '${_l('A car moving at', 'Ang kotseng tumatakbo sa')} $u m/s ${_l('accelerates at', 'ay bumibilis sa')} $a m/s² ${_l('for', 'sa loob ng')} $t s. ${_l('What is its final speed in m/s?', 'Ano ang huling bilis nito sa m/s?')}',
          'answer': '$v',
          'hint': 'v = u + at',
          'why': '$u + ($a)($t) = $v m/s',
        };
      case 1:
        if (v == u) return null;
        return {
          'q': '${_l('A body goes from', 'Ang isang bagay ay mula')} $u m/s ${_l('to', 'hanggang')} $v m/s ${_l('in', 'sa loob ng')} $t s. ${_l('What is its acceleration in m/s²?', 'Ano ang acceleration nito sa m/s²?')}',
          'answer': '$a',
          'hint': 'a = (v − u) / t',
          'why': '($v − $u) ÷ $t = $a m/s²',
        };
      default:
        final d = _in(10, 900), time = _in(2, 120);
        return {
          'q': '${_l('A runner covers', 'Ang runner ay nakatakbo ng')} $d m ${_l('in', 'sa loob ng')} $time s. ${_l('What is the average speed in m/s?', 'Ano ang average speed sa m/s?')} ($_twoDp)',
          'answer': _dec(d / time),
          'hint': _l('Average speed = distance ÷ time.', 'Average speed = layo ÷ oras.'),
          'why': '$d ÷ $time = ${_dec(d / time)} m/s',
        };
    }
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final s = u * t + .5 * a * t * t;
      return {
        'q': '${_l('Starting at', 'Simula sa')} $u m/s ${_l('with an acceleration of', 'na may acceleration na')} $a m/s², ${_l('how far does a body travel in', 'gaano kalayo ang nalakbay ng bagay sa loob ng')} $t s? ${_l('(in m)', '(sa m)')} ($_oneDp)',
        'answer': _dec(s, 1),
        'hint': 's = ut + ½at²',
        'why': '$u($t) + ½($a)($t)² = ${_dec(s, 1)} m',
      };
    }
    final v = _in(1, 40), s = _in(5, 300), acc = (v * v - u * u) / (2 * s);
    if (v == u) return null;
    return {
      'q': '${_l('A body speeds from', 'Ang bagay ay bumilis mula')} $u m/s ${_l('to', 'hanggang')} $v m/s ${_l('over', 'sa layong')} $s m. ${_l('What is its acceleration in m/s²?', 'Ano ang acceleration nito sa m/s²?')} ($_twoDp)',
      'answer': _dec(acc),
      'hint': 'v² = u² + 2as',
      'why': '($v² − $u²) ÷ (2 × $s) = ${_dec(acc)} m/s²',
    };
  }
  if (_rng.nextBool()) {
    final h = _in(2, 300), time = sqrt(2 * h / _g), speed = _g * time, askTime = _rng.nextBool();
    return {
      'q': '${_l('A stone is dropped from', 'Ang bato ay binitawan mula sa')} $h m. ${askTime ? _l('How long does it take to hit the ground, in s?', 'Gaano katagal bago tumama sa lupa, sa s?') : _l('How fast is it going when it hits the ground, in m/s?', 'Gaano kabilis ito pagtama sa lupa, sa m/s?')} $_gNote ($_twoDp)',
      'answer': _dec(askTime ? time : speed),
      'hint': askTime ? 'h = ½gt²  →  t = √(2h/g)' : 'v = √(2gh)',
      'why': askTime ? '√(2 × $h ÷ 9.8) = ${_dec(time)} s' : '√(2 × 9.8 × $h) = ${_dec(speed)} m/s',
    };
  }
  final up = _in(3, 50), top = up * up / (2 * _g), toTop = up / _g, askHeight = _rng.nextBool();
  return {
    'q': '${_l('A ball is thrown straight up at', 'Ang bola ay inihagis pataas sa')} $up m/s. ${askHeight ? _l('How high does it go, in m?', 'Gaano ito kataas aabot, sa m?') : _l('How long until it comes back down to the hand, in s?', 'Gaano katagal bago bumalik sa kamay, sa s?')} $_gNote ($_twoDp)',
    'answer': _dec(askHeight ? top : 2 * toTop),
    'hint': askHeight ? 'h = u² / 2g' : 't = 2u / g',
    'why': askHeight ? '$up² ÷ (2 × 9.8) = ${_dec(top)} m' : '2 × $up ÷ 9.8 = ${_dec(2 * toTop)} s',
  };
}

// ----- Projectile motion -----
Map? _projectile(int level) {
  if (level == 1) {
    final h = _in(2, 200), v = _in(2, 60), time = sqrt(2 * h / _g), range = v * time, askRange = _rng.nextBool();
    return {
      'q': '${_l('A ball rolls off a', 'Ang bola ay gumulong mula sa')} $h-m ${_l('high table at', 'taas na mesa sa bilis na')} $v m/s. ${askRange ? _l('How far from the table does it land, in m?', 'Gaano kalayo sa mesa ito babagsak, sa m?') : _l('How long is it in the air, in s?', 'Gaano katagal ito nasa ere, sa s?')} $_gNote ($_twoDp)',
      'answer': _dec(askRange ? range : time),
      'hint': _l('Fall time t = √(2h/g); the sideways speed stays the same: range = v × t.', 'Oras ng pagbagsak t = √(2h/g); hindi nagbabago ang bilis pagilid: range = v × t.'),
      'why': 't = √(2 × $h ÷ 9.8) = ${_dec(time)} s${askRange ? '\n$v × ${_dec(time)} = ${_dec(range)} m' : ''}',
    };
  }
  final v = _in(5, 80), angle = _in(10, 80), r = _rad(angle);
  if (level == 2) {
    final (String ask, double value, String how) = switch (_rng.nextInt(3)) {
      0 => (_l('range (in m)', 'range (sa m)'), v * v * sin(2 * r) / _g, 'R = v² sin 2θ / g'),
      1 => (_l('maximum height (in m)', 'pinakamataas na taas (sa m)'), pow(v * sin(r), 2) / (2 * _g), 'H = (v sin θ)² / 2g'),
      _ => (_l('time of flight (in s)', 'oras sa ere (sa s)'), 2 * v * sin(r) / _g, 'T = 2v sin θ / g'),
    };
    return {
      'q': '${_l('A ball is kicked at', 'Ang bola ay sinipa sa')} $v m/s, $angle° ${_l('above level ground. What is its', 'mula sa patag na lupa. Ano ang')} $ask? $_gNote ($_twoDp)',
      'answer': _dec(value),
      'hint': how,
      'why': '$how = ${_dec(value)}',
    };
  }
  // From a height: solve y = h + v sinθ t − ½gt² = 0 for t, then the range.
  final h = _in(1, 80), vy = v * sin(r), vx = v * cos(r), time = (vy + sqrt(vy * vy + 2 * _g * h)) / _g, range = vx * time;
  return {
    'q': '${_l('A ball is thrown at', 'Ang bola ay inihagis sa')} $v m/s, $angle° ${_l('above the horizontal, from', 'mula sa pahalang, mula sa')} $h m ${_l('above the ground. How far away does it land, in m?', 'na taas. Gaano kalayo ito babagsak, sa m?')} $_gNote ($_twoDp)',
    'answer': _dec(range),
    'hint': _l('Find the time from h + v sinθ·t − ½gt² = 0 (quadratic formula), then range = v cosθ × t.', 'Hanapin ang oras mula sa h + v sinθ·t − ½gt² = 0 (quadratic formula), tapos range = v cosθ × t.'),
    'why': 'vₓ = ${_dec(vx)}, v_y = ${_dec(vy)}\nt = (${_dec(vy)} + √(${_dec(vy)}² + 2 × 9.8 × $h)) ÷ 9.8 = ${_dec(time)} s\n${_dec(vx)} × ${_dec(time)} = ${_dec(range)} m',
  };
}

// ----- Newton's laws -----
Map? _newton(int level) {
  final m = _in(1, 200), a = _in(1, 50) / 2;
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        return {
          'q': '${_l('What net force gives a', 'Anong net force ang magbibigay sa')} $m-kg ${_l('cart an acceleration of', 'na cart ng acceleration na')} ${_dec(a, 1)} m/s²? ${_l('(in N)', '(sa N)')}',
          'answer': _dec(m * a, 1),
          'hint': 'F = ma',
          'why': '$m × ${_dec(a, 1)} = ${_dec(m * a, 1)} N',
        };
      case 1:
        final f = _in(5, 2000);
        return {
          'q': '${_l('A net force of', 'Ang net force na')} $f N ${_l('acts on a', 'ay kumikilos sa')} $m-kg ${_l('body. What is its acceleration in m/s²?', 'na bagay. Ano ang acceleration nito sa m/s²?')} ($_twoDp)',
          'answer': _dec(f / m),
          'hint': 'a = F / m',
          'why': '$f ÷ $m = ${_dec(f / m)} m/s²',
        };
      default:
        return {
          'q': '${_l('What is the weight of a', 'Ano ang timbang ng')} $m-kg ${_l('person, in newtons?', 'na tao, sa newtons?')} $_gNote',
          'answer': _dec(m * _g, 1),
          'hint': 'W = mg',
          'why': '$m × 9.8 = ${_dec(m * _g, 1)} N',
        };
    }
  }
  if (level == 2) {
    final mu = _in(5, 60) / 100, push = m * _g * mu + _in(5, 400), acc = (push - mu * m * _g) / m;
    return {
      'q': '${_l('A', 'Ang')} $m-kg ${_l('box is pushed with', 'na kahon ay itinutulak ng')} ${_dec(push, 1)} N ${_l('across a floor with μ =', 'sa sahig na may μ =')} ${_dec(mu)}. '
          '${_l('What is its acceleration in m/s²?', 'Ano ang acceleration nito sa m/s²?')} $_gNote ($_twoDp)',
      'answer': _dec(acc),
      'hint': _l('Friction = μmg; a = (push − friction) / m.', 'Friction = μmg; a = (tulak − friction) / m.'),
      'why': '${_l('Friction', 'Friction')} = ${_dec(mu)} × $m × 9.8 = ${_dec(mu * m * _g, 2)} N\n(${_dec(push, 1)} − ${_dec(mu * m * _g, 2)}) ÷ $m = ${_dec(acc)} m/s²',
    };
  }
  if (_rng.nextBool()) {
    final angle = _in(15, 60), mu = _in(0, 40) / 100, acc = _g * (sin(_rad(angle)) - mu * cos(_rad(angle)));
    if (acc <= 0) return null;
    return {
      'q': '${_l('A block slides down a', 'Ang block ay dumudulas pababa sa')} $angle° ${_l('slope with μ =', 'na dalisdis na may μ =')} ${_dec(mu)}. ${_l('What is its acceleration in m/s²?', 'Ano ang acceleration nito sa m/s²?')} $_gNote ($_twoDp)',
      'answer': _dec(acc),
      'hint': 'a = g(sin θ − μ cos θ)',
      'why': '9.8 × (sin $angle° − ${_dec(mu)} × cos $angle°) = ${_dec(acc)} m/s²',
    };
  }
  final m1 = _in(2, 40), m2 = _in(1, 39), acc = (m1 - m2).abs() * _g / (m1 + m2), tension = 2 * m1 * m2 * _g / (m1 + m2), askT = _rng.nextBool();
  if (m1 == m2) return null;
  return {
    'q': '${_l('Two masses,', 'Dalawang mass,')} $m1 kg ${_l('and', 'at')} $m2 kg, ${_l('hang over a frictionless pulley (Atwood machine). What is the', 'ay nakasabit sa pulley na walang friction (Atwood machine). Ano ang')} '
        '${askT ? _l('tension in the string, in N', 'tension sa tali, sa N') : _l('acceleration, in m/s²', 'acceleration, sa m/s²')}? $_gNote ($_twoDp)',
    'answer': _dec(askT ? tension : acc),
    'hint': askT ? 'T = 2m₁m₂g / (m₁ + m₂)' : 'a = (m₁ − m₂)g / (m₁ + m₂)',
    'why': askT ? '2 × $m1 × $m2 × 9.8 ÷ ${m1 + m2} = ${_dec(tension)} N' : '|$m1 − $m2| × 9.8 ÷ ${m1 + m2} = ${_dec(acc)} m/s²',
  };
}

// ----- Work, energy and power -----
Map? _energy(int level) {
  final m = _in(1, 100), v = _in(1, 40), h = _in(1, 100);
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        final f = _in(5, 500), d = _in(1, 100), angle = _pick(const [0, 0, 30, 45, 60]), w = f * d * cos(_rad(angle));
        return {
          'q': '${_l('A force of', 'Ang force na')} $f N ${_l('pulls a sled', 'ay humihila ng sled nang')} $d m${angle == 0 ? '' : _l(', at $angle° to the ground', ', sa $angle° mula sa lupa')}. ${_l('How much work is done, in J?', 'Gaano karaming work ang nagawa, sa J?')} ($_oneDp)',
          'answer': _dec(w, 1),
          'hint': 'W = Fd cos θ',
          'why': '$f × $d${angle == 0 ? '' : ' × cos $angle°'} = ${_dec(w, 1)} J',
        };
      case 1:
        return {
          'q': '${_l('What is the kinetic energy of a', 'Ano ang kinetic energy ng')} $m-kg ${_l('body moving at', 'na bagay na gumagalaw sa')} $v m/s, ${_l('in J?', 'sa J?')} ($_oneDp)',
          'answer': _dec(.5 * m * v * v, 1),
          'hint': 'KE = ½mv²',
          'why': '½ × $m × $v² = ${_dec(.5 * m * v * v, 1)} J',
        };
      default:
        return {
          'q': '${_l('What is the potential energy of a', 'Ano ang potential energy ng')} $m-kg ${_l('box lifted', 'na kahong itinaas nang')} $h m? ${_l('(in J)', '(sa J)')} $_gNote ($_oneDp)',
          'answer': _dec(m * _g * h, 1),
          'hint': 'PE = mgh',
          'why': '$m × 9.8 × $h = ${_dec(m * _g * h, 1)} J',
        };
    }
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final t = _in(2, 120), power = m * _g * h / t;
      return {
        'q': '${_l('A motor lifts a', 'Ang motor ay nagtataas ng')} $m-kg ${_l('load', 'na karga nang')} $h m ${_l('in', 'sa loob ng')} $t s. ${_l('What is its power in watts?', 'Ano ang power nito sa watts?')} $_gNote ($_twoDp)',
        'answer': _dec(power),
        'hint': 'P = W / t = mgh / t',
        'why': '$m × 9.8 × $h ÷ $t = ${_dec(power)} W',
      };
    }
    final speed = sqrt(2 * _g * h);
    return {
      'q': '${_l('A roller coaster starts from rest', 'Ang roller coaster ay nagsimula mula sa pahinga')} $h m ${_l('above the bottom. How fast is it at the bottom, in m/s? (no friction)', 'mula sa ibaba. Gaano kabilis ito sa ibaba, sa m/s? (walang friction)')} $_gNote ($_twoDp)',
      'answer': _dec(speed),
      'hint': _l('mgh = ½mv², so v = √(2gh).', 'mgh = ½mv², kaya v = √(2gh).'),
      'why': '√(2 × 9.8 × $h) = ${_dec(speed)} m/s',
    };
  }
  if (_rng.nextBool()) {
    final k = _in(50, 2000), x = _in(1, 50) / 100, speed = x * sqrt(k / m);
    return {
      'q': '${_l('A spring with k =', 'Ang spring na may k =')} $k N/m ${_l('is pushed in', 'ay itinulak nang')} ${_dec(x)} m ${_l('and launches a', 'at naglunsad ng')} $m-kg ${_l('block. How fast does the block leave, in m/s? (no friction)', 'na block. Gaano kabilis umalis ang block, sa m/s? (walang friction)')} ($_twoDp)',
      'answer': _dec(speed),
      'hint': '½kx² = ½mv²  →  v = x√(k/m)',
      'why': '${_dec(x)} × √($k ÷ $m) = ${_dec(speed)} m/s',
    };
  }
  final input = _in(100, 5000), eff = _in(20, 95), t = _in(5, 300), out = input * eff / 100, work = out * t;
  return {
    'q': '${_l('A machine takes in', 'Ang makina ay kumukuha ng')} $input W ${_l('and is', 'at')} $eff% ${_l('efficient. How much useful work does it do in', 'efficient. Gaano karaming useful work ang nagagawa nito sa loob ng')} $t s, ${_l('in J?', 'sa J?')}',
    // Shown exactly (2 places): the steps used to show 1168.9 × 142 = 165985.2, which doesn't multiply out.
    'answer': _dec(work),
    'hint': _l('Useful power = efficiency × input; work = power × time.', 'Useful power = efficiency × input; work = power × oras.'),
    'why': '$input × $eff% = ${_dec(out)} W\n${_dec(out)} × $t = ${_dec(work)} J',
  };
}

// ----- Momentum and collisions -----
Map? _momentum(int level) {
  final m1 = _in(1, 100), m2 = _in(1, 100), u1 = _nz(-20, 30), u2 = _in(-20, 20);
  if (level == 1) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('What is the momentum of a', 'Ano ang momentum ng')} $m1-kg ${_l('body moving at', 'na bagay na gumagalaw sa')} $u1 m/s? ${_l('(in kg·m/s)', '(sa kg·m/s)')}',
        'answer': '${m1 * u1}',
        'hint': 'p = mv',
        'why': '$m1 × $u1 = ${m1 * u1} kg·m/s',
      };
    }
    final f = _in(10, 5000), dt = _in(1, 100) / 100;
    return {
      'q': '${_l('A force of', 'Ang force na')} $f N ${_l('acts for', 'ay kumilos nang')} ${_dec(dt)} s. ${_l('What is the impulse in N·s?', 'Ano ang impulse sa N·s?')}',
      'answer': _dec(f * dt),
      'hint': 'J = FΔt',
      'why': '$f × ${_dec(dt)} = ${_dec(f * dt)} N·s',
    };
  }
  if (level == 2) {
    final v = (m1 * u1 + m2 * u2) / (m1 + m2);
    return {
      'q': '${_l('A', 'Ang')} $m1-kg ${_l('cart at', 'na cart sa')} $u1 m/s ${_l('hits a', 'ay bumangga sa')} $m2-kg ${_l('cart at', 'na cart sa')} $u2 m/s ${_l('and they stick together. What is their speed after, in m/s?', 'at nagdikit sila. Ano ang bilis nila pagkatapos, sa m/s?')} '
          '(${_l('negative means the other way', 'negative ay pabaligtad')}, $_twoDp)',
      'answer': _dec(v),
      'hint': 'm₁u₁ + m₂u₂ = (m₁ + m₂)v',
      'why': '($m1 × $u1 + $m2 × $u2) ÷ ${m1 + m2} = ${_dec(v)} m/s',
    };
  }
  if (_rng.nextBool()) {
    final v1 = ((m1 - m2) * u1 + 2 * m2 * u2) / (m1 + m2), v2 = ((m2 - m1) * u2 + 2 * m1 * u1) / (m1 + m2), first = _rng.nextBool();
    return {
      'q': '${_l('A', 'Ang')} $m1-kg ${_l('ball at', 'na bola sa')} $u1 m/s ${_l('collides elastically, head-on, with a', 'ay bumangga nang elastic at harapan sa')} $m2-kg ${_l('ball at', 'na bola sa')} $u2 m/s. '
          '${_l('What is the velocity of the', 'Ano ang velocity ng')} ${first ? '$m1-kg' : '$m2-kg'} ${_l('ball after, in m/s?', 'na bola pagkatapos, sa m/s?')} ($_twoDp)',
      'answer': _dec(first ? v1 : v2),
      'hint': 'v₁ = ((m₁ − m₂)u₁ + 2m₂u₂)/(m₁ + m₂);  v₂ = ((m₂ − m₁)u₂ + 2m₁u₁)/(m₁ + m₂)',
      'why': first ? '((${m1 - m2}) × $u1 + 2 × $m2 × $u2) ÷ ${m1 + m2} = ${_dec(v1)} m/s' : '((${m2 - m1}) × $u2 + 2 × $m1 × $u1) ÷ ${m1 + m2} = ${_dec(v2)} m/s',
    };
  }
  final gun = _in(2, 10), bullet = _in(5, 50) / 1000, speed = _in(200, 900), recoil = bullet * speed / gun;
  return {
    'q': '${_l('A', 'Ang')} $gun-kg ${_l('rifle fires a', 'na riple ay nagpaputok ng')} ${_dec(bullet * 1000)}-g ${_l('bullet at', 'na bala sa')} $speed m/s. ${_l('What is the rifle\'s recoil speed in m/s?', 'Ano ang recoil speed ng riple sa m/s?')} ($_twoDp)',
    'answer': _dec(recoil),
    'hint': _l('Momentum before = 0, so m_gun × v_gun = m_bullet × v_bullet.', 'Momentum bago = 0, kaya m_gun × v_gun = m_bullet × v_bullet.'),
    'why': '${_dec(bullet, 3)} × $speed ÷ $gun = ${_dec(recoil)} m/s',
  };
}

// ----- Electric circuits -----
Map? _circuits(int level) {
  final r = [for (var i = 0; i < 4; i++) _in(1, 100) * 1.0];
  if (level == 1) {
    final v = _in(1, 240), current = v / r[0];
    switch (_rng.nextInt(3)) {
      case 0:
        return {
          'q': '${_l('A', 'Ang')} ${_dec(r[0])}-Ω ${_l('resistor is connected to', 'na resistor ay nakakonekta sa')} $v V. ${_l('What current flows, in A?', 'Anong current ang dumadaloy, sa A?')} (${_l('to 3 decimal places', 'hanggang 3 decimal places')})',
          'answer': _dec(current, 3),
          'hint': "Ohm's law: I = V / R",
          'why': '$v ÷ ${_dec(r[0])} = ${_dec(current, 3)} A',
        };
      case 1:
        final i = _in(1, 200) / 100;
        return {
          'q': '${_dec(i)} A ${_l('flows through a', 'ang dumadaloy sa')} ${_dec(r[0])}-Ω ${_l('resistor. What is the voltage across it, in V?', 'na resistor. Ano ang voltage dito, sa V?')}',
          'answer': _dec(i * r[0]),
          'hint': 'V = IR',
          'why': '${_dec(i)} × ${_dec(r[0])} = ${_dec(i * r[0])} V',
        };
      default:
        final i = _in(1, 200) / 100;
        return {
          'q': '${_l('An appliance on', 'Ang appliance sa')} $v V ${_l('draws', 'ay kumukuha ng')} ${_dec(i)} A. ${_l('What is its power in W?', 'Ano ang power nito sa W?')}',
          'answer': _dec(v * i),
          'hint': 'P = VI',
          'why': '$v × ${_dec(i)} = ${_dec(v * i)} W',
        };
    }
  }
  final n = _in(2, 4), parts = r.take(n).toList();
  if (level == 2) {
    final series = _rng.nextBool(), total = series ? parts.reduce((a, b) => a + b) : 1 / parts.map((x) => 1 / x).reduce((a, b) => a + b);
    return {
      'q': '${_l('Find the total resistance of', 'Hanapin ang kabuuang resistance ng')} ${parts.map((x) => '${_dec(x)} Ω').join(', ')} ${series ? _l('in series', 'na naka-series') : _l('in parallel', 'na naka-parallel')}. ($_twoDp)',
      'answer': _dec(total),
      'hint': series ? 'R = R₁ + R₂ + …' : '1/R = 1/R₁ + 1/R₂ + …',
      'why': series ? '${parts.map((x) => _dec(x)).join(' + ')} = ${_dec(total)} Ω' : '1/R = ${parts.map((x) => '1/${_dec(x)}').join(' + ')}  →  R = ${_dec(total)} Ω',
    };
  }
  if (_rng.nextBool()) {
    // R1 in series with (R2 ∥ R3)
    final v = _in(5, 240), par = r[1] * r[2] / (r[1] + r[2]), total = r[0] + par, current = v / total, askV1 = _rng.nextBool();
    return {
      'q': '${_dec(r[0])} Ω ${_l('is in series with', 'ay naka-series sa')} ${_dec(r[1])} Ω ${_l('and', 'at')} ${_dec(r[2])} Ω ${_l('in parallel, on a', 'na naka-parallel, sa')} $v-V ${_l('supply. What is the', 'na supply. Ano ang')} '
          '${askV1 ? _l('voltage across the', 'voltage sa') : _l('total current, in A', 'kabuuang current, sa A')}${askV1 ? ' ${_dec(r[0])}-Ω ${_l('resistor, in V', 'na resistor, sa V')}' : ''}? (${_l('to 3 decimal places', 'hanggang 3 decimal places')})',
      'answer': _dec(askV1 ? current * r[0] : current, 3),
      'hint': _l('Combine the parallel pair first, add the series resistor, then I = V/R.', 'Pagsamahin muna ang parallel, idagdag ang series, tapos I = V/R.'),
      'why': '${_dec(r[1])} ∥ ${_dec(r[2])} = ${_dec(par, 3)} Ω;  R = ${_dec(total, 3)} Ω\nI = $v ÷ ${_dec(total, 3)} = ${_dec(current, 3)} A'
          '${askV1 ? '\nV = ${_dec(current, 3)} × ${_dec(r[0])} = ${_dec(current * r[0], 3)} V' : ''}',
    };
  }
  final watts = _in(5, 300) * 10, hours = _in(1, 24), days = _in(1, 31), rate = _in(800, 1500) / 100, kwh = watts * hours * days / 1000, cost = kwh * rate;
  return {
    'q': '${_l('A', 'Ang')} $watts-W ${_l('appliance runs', 'na appliance ay tumatakbo nang')} $hours ${_l('hours a day for', 'oras bawat araw sa loob ng')} $days ${_l('days. Electricity costs', 'araw. Ang kuryente ay')} ₱${_dec(rate)} ${_l('per kWh. What is the cost?', 'bawat kWh. Magkano ang gastos?')} ($_twoDp)',
    'answer': _dec(cost),
    'hint': _l('kWh = W × hours × days ÷ 1000; cost = kWh × rate.', 'kWh = W × oras × araw ÷ 1000; gastos = kWh × rate.'),
    'why': '$watts × $hours × $days ÷ 1000 = ${_dec(kwh)} kWh\n${_dec(kwh)} × ₱${_dec(rate)} = ₱${_dec(cost)}',
  };
}
