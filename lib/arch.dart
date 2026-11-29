part of 'algebra.dart';

// ----- Architecture (Nov 29): scale drawings, floor area and building ratios, stairs, roofs, windows (light and
// air), cost estimates. Building rules are given in each question, so nothing depends on one country's code.

// ----- Scale drawings -----
Map? _scale(int level) {
  final n = _pick(const [20, 25, 50, 75, 100, 125, 200, 250, 500, 1000]);
  if (level == 1) {
    final cm = _in(5, 400) / 10, m = cm * n / 100;
    return {
      'q': '${_l('On a', 'Sa')} 1:$n ${_l('drawing, a wall measures', 'na drawing, ang pader ay may sukat na')} ${_dec(cm, 1)} cm. ${_l('How long is the real wall, in m?', 'Gaano kahaba ang totoong pader, sa m?')} ($_twoDp)',
      'answer': _dec(m),
      'hint': _l('Real = drawing × scale number.', 'Totoo = drawing × scale number.'),
      'why': '${_dec(cm, 1)} cm × $n = ${_dec(cm * n)} cm = ${_dec(m)} m',
    };
  }
  if (level == 2) {
    final m = _in(5, 500) / 10, mm = m * 1000 / n;
    return {
      'q': '${_l('A room is', 'Ang kuwarto ay')} ${_dec(m, 1)} m ${_l('long. How long is it on a', 'ang haba. Gaano ito kahaba sa')} 1:$n ${_l('drawing, in mm?', 'na drawing, sa mm?')} ($_twoDp)',
      'answer': _dec(mm),
      'hint': _l('Drawing = real ÷ scale number (change m to mm first).', 'Drawing = totoo ÷ scale number (gawing mm muna ang m).'),
      'why': '${_dec(m * 1000)} mm ÷ $n = ${_dec(mm)} mm',
    };
  }
  if (_rng.nextBool()) {
    // Areas scale by the square.
    final cm2 = _in(10, 2000) / 10, m2 = cm2 * n * n / 10000;
    return {
      'q': '${_l('On a', 'Sa')} 1:$n ${_l('plan, a lot covers', 'na plano, ang lote ay may')} ${_dec(cm2, 1)} cm². ${_l('Find its real area, in m²', 'Hanapin ang totoong area nito, sa m²')} ($_twoDp).',
      'answer': _dec(m2),
      'hint': _l('Areas scale by the square: real area = drawing area × n².', 'Ang area ay naka-square: totoong area = drawing area × n².'),
      'why': '${_dec(cm2, 1)} × $n² = ${_dec(cm2 * n * n)} cm² = ${_dec(m2)} m²',
    };
  }
  final m = _in(2, 60), mm = m * 1000 ~/ n;
  if (mm * n != m * 1000) return null;
  return {
    'q': '${_l('A', 'Ang')} $m-m ${_l('wall is drawn', 'na pader ay iginuhit na')} $mm mm ${_l('long. The scale is 1 : what?', 'ang haba. Ang scale ay 1 : ano?')}',
    'answer': '$n',
    'hint': _l('Scale number = real ÷ drawing, in the same units.', 'Scale number = totoo ÷ drawing, sa parehong units.'),
    'why': '${m * 1000} mm ÷ $mm mm = $n  →  1:$n',
  };
}

// ----- Floor area and building ratios -----
Map? _floorArea(int level) {
  if (level == 1) {
    if (_rng.nextBool()) {
      final l = _in(20, 150) / 10, w = _in(20, 120) / 10;
      return {
        'q': '${_l('A room is', 'Ang kuwarto ay')} ${_dec(l, 1)} m × ${_dec(w, 1)} m. ${_l('Find its floor area, in m²', 'Hanapin ang floor area nito, sa m²')} ($_twoDp).',
        'answer': _dec(l * w),
        'hint': 'A = L × W',
        'why': '${_dec(l, 1)} × ${_dec(w, 1)} = ${_dec(l * w)} m²',
      };
    }
    // An L-shaped plan: the big rectangle minus the cut-out corner.
    final l = _in(6, 20), w = _in(5, 15), cl = _in(1, l - 2), cw = _in(1, w - 2), a = l * w - cl * cw;
    return {
      'q': '${_l('An L-shaped house is', 'Ang L-shaped na bahay ay')} $l m × $w m ${_l('with a', 'na may')} $cl m × $cw m ${_l('corner cut out. Find its floor area, in m².', 'na sulok na tinanggal. Hanapin ang floor area nito, sa m².')}',
      'answer': '$a',
      'hint': _l('Whole rectangle minus the missing corner.', 'Buong rectangle bawas ang nawawalang sulok.'),
      'why': '$l × $w − $cl × $cw = ${l * w} − ${cl * cw} = $a m²',
    };
  }
  final lot = _in(100, 5000), far = _in(5, 60) / 10, cover = _in(40, 90);
  if (level == 2) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('A lot is', 'Ang lote ay')} $lot m² ${_l('and the floor area ratio (FAR) is', 'at ang floor area ratio (FAR) ay')} ${_dec(far, 1)}. ${_l('Find the largest total floor area allowed, in m²', 'Hanapin ang pinakamalaking kabuuang floor area na pinapayagan, sa m²')} ($_twoDp).',
        'answer': _dec(lot * far),
        'hint': 'GFA = FAR × lot area',
        'why': '${_dec(far, 1)} × $lot = ${_dec(lot * far)} m²',
      };
    }
    return {
      'q': '${_l('A', 'Ang')} $lot-m² ${_l('lot allows', 'na lote ay pinapayagan ang')} $cover% ${_l('lot coverage. Find the largest building footprint, in m²', 'na lot coverage. Hanapin ang pinakamalaking building footprint, sa m²')} ($_twoDp).',
      'answer': _dec(lot * cover / 100),
      'hint': _l('Footprint = lot area × coverage.', 'Footprint = lot area × coverage.'),
      'why': '$lot × ${_dec(cover / 100)} = ${_dec(lot * cover / 100)} m²',
    };
  }
  // How many full floors fit: total floor area ÷ footprint, rounded down.
  final floors = (lot * far / (lot * cover / 100)).floor();
  if (floors < 1) return null;
  return {
    'q': '${_l('A', 'Ang')} $lot-m² ${_l('lot has FAR', 'na lote ay may FAR na')} ${_dec(far, 1)} ${_l('and', 'at')} $cover% ${_l('lot coverage. If every floor uses the full footprint, how many full floors can be built?', 'na lot coverage. Kung bawat palapag ay gagamit ng buong footprint, ilang buong palapag ang maitatayo?')}',
    'answer': '$floors',
    'hint': _l('Floors = (FAR × lot) ÷ footprint, rounded down.', 'Palapag = (FAR × lot) ÷ footprint, i-round down.'),
    'why': 'GFA = ${_dec(lot * far)} m²; ${_l('footprint', 'footprint')} = ${_dec(lot * cover / 100)} m²\n${_dec(lot * far)} ÷ ${_dec(lot * cover / 100)} = ${_dec(far / (cover / 100))}  →  $floors',
  };
}

// ----- Stairs -----
Map? _stairs(int level) {
  final height = _in(250, 450) * 10, maxRiser = _pick(const [170, 175, 180, 190, 200]);
  final risers = (height / maxRiser).ceil(), riser = height / risers;
  if (level == 1) {
    return {
      'q': '${_l('The floor-to-floor height is', 'Ang taas mula sahig hanggang sahig ay')} $height mm ${_l('and a riser may be at most', 'at ang riser ay hanggang')} $maxRiser mm. ${_l('How many risers are needed?', 'Ilang riser ang kailangan?')}',
      'answer': '$risers',
      'hint': _l('Risers = height ÷ largest riser, rounded up.', 'Risers = taas ÷ pinakamataas na riser, i-round up.'),
      'why': '$height ÷ $maxRiser = ${_dec(height / maxRiser)}  →  $risers',
    };
  }
  final sum = _pick(const [600, 610, 620, 630, 640]), tread = sum - 2 * riser;
  if (level == 2) {
    if (_rng.nextBool()) {
      return {
        'q': '$height mm ${_l('floor to floor, with', 'mula sahig hanggang sahig, na may')} $risers ${_l('equal risers. Find the riser height, in mm', 'na pantay na riser. Hanapin ang taas ng riser, sa mm')} ($_twoDp).',
        'answer': _dec(riser),
        'hint': _l('Riser = height ÷ number of risers.', 'Riser = taas ÷ bilang ng riser.'),
        'why': '$height ÷ $risers = ${_dec(riser)} mm',
      };
    }
    return {
      'q': '${_l('A stair has risers of', 'Ang hagdan ay may riser na')} ${_dec(riser)} mm. ${_l('Using the rule 2R + T =', 'Gamit ang rule na 2R + T =')} $sum mm, ${_l('find the tread, in mm', 'hanapin ang tread, sa mm')} ($_twoDp).',
      'answer': _dec(tread),
      'hint': 'T = $sum − 2R',
      'why': 'T = $sum − 2 × ${_dec(riser)} = ${_dec(tread)} mm',
    };
  }
  // Treads are one fewer than risers; the total run and the stair's slope.
  final run = (risers - 1) * tread, angle = atan(height / run) * 180 / pi, askAngle = _rng.nextBool();
  return {
    'q': '$height mm ${_l('floor to floor, risers at most', 'mula sahig hanggang sahig, riser hanggang')} $maxRiser mm, ${_l('and 2R + T =', 'at 2R + T =')} $sum mm. '
        '${askAngle ? _l('Find the stair\'s angle, in degrees', 'Hanapin ang anggulo ng hagdan, sa degrees') : _l('Find the total run (horizontal length), in mm', 'Hanapin ang total run (pahalang na haba), sa mm')} ($_twoDp).',
    'answer': _dec(askAngle ? angle : run),
    'hint': _l('Risers = height ÷ max riser (round up); treads = risers − 1; run = treads × T.', 'Risers = taas ÷ max riser (round up); treads = risers − 1; run = treads × T.'),
    'why': '${_l('Risers', 'Risers')} = $risers, R = ${_dec(riser)} mm, T = ${_dec(tread)} mm\n${_l('Run', 'Run')} = ${risers - 1} × ${_dec(tread)} = ${_dec(run)} mm'
        '${askAngle ? '\nθ = atan($height / ${_dec(run)}) = ${_dec(angle)}°' : ''}',
  };
}

// ----- Roofs -----
Map? _roofs(int level) {
  final rise = _in(1, 12), runIn = 12, span = _in(4, 20), run = span / 2;
  final slope = rise / runIn, riseM = run * slope, rafter = sqrt(run * run + riseM * riseM);
  if (level == 1) {
    if (_rng.nextBool()) {
      final angle = atan(slope) * 180 / pi;
      return {
        'q': '${_l('A roof has a pitch of', 'Ang bubong ay may pitch na')} $rise ${_l('in', 'sa')} $runIn. ${_l('Find its slope angle, in degrees', 'Hanapin ang slope angle nito, sa degrees')} ($_twoDp).',
        'answer': _dec(angle),
        'hint': 'θ = atan(rise / run)',
        'why': 'θ = atan($rise / $runIn) = ${_dec(angle)}°',
      };
    }
    final percent = _in(5, 100);
    return {
      'q': '${_l('A roof rises', 'Ang bubong ay tumataas ng')} ${_dec(percent / 100 * run)} m ${_l('over a run of', 'sa run na')} ${_dec(run)} m. ${_l('Find its slope, in %', 'Hanapin ang slope nito, sa %')} ($_twoDp).',
      'answer': _dec(_r2(percent / 100 * run) / run * 100),
      'hint': _l('Slope = rise ÷ run × 100.', 'Slope = rise ÷ run × 100.'),
      'why': '${_dec(percent / 100 * run)} ÷ ${_dec(run)} × 100 = ${_dec(_r2(percent / 100 * run) / run * 100)} %',
    };
  }
  final overhang = _in(0, 10) / 10;
  if (level == 2) {
    return {
      'q': '${_l('A gable roof spans', 'Ang gable roof ay may span na')} $span m ${_l('with a pitch of', 'na may pitch na')} $rise ${_l('in', 'sa')} $runIn${overhang > 0 ? ' ${_l('and a', 'at')} ${_dec(overhang, 1)} m ${_l('overhang', 'na overhang')}' : ''}. '
          '${_l('Find the rafter length, in m', 'Hanapin ang haba ng rafter, sa m')} ($_twoDp).',
      'answer': _dec(rafter + overhang * rafter / run),
      'hint': _l('Run = span ÷ 2; rise = run × pitch; rafter = √(run² + rise²). The overhang adds along the slope.', 'Run = span ÷ 2; rise = run × pitch; rafter = √(run² + rise²). Ang overhang ay dagdag sa slope.'),
      'why': 'run = ${_dec(run)} m, rise = ${_dec(riseM, 4)} m\n${_l('rafter', 'rafter')} = √(${_dec(run)}² + ${_dec(riseM, 4)}²) = ${_dec(rafter, 4)} m'
          '${overhang > 0 ? '\n+ ${_l('overhang along the slope', 'overhang sa slope')} ${_dec(overhang, 1)} × ${_dec(rafter / run, 4)} = ${_dec(rafter + overhang * rafter / run)} m' : ''}',
    };
  }
  // Roof area of a gable roof and the sheets to cover it.
  final length = _in(5, 30), area = 2 * rafter * length, sheet = _pick(const [1.5, 2.0, 2.4, 3.0, 3.6]), sheetW = 0.8;
  final sheets = (area / (sheet * sheetW)).ceil(), askSheets = _rng.nextBool();
  return {
    'q': '${_l('A gable roof is', 'Ang gable roof ay')} $length m ${_l('long, spans', 'ang haba, may span na')} $span m, ${_l('pitch', 'pitch na')} $rise ${_l('in', 'sa')} $runIn. '
        '${askSheets ? '${_l('How many roof sheets, each', 'Ilang roof sheet, bawat isa ay')} ${_dec(sheet, 1)} m × 0.8 m ${_l('of cover, are needed? (round up)', 'na cover, ang kailangan? (round up)')}' : '${_l('Find the roof area, in m²', 'Hanapin ang area ng bubong, sa m²')} ($_twoDp).'}',
    'answer': askSheets ? '$sheets' : _dec(area),
    'hint': _l('Area = 2 × rafter × length; sheets = area ÷ sheet cover, rounded up.', 'Area = 2 × rafter × haba; sheets = area ÷ cover ng sheet, i-round up.'),
    'why': '${_l('rafter', 'rafter')} = ${_dec(rafter, 4)} m\n${_l('area', 'area')} = 2 × ${_dec(rafter, 4)} × $length = ${_dec(area)} m²'
        '${askSheets ? '\n${_dec(area)} ÷ ${_dec(sheet * sheetW, 2)} = ${_dec(area / (sheet * sheetW))}  →  $sheets' : ''}',
  };
}

double _r2(double v) => (v * 100).round() / 100; // a length as shown, to 2 places

// ----- Windows: light and air -----
Map? _windows(int level) {
  final l = _in(25, 120) / 10, w = _in(20, 80) / 10, floor = _r2(l * w), pct = _pick(const [5, 8, 10, 12, 15]);
  if (level == 1) {
    return {
      'q': '${_l('A room is', 'Ang kuwarto ay')} ${_dec(l, 1)} m × ${_dec(w, 1)} m. ${_l('Windows must be at least', 'Ang bintana ay dapat hindi bababa sa')} $pct% ${_l('of the floor area. Find the least window area, in m²', 'ng floor area. Hanapin ang pinakamaliit na area ng bintana, sa m²')} ($_twoDp).',
      'answer': _dec(floor * pct / 100),
      'hint': _l('Window area = floor area × the percent.', 'Area ng bintana = floor area × ang percent.'),
      'why': '${_l('floor', 'sahig')} = ${_dec(floor)} m²\n${_dec(floor)} × ${_dec(pct / 100)} = ${_dec(floor * pct / 100)} m²',
    };
  }
  final ww = _in(5, 20) / 10, wh = _in(5, 20) / 10, one = ww * wh;
  if (level == 2) {
    final need = (floor * pct / 100 / one - 1e-9).ceil();
    return {
      'q': '${_l('A room is', 'Ang kuwarto ay')} ${_dec(l, 1)} m × ${_dec(w, 1)} m ${_l('and needs windows of at least', 'at nangangailangan ng bintana na hindi bababa sa')} $pct% ${_l('of the floor area. Each window is', 'ng floor area. Bawat bintana ay')} ${_dec(ww, 1)} m × ${_dec(wh, 1)} m. ${_l('How many windows are needed?', 'Ilang bintana ang kailangan?')}',
      'answer': '$need',
      'hint': _l('Windows = needed area ÷ one window\'s area, rounded up.', 'Bintana = kailangang area ÷ area ng isang bintana, i-round up.'),
      'why': '${_l('needed', 'kailangan')} = ${_dec(floor * pct / 100)} m²; ${_l('one window', 'isang bintana')} = ${_dec(one)} m²\n${_dec(floor * pct / 100)} ÷ ${_dec(one)} = ${_dec(floor * pct / 100 / one)}  →  $need',
    };
  }
  // Does a room pass, and by how much? The percent the windows give.
  final count = _in(1, 4), given = count * one / floor * 100;
  return {
    'q': '${_l('A room', 'Ang kuwartong')} ${_dec(l, 1)} m × ${_dec(w, 1)} m ${_l('has', 'ay may')} $count ${_l('windows of', 'na bintana na')} ${_dec(ww, 1)} m × ${_dec(wh, 1)} m. '
        '${_l('What percent of the floor area do the windows give?', 'Ilang percent ng floor area ang ibinibigay ng mga bintana?')} ($_twoDp)',
    'answer': _dec(given),
    'hint': _l('Percent = total window area ÷ floor area × 100.', 'Percent = kabuuang area ng bintana ÷ floor area × 100.'),
    'why': '$count × ${_dec(one)} = ${_dec(count * one)} m²\n${_dec(count * one)} ÷ ${_dec(floor)} × 100 = ${_dec(given)} %',
  };
}

// ----- Cost estimates -----
Map? _cost(int level) {
  final area = _in(20, 500), rate = _in(15, 80) * 1000;
  if (level == 1) {
    return {
      'q': '${_l('A house has', 'Ang bahay ay may')} $area m² ${_l('of floor area. At', 'na floor area. Sa')} $rate ${_l('per m², what is the building cost?', 'bawat m², magkano ang gastos sa pagtatayo?')}',
      'answer': '${area * rate}',
      'hint': _l('Cost = area × rate.', 'Gastos = area × rate.'),
      'why': '$area × $rate = ${area * rate}',
    };
  }
  final extra = _pick(const [5, 8, 10, 12, 15, 20]);
  if (level == 2) {
    final total = area * rate * (1 + extra / 100);
    return {
      'q': '$area m² ${_l('at', 'sa')} $rate ${_l('per m², plus', 'bawat m², dagdag')} $extra% ${_l('for contingency. Find the total cost', 'para sa contingency. Hanapin ang kabuuang gastos')} ($_twoDp).',
      'answer': _dec(total),
      'hint': _l('Total = base cost × (1 + contingency).', 'Kabuuan = base cost × (1 + contingency).'),
      'why': '$area × $rate = ${area * rate}\n× ${_dec(1 + extra / 100)} = ${_dec(total)}',
    };
  }
  // Working back from a budget: the largest floor area it pays for.
  final budget = _in(10, 400) * 100000, most = budget / (rate * (1 + extra / 100));
  return {
    'q': '${_l('The budget is', 'Ang budget ay')} $budget. ${_l('Building costs', 'Ang pagtatayo ay')} $rate ${_l('per m², plus', 'bawat m², dagdag')} $extra% ${_l('contingency. What is the largest floor area it pays for, in m²?', 'na contingency. Ano ang pinakamalaking floor area na kaya nito, sa m²?')} ($_twoDp)',
    'answer': _dec(most),
    'hint': _l('Area = budget ÷ (rate × (1 + contingency)).', 'Area = budget ÷ (rate × (1 + contingency)).'),
    'why': '$rate × ${_dec(1 + extra / 100)} = ${_dec(rate * (1 + extra / 100))} ${_l('per m²', 'bawat m²')}\n$budget ÷ ${_dec(rate * (1 + extra / 100))} = ${_dec(most)} m²',
  };
}
