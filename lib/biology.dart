part of 'algebra.dart';

// ----- Biology math (Nov 29): genetics (Punnett squares), Hardy-Weinberg, microscope magnification, serial
// dilutions and colony counts, population growth. Every level mixes several kinds of problem built from random
// parts (the no-repeat rule).

// Traits for monohybrid problems: the dominant and the recessive look.
const _traits = [
  ('pea plants', 'tall', 'short'), ('flowers', 'purple', 'white'), ('seeds', 'round', 'wrinkled'), ('mice', 'black fur', 'brown fur'),
  ('guinea pigs', 'rough coat', 'smooth coat'), ('cats', 'short hair', 'long hair'), ('fruit flies', 'red eyes', 'white eyes'),
  ('tomatoes', 'red fruit', 'yellow fruit'), ('rabbits', 'gray fur', 'white fur'), ('corn', 'purple kernels', 'yellow kernels'),
];
const _letters = ['A', 'B', 'C', 'D', 'E', 'G', 'H', 'R', 'T', 'W'];

// The chance that a cross of two genotypes (2 = AA, 1 = Aa, 0 = aa) gives each child genotype.
Map<int, Rat> _cross(int x, int y) {
  final from = [for (final g in [x, y]) g == 2 ? [1, 1] : g == 1 ? [1, 0] : [0, 0]], out = <int, Rat>{};
  for (final a in from[0]) {
    for (final b in from[1]) {
      out[a + b] = (out[a + b] ?? _r(0)) + _r(1, 4);
    }
  }
  return out;
}

String _geno(String l, int g) => g == 2 ? '$l$l' : g == 1 ? '$l${l.toLowerCase()}' : '${l.toLowerCase()}${l.toLowerCase()}';

Map? _genetics(int level) {
  if (level == 1) {
    final (thing, dom, rec) = _pick(_traits);
    final l = _pick(_letters), x = _in(0, 2), y = _in(0, 2);
    final p = _cross(x, y), ask = _rng.nextInt(3);
    final (String what, Rat v) = switch (ask) {
      0 => (_geno(l, 0), p[0] ?? _r(0)),
      1 => (_geno(l, 1), p[1] ?? _r(0)),
      _ => ('$dom (${l}_)', (p[2] ?? _r(0)) + (p[1] ?? _r(0))),
    };
    return {
      'q': '${_l('In', 'Sa')} $thing, $dom ($l) ${_l('is dominant over', 'ay dominant sa')} $rec (${l.toLowerCase()}). ${_l('A', 'Ang')} ${_geno(l, x)} × ${_geno(l, y)} '
          '${_l('cross is made. What is the probability that a child is', 'cross ay ginawa. Ano ang probability na ang anak ay')} $what?',
      'answer': '$v',
      'hint': _l('Draw the Punnett square: each of the 4 boxes is 1/4.', 'Iguhit ang Punnett square: bawat isa sa 4 na kahon ay 1/4.'),
      'why': '${_geno(l, x)} × ${_geno(l, y)}: ${[for (final g in [2, 1, 0]) if (p[g] != null) '${_geno(l, g)} ${p[g]!.show}'].join(', ')}\n'
          '$what: ${v.show}',
    };
  }
  if (level == 2) {
    // Two genes, assorting independently: multiply.
    final l1 = _pick(_letters), l2 = _pick(_letters.where((x) => x != l1).toList());
    final a = [_in(0, 2), _in(0, 2)], b = [_in(0, 2), _in(0, 2)], p1 = _cross(a[0], a[1]), p2 = _cross(b[0], b[1]);
    final g1 = _in(0, 2), g2 = _in(0, 2), v = (p1[g1] ?? _r(0)) * (p2[g2] ?? _r(0));
    if (v.isZero) return null;
    final parent1 = '${_geno(l1, a[0])}${_geno(l2, b[0])}', parent2 = '${_geno(l1, a[1])}${_geno(l2, b[1])}', child = '${_geno(l1, g1)}${_geno(l2, g2)}';
    return {
      'q': '${_l('Two genes sort independently. In a', 'Dalawang gene ang hiwalay na namamana. Sa')} $parent1 × $parent2 ${_l('cross, what is the probability of a', 'na cross, ano ang probability ng anak na')} $child '
          '${_l('child?', '?')}',
      'answer': '$v',
      'hint': _l('Do one gene at a time, then multiply the two chances.', 'Isa-isang gene muna, tapos i-multiply ang dalawang chance.'),
      'why': '${_geno(l1, a[0])} × ${_geno(l1, a[1])} → ${_geno(l1, g1)}: ${(p1[g1] ?? _r(0)).show}\n'
          '${_geno(l2, b[0])} × ${_geno(l2, b[1])} → ${_geno(l2, g2)}: ${(p2[g2] ?? _r(0)).show}\n'
          '${(p1[g1] ?? _r(0)).show} × ${(p2[g2] ?? _r(0)).show} = ${v.show}',
    };
  }
  if (_rng.nextBool()) {
    // k of n children from carrier parents show the recessive trait (binomial, p = 1/4).
    final n = _in(3, 8), k = _in(0, min(n, 4)), v = _choose(n, k) * pow(.25, k) * pow(.75, n - k);
    final (thing, _, rec) = _pick(_traits);
    return {
      'q': '${_l('Two', 'Dalawang')} $thing ${_l('that both carry the recessive allele (Aa × Aa) have', 'na parehong may recessive allele (Aa × Aa) ay may')} $n '
          '${_l('offspring. What is the probability that exactly', 'na anak. Ano ang probability na eksaktong')} $k ${_l('of them are', 'sa kanila ang')} $rec? (${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
      'answer': _dec(v, 4),
      'hint': _l('Each child: 1/4 chance. Use the binomial formula: nCk · (1/4)ᵏ · (3/4)ⁿ⁻ᵏ.', 'Bawat anak: 1/4 na chance. Gamitin ang binomial: nCk · (1/4)ᵏ · (3/4)ⁿ⁻ᵏ.'),
      'why': '${n}C$k × 0.25^$k × 0.75^${n - k} = ${_choose(n, k)} × ${_dec(pow(.25, k), 6)} × ${_dec(pow(.75, n - k), 6)} = ${_dec(v, 4)}',
    };
  }
  // Three genes: AaBbCc × AaBbCc and the like.
  final ls = (_letters.toList()..shuffle(_rng)).take(3).toList(), par = [for (var i = 0; i < 3; i++) [_in(0, 2), _in(0, 2)]];
  final want = [for (var i = 0; i < 3; i++) _in(0, 2)], parts = [for (var i = 0; i < 3; i++) _cross(par[i][0], par[i][1])[want[i]] ?? _r(0)];
  final v = parts[0] * parts[1] * parts[2];
  if (v.isZero) return null;
  return {
    'q': '${_l('In a', 'Sa')} ${[for (var i = 0; i < 3; i++) _geno(ls[i], par[i][0])].join()} × ${[for (var i = 0; i < 3; i++) _geno(ls[i], par[i][1])].join()} '
        '${_l('cross (genes sort independently), what is the probability of a', 'na cross (hiwalay na namamana ang genes), ano ang probability ng anak na')} '
        '${[for (var i = 0; i < 3; i++) _geno(ls[i], want[i])].join()}${_l(' child', '')}?',
    'answer': '$v',
    'hint': _l('One gene at a time, then multiply.', 'Isa-isang gene, tapos i-multiply.'),
    'why': '${parts.map((p) => p.show).join(' × ')} = ${v.show}',
  };
}

// ----- Hardy-Weinberg -----
Map? _hardy(int level) {
  // Half the time the recessive share is a percent with a whole-number q (16% → q = 0.4), half the time "1 in N".
  final oneIn = level < 3 && _rng.nextBool(), every = _in(4, 400) * 25;
  final q = oneIn ? sqrt(1 / every) : _in(5, 95) / 100, p = 1 - q, n = _in(2, 100) * 100;
  final share = oneIn ? _l('1 in $every people', '1 sa bawat $every tao') : '${_dec(q * q * 100, 2)}%';
  if (level == 1) {
    final freq = q * q, recessive = _rng.nextBool();
    return {
      'q': '${_l('In a population in Hardy-Weinberg balance,', 'Sa isang population na nasa Hardy-Weinberg equilibrium,')} $share '
          '${_l('show the recessive trait. What is the frequency of the', 'ang may recessive trait. Ano ang frequency ng')} '
          '${recessive ? _l('recessive allele (q)', 'recessive allele (q)') : _l('dominant allele (p)', 'dominant allele (p)')}? (${oneIn ? _l('to 4 decimal places', 'hanggang 4 decimal places') : _l('to 2 decimal places', 'hanggang 2 decimal places')})',
      'answer': _dec(recessive ? q : p, oneIn ? 4 : 2),
      'hint': _l('The recessive look is q², so q = √(q²). Then p = 1 − q.', 'Ang recessive na itsura ay q², kaya q = √(q²). Tapos p = 1 − q.'),
      'why': 'q² = ${oneIn ? '1/$every' : _dec(freq, 4)}  →  q = ${_dec(q, 4)}${recessive ? '' : '\np = 1 − ${_dec(q, 4)} = ${_dec(p, 4)}'}',
    };
  }
  if (level == 2) {
    final freq = q * q, carriers = _rng.nextBool();
    return {
      'q': '${_l('In a population in Hardy-Weinberg balance,', 'Sa isang population na nasa Hardy-Weinberg equilibrium,')} $share ${_l('show the recessive trait. What fraction are', 'ang may recessive trait. Ilang bahagi ang')} '
          '${carriers ? _l('carriers (heterozygous, 2pq)', 'carriers (heterozygous, 2pq)') : _l('homozygous dominant (p²)', 'homozygous dominant (p²)')}? (${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
      'answer': _dec(carriers ? 2 * p * q : p * p, 4),
      'hint': 'q = √(q²), p = 1 − q, p² + 2pq + q² = 1',
      'why': 'q = √${oneIn ? '(1/$every)' : _dec(freq, 4)} = ${_dec(q, 4)}, p = ${_dec(p, 4)}\n${carriers ? '2pq = 2 × ${_dec(p, 4)} × ${_dec(q, 4)}' : 'p² = ${_dec(p, 4)}²'} = ${_dec(carriers ? 2 * p * q : p * p, 4)}',
    };
  }
  if (_rng.nextBool()) {
    final carriers = (2 * p * q * n).round();
    return {
      'q': '${_l('In a town of', 'Sa isang bayan na may')} $n ${_l('people,', 'tao,')} ${_l('the recessive allele has a frequency of', 'ang recessive allele ay may frequency na')} ${_dec(q, 2)}. '
          '${_l('About how many people are carriers (Hardy-Weinberg)?', 'Mga ilang tao ang carriers (Hardy-Weinberg)?')}',
      'answer': '$carriers',
      'hint': _l('Carriers = 2pq × population.', 'Carriers = 2pq × population.'),
      'why': 'p = 1 − ${_dec(q, 2)} = ${_dec(p, 2)}\n2pq × $n = 2 × ${_dec(p, 2)} × ${_dec(q, 2)} × $n ≈ $carriers',
    };
  }
  final aa = _in(5, 200), ab = _in(5, 200), bb = _in(5, 200), total = aa + ab + bb, pp = (2 * aa + ab) / (2 * total);
  return {
    'q': '${_l('A sample has', 'Ang sample ay may')} $aa AA, $ab Aa ${_l('and', 'at')} $bb aa. ${_l('What is the frequency of allele A?', 'Ano ang frequency ng allele A?')} '
        '(${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
    'answer': _dec(pp, 4),
    'hint': _l('Count the A alleles: 2 from each AA, 1 from each Aa. Divide by all alleles (2 per person).',
        'Bilangin ang A alleles: 2 sa bawat AA, 1 sa bawat Aa. Hatiin sa lahat ng alleles (2 bawat isa).'),
    'why': '(2 × $aa + $ab) / (2 × $total) = ${2 * aa + ab} / ${2 * total} = ${_dec(pp, 4)}',
  };
}


// ----- Microscope magnification -----
Map? _magnification(int level) {
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        final ocular = _pick(const [5, 10, 12, 15, 20]), objective = _pick(const [4, 10, 20, 40, 45, 60, 100]);
        return {
          'q': '${_l('A microscope has a', 'Ang microscope ay may')} ${ocular}x ${_l('eyepiece and a', 'na eyepiece at')} ${objective}x ${_l('objective. What is the total magnification?', 'na objective. Ano ang total magnification?')}',
          'answer': '${ocular * objective}',
          'hint': _l('Total = eyepiece × objective.', 'Total = eyepiece × objective.'),
          'why': '$ocular × $objective = ${ocular * objective}x',
        };
      case 1:
        final ocular = _pick(const [5, 10, 12, 15, 20]), objective = _pick(const [4, 10, 20, 40, 45, 60, 100]), total = ocular * objective;
        return {
          'q': '${_l('The total magnification is', 'Ang total magnification ay')} ${total}x ${_l('with a', 'gamit ang')} ${ocular}x ${_l('eyepiece. What objective is used?', 'na eyepiece. Anong objective ang ginamit?')}',
          'answer': '$objective',
          'hint': _l('Objective = total ÷ eyepiece.', 'Objective = total ÷ eyepiece.'),
          'why': '$total ÷ $ocular = ${objective}x',
        };
      default:
        final image = _in(5, 150), mag = _pick(const [10, 40, 50, 100, 200, 400, 500, 1000]) * _in(1, 3), actual = image / mag * 1000;
        return {
          'q': '${_l('A drawing of a cell is', 'Ang drawing ng isang cell ay')} $image mm ${_l('long at', 'ang haba sa')} ${mag}x. ${_l('What is the real length in µm?', 'Ano ang tunay na haba sa µm?')} '
              '(${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
          'answer': _dec(actual),
          'hint': _l('Actual = image ÷ magnification; 1 mm = 1,000 µm.', 'Tunay = image ÷ magnification; 1 mm = 1,000 µm.'),
          'why': '$image mm ÷ $mag = ${_dec(image / mag, 5)} mm = ${_dec(actual)} µm',
        };
    }
  }
  if (level == 2) {
    final bar = _in(5, 40), stands = _pick(const [1, 2, 5, 10, 20, 50, 100]), image = _in(5, 150), actual = image / bar * stands;
    if (_rng.nextBool()) {
      return {
        'q': '${_l('On a micrograph, a scale bar', 'Sa isang micrograph, ang scale bar na')} $bar mm ${_l('long stands for', 'ang haba ay katumbas ng')} $stands µm. '
            '${_l('A cell measures', 'Ang isang cell ay')} $image mm ${_l('on the picture. How long is it really, in µm?', 'sa larawan. Gaano ito kahaba talaga, sa µm?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
        'answer': _dec(actual),
        'hint': _l('Real size = picture size ÷ bar length × what the bar stands for.', 'Tunay na laki = laki sa larawan ÷ haba ng bar × katumbas ng bar.'),
        'why': '$image ÷ $bar × $stands = ${_dec(actual)} µm',
      };
    }
    final real = _in(2, 200), magnified = real * _pick(const [50, 100, 200, 400, 500, 1000, 1500]) / 1000;
    return {
      'q': '${_l('A cell that is really', 'Ang isang cell na tunay na')} $real µm ${_l('long looks', 'ang haba ay mukhang')} ${_dec(magnified, 2)} mm ${_l('long in a photo. What is the magnification?', 'ang haba sa litrato. Ano ang magnification?')}',
      'answer': _dec(magnified * 1000 / real),
      'hint': _l('Magnification = image size ÷ real size, in the same units (1 mm = 1,000 µm).', 'Magnification = laki ng image ÷ tunay na laki, parehong units (1 mm = 1,000 µm).'),
      'why': '${_dec(magnified, 2)} mm = ${_dec(magnified * 1000)} µm\n${_dec(magnified * 1000)} ÷ $real = ${_dec(magnified * 1000 / real)}x',
    };
  }
  final low = _pick(const [40, 100]), high = _pick(const [400, 1000]), fovLow = _in(15, 50) / 10, fovHigh = fovLow * low / high * 1000;
  if (_rng.nextBool()) {
    return {
      'q': '${_l('At', 'Sa')} ${low}x ${_l('the field of view is', 'ang field of view ay')} ${_dec(fovLow, 1)} mm. ${_l('What is it at', 'Ano ito sa')} ${high}x, ${_l('in µm?', 'sa µm?')} '
          '(${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
      'answer': _dec(fovHigh, 1),
      'hint': _l('FOV shrinks as magnification grows: FOV_high = FOV_low × mag_low ÷ mag_high.', 'Lumiliit ang FOV habang lumalaki ang magnification: FOV_high = FOV_low × mag_low ÷ mag_high.'),
      'why': '${_dec(fovLow, 1)} mm × $low ÷ $high = ${_dec(fovLow * low / high, 4)} mm = ${_dec(fovHigh, 1)} µm',
    };
  }
  final cells = _in(3, 40), size = fovHigh / cells;
  return {
    'q': '${_l('At', 'Sa')} ${low}x ${_l('the field of view is', 'ang field of view ay')} ${_dec(fovLow, 1)} mm. ${_l('At', 'Sa')} ${high}x, $cells '
        '${_l('cells fit across the field. About how long is one cell, in µm?', 'na cells ang kasya sa lapad ng field. Mga gaano kahaba ang isang cell, sa µm?')} (${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
    'answer': _dec(size, 1),
    'hint': _l('Find the field at high power first, then divide by the number of cells.', 'Hanapin muna ang field sa high power, tapos hatiin sa dami ng cells.'),
    'why': 'FOV = ${_dec(fovLow, 1)} × $low ÷ $high = ${_dec(fovHigh, 1)} µm\n${_dec(fovHigh, 1)} ÷ $cells = ${_dec(size, 1)} µm',
  };
}

// ----- Serial dilutions and colony counts -----
Map? _serial(int level) {
  if (level == 1) {
    final sample = _pick(const [0.1, 0.5, 1.0, 2.0, 5.0, 10.0]), diluent = sample * _in(1, 99);
    final factor = (sample + diluent) / sample;
    return {
      'q': '${_dec(sample)} mL ${_l('of sample is added to', 'ng sample ang idinagdag sa')} ${_dec(diluent)} mL ${_l('of diluent. What is the dilution factor?', 'na diluent. Ano ang dilution factor?')}',
      'answer': _dec(factor),
      'hint': _l('Dilution factor = total volume ÷ sample volume.', 'Dilution factor = kabuuang volume ÷ volume ng sample.'),
      'why': '(${_dec(sample)} + ${_dec(diluent)}) ÷ ${_dec(sample)} = ${_dec(factor)}  (1:${_dec(factor)})',
    };
  }
  if (level == 2) {
    final step = _pick(const [2, 5, 10, 100]), times = _in(2, step == 100 ? 3 : 6), start = _in(1, 99) * _pick(const [10, 100, 1000]), end = start / pow(step, times);
    final askFactor = _rng.nextBool();
    if (!askFactor && end < .01) return null; // too small to write with 4 decimals
    return {
      'q': '${_l('A solution of', 'Ang solution na may')} $start ${_l('cells/mL goes through', 'cells/mL ay dumaan sa')} $times ${_l('serial', 'serial')} 1:$step ${_l('dilutions.', 'na dilutions.')} '
          '${askFactor ? _l('What is the total dilution factor?', 'Ano ang kabuuang dilution factor?') : _l('What is the final concentration in cells/mL? (to 4 decimal places)', 'Ano ang huling concentration sa cells/mL? (hanggang 4 decimal places)')}',
      'answer': askFactor ? '${pow(step, times)}' : _dec(end, 4),
      'hint': _l('Each step multiplies the dilution: total = stepⁿ. Final = start ÷ total.', 'Bawat hakbang ay nagmu-multiply ng dilution: total = stepⁿ. Huli = simula ÷ total.'),
      'why': '$step^$times = ${pow(step, times)}${askFactor ? '' : '\n$start ÷ ${pow(step, times)} = ${_dec(end, 4)} cells/mL'}',
    };
  }
  final colonies = _in(30, 300), plated = _pick(const [0.1, 0.2, 0.5, 1.0]), exponent = _in(2, 7), cfu = colonies / plated * pow(10, exponent);
  return {
    'q': '$colonies ${_l('colonies grew on a plate of the', 'na colonies ang tumubo sa plate ng')} 10⁻$exponent ${_l('dilution, with', 'na dilution, na may')} ${_dec(plated)} mL ${_l('plated. How many CFU/mL were in the original sample?', 'na pinlate. Ilang CFU/mL ang nasa orihinal na sample?')}',
    'answer': _dec(cfu, 0),
    'hint': 'CFU/mL = colonies ÷ (mL plated × dilution)',
    'why': '$colonies ÷ (${_dec(plated)} × 10⁻$exponent) = ${_dec(cfu, 0)} CFU/mL',
  };
}

// ----- Population growth -----
Map? _population(int level) {
  if (level == 1) {
    final n = _in(10, 500) * 100, births = _in(1, 300) * 10, deaths = _in(1, 300) * 10;
    if (_rng.nextBool()) {
      final r = (births - deaths) / n;
      return {
        'q': '${_l('A population of', 'Ang population na')} $n ${_l('has', 'ay may')} $births ${_l('births and', 'na ipinanganak at')} $deaths ${_l('deaths in a year. What is the per capita growth rate?', 'na namatay sa isang taon. Ano ang per capita growth rate?')} '
            '(${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
        'answer': _dec(r, 4),
        'hint': 'r = (B − D) ÷ N',
        'why': '($births − $deaths) ÷ $n = ${_dec(r, 4)}',
      };
    }
    final inMove = _in(0, 200) * 5, outMove = _in(0, 200) * 5, change = births - deaths + inMove - outMove;
    return {
      'q': '${_l('In a year, a population has', 'Sa isang taon, ang population ay may')} $births ${_l('births', 'ipinanganak')}, $deaths ${_l('deaths', 'namatay')}, $inMove '
          '${_l('arrivals and', 'dumating at')} $outMove ${_l('departures. By how much does it change? (Negative means it shrinks.)', 'umalis. Gaano ito nagbago? (Negative ay lumiit.)')}',
      'answer': '$change',
      'hint': _l('Change = births − deaths + immigration − emigration.', 'Pagbabago = ipinanganak − namatay + dumating − umalis.'),
      'why': '$births − $deaths + $inMove − $outMove = ${_r(change).show}',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final n0 = _in(1, 50) * 100, g = _pick(const [15, 20, 25, 30, 45, 60]), hours = _in(1, 8), gens = hours * 60 / g, n = n0 * pow(2, gens);
      return {
        'q': '${_l('Bacteria divide every', 'Ang bacteria ay naghahati bawat')} $g ${_l('minutes. Starting with', 'minuto. Simula sa')} $n0 ${_l('cells, how many are there after', 'cells, ilan na sila pagkatapos ng')} $hours '
            '${_l('hours?', 'oras?')}',
        'answer': _dec(n, 0),
        'hint': _l('Number of generations = time ÷ generation time; N = N₀ × 2ⁿ.', 'Dami ng generations = oras ÷ generation time; N = N₀ × 2ⁿ.'),
        'why': 'n = ${hours * 60} ÷ $g = ${_dec(gens)}\nN = $n0 × 2^${_dec(gens)} = ${_dec(n, 0)}',
      };
    }
    final n0 = _in(10, 500) * 10, r = _in(1, 30) / 100, t = _in(1, 20), n = n0 * exp(r * t);
    return {
      'q': '${_l('A population of', 'Ang population na')} $n0 ${_l('grows exponentially at r =', 'ay lumalaki nang exponential sa r =')} ${_dec(r)} ${_l('per year. What is it after', 'bawat taon. Ano ito pagkatapos ng')} $t '
          '${_l('years? (to the nearest whole number)', 'taon? (buong numero)')}',
      'answer': _dec(n, 0),
      'hint': 'N = N₀ e^(rt)',
      'why': '$n0 × e^(${_dec(r)} × $t) = ${_dec(n, 0)}',
    };
  }
  if (_rng.nextBool()) {
    final r = _in(1, 40) / 100, t = log(2) / r;
    return {
      'q': '${_l('A population grows exponentially at r =', 'Ang population ay lumalaki nang exponential sa r =')} ${_dec(r)} ${_l('per year. What is its doubling time in years?', 'bawat taon. Ano ang doubling time nito sa taon?')} '
          '(${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
      'answer': _dec(t),
      'hint': 't = ln 2 ÷ r',
      'why': 'ln 2 ÷ ${_dec(r)} = 0.6931 ÷ ${_dec(r)} = ${_dec(t)}',
    };
  }
  final k = _in(5, 100) * 100, n = _in(1, 99) * k ~/ 100, r = _in(5, 60) / 100, rate = r * n * (k - n) / k;
  return {
    'q': '${_l('A population of', 'Ang population na')} $n ${_l('has carrying capacity K =', 'ay may carrying capacity na K =')} $k ${_l('and r =', 'at r =')} ${_dec(r)}. '
        '${_l('How fast is it growing now (logistic growth), in individuals per year?', 'Gaano ito kabilis lumalaki ngayon (logistic growth), sa bilang bawat taon?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
    'answer': _dec(rate),
    'hint': 'dN/dt = rN(K − N) ÷ K',
    'why': '${_dec(r)} × $n × ($k − $n) ÷ $k = ${_dec(rate)}',
  };
}
