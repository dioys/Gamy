part of 'algebra.dart';

// ----- Health sciences math (Nov 29): dosage, IV rates, unit conversions, body surface area, solutions.
// For nursing, pharmacy, medical technology and midwifery modules. Practice numbers only, never real orders.
// Every level mixes several kinds of problem built from random parts (the no-repeat rule).

const _drugs = ['amoxicillin', 'paracetamol', 'ibuprofen', 'metformin', 'losartan', 'cefalexin', 'furosemide',
  'metoprolol', 'amlodipine', 'cetirizine', 'azithromycin', 'ranitidine', 'captopril', 'salbutamol', 'prednisone'];

// ----- Dosage -----
Map? _dosage(int level) {
  final drug = _pick(_drugs);
  if (level == 1) {
    if (_rng.nextBool()) {
      final have = _pick(const [5, 10, 12.5, 20, 25, 40, 50, 100, 125, 250, 500]), tabs = _in(1, 6) / 2, want = have * tabs;
      return {
        'q': '${_l('The order is', 'Ang order ay')} $drug ${_dec(want)} mg. ${_l('You have', 'Mayroon kang')} ${_dec(have)} mg '
            '${_l('tablets. How many tablets do you give?', 'na tablets. Ilang tablet ang ibibigay mo?')}',
        'answer': _dec(tabs),
        'hint': _l('Desired over have: D / H.', 'Desired over have: D / H.'),
        'why': '${_dec(want)} mg / ${_dec(have)} mg = ${_dec(tabs)} ${_l('tablets', 'tablets')}',
      };
    }
    final have = _pick(const [100, 125, 200, 250]), per = _pick(const [5, 5, 10]), want = _in(2, 40) * 25, ml = want / have * per;
    return {
      'q': '${_l('The order is', 'Ang order ay')} $drug $want mg. ${_l('The syrup has', 'Ang syrup ay may')} $have mg ${_l('per', 'bawat')} $per mL. '
          '${_l('How many mL do you give?', 'Ilang mL ang ibibigay mo?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
      'answer': _dec(ml),
      'hint': '(D / H) × Q',
      'why': '($want mg / $have mg) × $per mL = ${_dec(ml)} mL',
    };
  }
  if (level == 2) {
    // The order and the supply are in different units.
    final (String unitW, String unitH, double toH) = _pick([('g', 'mg', 1000.0), ('mcg', 'mg', .001), ('mg', 'mcg', 1000.0), ('mg', 'g', .001)]);
    final have = _pick(const [0.125, 0.25, 0.5, 1.0, 2.0, 5.0, 10.0, 25.0, 50.0, 100.0, 250.0, 500.0]), tabs = _in(1, 6) / 2;
    final wantInH = have * tabs, want = wantInH / toH;
    if (want < .01 || want > 5000) return null;
    final liquid = _rng.nextBool(), per = _pick(const [1, 2, 5]);
    return {
      'q': '${_l('The order is', 'Ang order ay')} $drug ${_dec(want, 4)} $unitW. ${_l('You have', 'Mayroon kang')} ${_dec(have, 4)} $unitH '
          '${liquid ? '${_l('per', 'bawat')} $per mL. ${_l('How many mL do you give?', 'Ilang mL ang ibibigay mo?')}' : _l('tablets. How many tablets do you give?', 'na tablets. Ilang tablet ang ibibigay mo?')}',
      'answer': _dec(liquid ? tabs * per : tabs, 4),
      'hint': _l('Change the order to the same unit as the supply first (1 g = 1,000 mg; 1 mg = 1,000 mcg).',
          'Gawing parehong unit ang order at ang supply muna (1 g = 1,000 mg; 1 mg = 1,000 mcg).'),
      'why': '${_dec(want, 4)} $unitW = ${_dec(wantInH, 4)} $unitH\n'
          '${_dec(wantInH, 4)} / ${_dec(have, 4)}${liquid ? ' × $per mL' : ''} = ${_dec(liquid ? tabs * per : tabs, 4)} ${liquid ? 'mL' : _l('tablets', 'tablets')}',
    };
  }
  // Weight-based: mg/kg/day split into doses.
  final lb = _rng.nextBool(), weight = lb ? _in(15, 90) : _in(7, 40), kg = lb ? weight / 2.2 : weight * 1.0;
  final perKg = _pick(const [10, 15, 20, 25, 30, 40, 50]), doses = _pick(const [(2, 'every 12 hours', 'tuwing 12 oras'), (3, 'every 8 hours', 'tuwing 8 oras'), (4, 'every 6 hours', 'tuwing 6 oras')]);
  final perDose = kg * perKg / doses.$1, conc = _pick(const [125, 250]), ml = perDose / conc * 5;
  return {
    'q': '${_l('A child weighs', 'Ang bata ay may timbang na')} $weight ${lb ? 'lb' : 'kg'}. ${_l('The order is', 'Ang order ay')} $drug $perKg mg/kg/day, '
        '${_l('divided', 'hinati')} ${_l(doses.$2, doses.$3)}. ${_l('The suspension has', 'Ang suspension ay may')} $conc mg ${_l('per', 'bawat')} 5 mL. '
        '${_l('How many mL per dose?', 'Ilang mL bawat dose?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
    'answer': _dec(ml),
    'hint': _l('kg × mg/kg/day ÷ doses a day = mg per dose; then (D / H) × Q.', 'kg × mg/kg/day ÷ dami ng dose sa isang araw = mg bawat dose; tapos (D / H) × Q.'),
    'why': [
      if (lb) '$weight lb ÷ 2.2 = ${_dec(kg)} kg',
      '${_dec(kg)} kg × $perKg mg/kg/day = ${_dec(kg * perKg)} mg/day ÷ ${doses.$1} = ${_dec(perDose)} mg ${_l('per dose', 'bawat dose')}',
      '(${_dec(perDose)} / $conc) × 5 mL = ${_dec(ml)} mL',
    ].join('\n'),
  };
}

// ----- IV flow rates -----
Map? _ivRate(int level) {
  final volume = _pick(const [50, 100, 150, 250, 500, 750, 1000, 1500, 2000]);
  if (level == 1) {
    final minutes = _rng.nextBool(), time = minutes ? _pick(const [15, 20, 30, 45, 60, 90]) : _in(1, 24), rate = minutes ? volume / time * 60 : volume / time;
    return {
      'q': '$volume mL ${_l('is to run over', 'ay patatakbuhin sa loob ng')} $time ${minutes ? _l('minutes', 'minuto') : _l('hours', 'oras')}. '
          '${_l('What is the rate in mL/hr?', 'Ano ang rate sa mL/hr?')} (${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
      'answer': _dec(rate, 1),
      'hint': minutes ? 'mL/hr = mL ÷ min × 60' : 'mL/hr = mL ÷ hr',
      'why': minutes ? '$volume ÷ $time × 60 = ${_dec(rate, 1)} mL/hr' : '$volume ÷ $time = ${_dec(rate, 1)} mL/hr',
    };
  }
  if (level == 2) {
    final factor = _pick(const [10, 15, 20, 60]), hours = _rng.nextBool(), time = hours ? _in(1, 12) : _pick(const [15, 20, 30, 45, 60, 90, 120]);
    final minutes = hours ? time * 60 : time, gtt = (volume * factor / minutes).round();
    return {
      'q': '$volume mL ${_l('is to run over', 'ay patatakbuhin sa loob ng')} $time ${hours ? _l('hours', 'oras') : _l('minutes', 'minuto')} '
          '${_l('with a drop factor of', 'na may drop factor na')} $factor gtt/mL. ${_l('How many drops per minute? (nearest whole drop)', 'Ilang patak bawat minuto? (buong patak)')}',
      'answer': '$gtt',
      'hint': 'gtt/min = mL × drop factor ÷ minutes',
      'why': '${hours ? '$time hr = $minutes min\n' : ''}$volume × $factor ÷ $minutes = ${_dec(volume * factor / minutes)} ≈ $gtt gtt/min',
    };
  }
  switch (_rng.nextInt(3)) {
    case 0:
      final units = _pick(const [10000, 20000, 25000]), bag = _pick(const [250, 500]), order = _in(4, 30) * 50, rate = order * bag / units;
      return {
        'q': '${_l('A bag has', 'Ang bag ay may')} $units ${_l('units of heparin in', 'units ng heparin sa')} $bag mL. ${_l('The order is', 'Ang order ay')} $order units/hr. '
            '${_l('What is the rate in mL/hr?', 'Ano ang rate sa mL/hr?')} (${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
        'answer': _dec(rate, 1),
        'hint': _l('mL/hr = units/hr ÷ (units per mL).', 'mL/hr = units/hr ÷ (units bawat mL).'),
        'why': '$units units / $bag mL = ${_dec(units / bag)} units/mL\n$order ÷ ${_dec(units / bag)} = ${_dec(rate, 1)} mL/hr',
      };
    case 1:
      final rate = _in(2, 40) * 5, hours = volume / rate;
      return {
        'q': '$volume mL ${_l('is running at', 'ay tumatakbo sa')} $rate mL/hr. ${_l('How many hours will it take?', 'Ilang oras ito tatagal?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
        'answer': _dec(hours),
        'hint': _l('Time = volume ÷ rate.', 'Oras = volume ÷ rate.'),
        'why': '$volume ÷ $rate = ${_dec(hours)} ${_l('hours', 'oras')}',
      };
    default:
      final mg = _pick(const [200, 400, 800]), bag = _pick(const [250, 500]), dose = _in(2, 20), kg = _in(40, 110);
      final perMl = mg * 1000 / bag, rate = dose * kg * 60 / perMl;
      return {
        'q': '${_l('Dopamine', 'Dopamine')} $mg mg ${_l('is in', 'ay nasa')} $bag mL. ${_l('The order is', 'Ang order ay')} $dose mcg/kg/min ${_l('for a', 'para sa')} $kg-kg '
            '${_l('patient. What is the rate in mL/hr?', 'na pasyente. Ano ang rate sa mL/hr?')} (${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
        'answer': _dec(rate, 1),
        'hint': 'mL/hr = mcg/kg/min × kg × 60 ÷ (mcg per mL)',
        'why': '$mg mg × 1,000 / $bag mL = ${_dec(perMl)} mcg/mL\n$dose × $kg × 60 ÷ ${_dec(perMl)} = ${_dec(rate, 1)} mL/hr',
      };
  }
}

// ----- Unit conversions -----
Map? _medConvert(int level) {
  if (level < 3) {
    final metric = [('g', 'mg', 1000.0), ('mg', 'mcg', 1000.0), ('L', 'mL', 1000.0), ('kg', 'g', 1000.0), ('mg', 'g', .001), ('mcg', 'mg', .001), ('mL', 'L', .001)];
    final household = [('lb', 'kg', 1 / 2.2), ('kg', 'lb', 2.2), ('tsp', 'mL', 5.0), ('tbsp', 'mL', 15.0), ('oz', 'mL', 30.0), ('cup', 'mL', 240.0), ('in', 'cm', 2.54), ('mL', 'tsp', .2)];
    final (from, to, k) = _pick(level == 1 ? metric : household);
    final value = level == 1 ? _pick([_in(1, 999) * 1.0, _in(1, 99) / 10, _in(1, 99) / 100]) : _in(1, 300) / (_rng.nextBool() ? 1 : 2);
    final v = value * k;
    return {
      'q': '${_l('Convert', 'I-convert ang')} ${_dec(value, 2)} $from ${_l('to', 'sa')} $to.',
      'answer': _dec(v, 4),
      'hint': '1 $from = ${_dec(k, 4)} $to',
      'why': '${_dec(value, 2)} × ${_dec(k, 4)} = ${_dec(v, 4)} $to',
    };
  }
  if (_rng.nextBool()) {
    final toC = _rng.nextBool(), t = toC ? _in(950, 1060) / 10 : _in(350, 410) / 10, v = toC ? (t - 32) * 5 / 9 : t * 9 / 5 + 32;
    return {
      'q': '${_l('A patient\'s temperature is', 'Ang temperatura ng pasyente ay')} ${_dec(t, 1)}°${toC ? 'F' : 'C'}. ${_l('What is it in', 'Ano ito sa')} °${toC ? 'C' : 'F'}? '
          '(${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
      'answer': _dec(v, 1),
      'hint': toC ? '°C = (°F − 32) × 5/9' : '°F = °C × 9/5 + 32',
      'why': toC ? '(${_dec(t, 1)} − 32) × 5/9 = ${_dec(v, 1)}°C' : '${_dec(t, 1)} × 9/5 + 32 = ${_dec(v, 1)}°F',
    };
  }
  final ml = _in(1, 60) * 5, v = ml * 60 / 1000;
  return {
    'q': '${_l('A pump runs at', 'Ang pump ay tumatakbo sa')} $ml mL/min. ${_l('How many liters is that per hour?', 'Ilang litro iyon bawat oras?')}',
    'answer': _dec(v, 3),
    'hint': _l('× 60 for minutes to hours, ÷ 1,000 for mL to L.', '× 60 mula minuto papuntang oras, ÷ 1,000 mula mL papuntang L.'),
    'why': '$ml × 60 ÷ 1,000 = ${_dec(v, 3)} L/hr',
  };
}

// ----- Body surface area (Mosteller) -----
Map? _bsa(int level) {
  final cm = _in(60, 195), kg = _in(8, 120), bsa = sqrt(cm * kg / 3600);
  if (level == 1) {
    return {
      'q': '${_l('Find the body surface area of a patient', 'Hanapin ang body surface area ng pasyenteng')} $cm cm ${_l('tall who weighs', 'ang taas at')} $kg kg '
          '(Mosteller, ${_l('to 2 decimal places', 'hanggang 2 decimal places')}).',
      'answer': _dec(bsa),
      'hint': 'BSA (m²) = √(cm × kg / 3600)',
      'why': '√($cm × $kg / 3600) = √${_dec(cm * kg / 3600, 4)} = ${_dec(bsa)} m²',
    };
  }
  if (level == 2) {
    final given = _in(40, 230) / 100, perM2 = _pick(const [50, 75, 100, 135, 175, 200, 250, 375, 500]), dose = given * perM2;
    return {
      'q': '${_l('A patient has a BSA of', 'Ang pasyente ay may BSA na')} ${_dec(given)} m². ${_l('The order is', 'Ang order ay')} $perM2 mg/m². '
          '${_l('How many mg is the dose?', 'Ilang mg ang dose?')} (${_l('to 1 decimal place', 'hanggang 1 decimal place')})',
      'answer': _dec(dose, 1),
      'hint': _l('Dose = mg/m² × BSA.', 'Dose = mg/m² × BSA.'),
      'why': '$perM2 × ${_dec(given)} = ${_dec(dose, 1)} mg',
    };
  }
  if (_rng.nextBool()) {
    final inches = _in(24, 76), lb = _in(18, 260), v = sqrt(inches * lb / 3131);
    return {
      'q': '${_l('Find the BSA of a patient', 'Hanapin ang BSA ng pasyenteng')} $inches ${_l('inches tall who weighs', 'pulgada ang taas at')} $lb lb '
          '(${_l('to 2 decimal places', 'hanggang 2 decimal places')}).',
      'answer': _dec(v),
      'hint': 'BSA (m²) = √(in × lb / 3131)',
      'why': '√($inches × $lb / 3131) = ${_dec(v)} m²',
    };
  }
  final adult = _pick(const [100, 200, 250, 300, 400, 500, 650, 1000]), child = sqrt(cm.clamp(60, 150) * kg.clamp(8, 45) / 3600);
  final dose = child / 1.73 * adult;
  return {
    'q': '${_l('The adult dose is', 'Ang adult dose ay')} $adult mg. ${_l('A child is', 'Ang bata ay')} ${cm.clamp(60, 150)} cm ${_l('tall and weighs', 'ang taas at may timbang na')} '
        '${kg.clamp(8, 45)} kg. ${_l('Find the child\'s dose by BSA (adult BSA 1.73 m²), to 1 decimal place.', 'Hanapin ang dose ng bata gamit ang BSA (adult BSA 1.73 m²), hanggang 1 decimal place.')}',
    'answer': _dec(dose, 1),
    'hint': _l('Child dose = (child BSA ÷ 1.73) × adult dose.', 'Child dose = (BSA ng bata ÷ 1.73) × adult dose.'),
    'why': 'BSA = √(${cm.clamp(60, 150)} × ${kg.clamp(8, 45)} / 3600) = ${_dec(child, 4)} m²\n(${_dec(child, 4)} ÷ 1.73) × $adult = ${_dec(dose, 1)} mg',
  };
}

// ----- Solutions: percent strength, dilution, ratio strength, reconstitution -----
Map? _solutions(int level) {
  if (level == 1) {
    final pct = _pick(const [0.45, 0.9, 2.0, 5.0, 10.0, 20.0, 25.0, 50.0]), ml = _in(1, 40) * 25, g = pct / 100 * ml;
    return _rng.nextBool()
        ? {
            'q': '${_l('How many grams of solute are in', 'Ilang gramo ng solute ang nasa')} $ml mL ${_l('of a', 'ng')} ${_dec(pct)}% ${_l('solution', 'solution')}?',
            'answer': _dec(g, 3),
            'hint': _l('x% means x g in every 100 mL.', 'Ang x% ay x g sa bawat 100 mL.'),
            'why': '${_dec(pct)} / 100 × $ml = ${_dec(g, 3)} g',
          }
        : {
            'q': '${_dec(g, 3)} g ${_l('of solute is dissolved to make', 'ng solute ang tinunaw para makagawa ng')} $ml mL. ${_l('What is the percent strength?', 'Ano ang percent strength?')}',
            'answer': _dec(pct, 3),
            'hint': _l('% = g ÷ mL × 100.', '% = g ÷ mL × 100.'),
            'why': '${_dec(g, 3)} ÷ $ml × 100 = ${_dec(pct, 3)}%',
          };
  }
  if (level == 2) {
    final c1 = _pick(const [10, 20, 25, 40, 50, 70, 95]), c2 = _in(1, c1 - 1), v2 = _in(2, 40) * 25, v1 = c2 * v2 / c1;
    final diluent = _rng.nextBool();
    return {
      'q': diluent
          ? '${_l('How many mL of water are added to the', 'Ilang mL ng tubig ang idadagdag sa')} $c1% ${_l('stock solution to make', 'na stock solution para makagawa ng')} $v2 mL '
              '${_l('of a', 'ng')} $c2% ${_l('solution?', 'na solution?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})'
          : '${_l('How many mL of a', 'Ilang mL ng')} $c1% ${_l('stock solution are needed to make', 'na stock solution ang kailangan para makagawa ng')} $v2 mL '
              '${_l('of a', 'ng')} $c2% ${_l('solution?', 'na solution?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
      'answer': _dec(diluent ? v2 - v1 : v1),
      'hint': 'C₁V₁ = C₂V₂${diluent ? _l('; water = V₂ − V₁', '; tubig = V₂ − V₁') : ''}',
      'why': 'V₁ = $c2 × $v2 / $c1 = ${_dec(v1)} mL${diluent ? '\n${_l('Water', 'Tubig')} = $v2 − ${_dec(v1)} = ${_dec(v2 - v1)} mL' : ''}',
    };
  }
  if (_rng.nextBool()) {
    final ratio = _pick(const [1000, 2000, 5000, 10000]), dose = _in(1, 20) * .05, perMl = 1000 / ratio, ml = dose / perMl;
    return {
      'q': '${_l('A drug comes as a', 'Ang gamot ay nasa')} 1:$ratio ${_l('solution. How many mL contain', 'na solution. Ilang mL ang may laman na')} ${_dec(dose)} mg? '
          '(${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
      'answer': _dec(ml),
      'hint': _l('1:1000 means 1 g in 1,000 mL, which is 1 mg per mL.', 'Ang 1:1000 ay 1 g sa 1,000 mL, ibig sabihin 1 mg bawat mL.'),
      'why': '1 g / $ratio mL = 1,000 mg / $ratio mL = ${_dec(perMl, 4)} mg/mL\n${_dec(dose)} ÷ ${_dec(perMl, 4)} = ${_dec(ml)} mL',
    };
  }
  final vial = _pick(const [250, 500, 1000, 2000]), add = _pick(const [2, 2.5, 4, 5, 10]), perMl = vial / add, dose = _in(2, 20) * 25, ml = dose / perMl;
  if (dose > vial) return null;
  return {
    'q': '${_l('A vial has', 'Ang vial ay may')} $vial mg ${_l('of powder. You add', 'na powder. Magdadagdag ka ng')} ${_dec(add)} mL ${_l('of diluent. How many mL do you draw up for a', 'na diluent. Ilang mL ang kukunin mo para sa')} '
        '$dose-mg ${_l('dose?', 'na dose?')} (${_l('to 2 decimal places', 'hanggang 2 decimal places')})',
    'answer': _dec(ml),
    'hint': _l('First find mg per mL, then D / H.', 'Hanapin muna ang mg bawat mL, tapos D / H.'),
    'why': '$vial mg / ${_dec(add)} mL = ${_dec(perMl)} mg/mL\n$dose ÷ ${_dec(perMl)} = ${_dec(ml)} mL',
  };
}
