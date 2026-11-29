part of 'algebra.dart';

// ----- Engineering economy and business math (Nov 30): time value of money, annuities, depreciation, break-even,
// business percentages. Money is in pesos and rounded to centavos; rates are given in each question (VAT too), so
// nothing depends on this year's tax rules. Simple and compound interest are in modern.dart (_interest).

// With thousands commas (modern.dart's _peso has none).
String _pesos(num v) => v < 0 ? '−₱${_money(-v)}' : '₱${_money(v)}'; // "−₱707,550.00", not "₱−707,550.00"
// 12345.6 → "12,345.60"
String _money(num v) {
  final s = v.abs().toStringAsFixed(2), whole = s.substring(0, s.length - 3);
  final grouped = whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${v < 0 ? '−' : ''}$grouped${s.substring(s.length - 3)}';
}

String get _centavos => _l('to the nearest centavo', 'hanggang sentimo');
String _compounded(int m) => '${_l('compounded', 'compounded')} ${_l(_periods[m]!.$1, _periods[m]!.$2)}';

// ----- Time value of money -----
Map? _timeValue(int level) {
  final m = _pick(_periods.keys.toList()), r = _in(4, 96) / 4; // nominal % per year, in quarter-percent steps
  if (level == 1) {
    final eff = (pow(1 + r / 100 / m, m) - 1) * 100;
    return {
      'q': '${_l('A bank pays', 'Ang bangko ay nagbabayad ng')} ${_dec(r)}% ${_l('a year', 'bawat taon')}, ${_compounded(m)}. ${_l('Find the effective annual rate, in %', 'Hanapin ang effective annual rate, sa %')} ($_fourDp).',
      'answer': _dec(eff, 4),
      'hint': 'i_eff = (1 + r/m)^m − 1',
      'why': '(1 + ${_dec(r / 100, 4)}/$m)^$m − 1 = ${_dec(eff / 100, 6)} = ${_dec(eff, 4)}%',
    };
  }
  final years = _in(1, 30), i = r / 100 / m, n = m * years;
  if (level == 2) {
    final future = _rng.nextBool(), amount = _in(10, 2000) * 500, factor = pow(1 + i, n).toDouble();
    return {
      'q': future
          ? '${_pesos(amount)} ${_l('is deposited at', 'ay idineposito sa')} ${_dec(r)}% ${_compounded(m)}. ${_l('How much is it worth after', 'Magkano na ito pagkatapos ng')} $years ${_l('years', 'taon')}? ($_centavos)'
          : '${_l('How much must be deposited now at', 'Magkano ang dapat ideposito ngayon sa')} ${_dec(r)}% ${_compounded(m)} ${_l('to have', 'para magkaroon ng')} ${_pesos(amount)} ${_l('in', 'sa loob ng')} $years ${_l('years', 'taon')}? ($_centavos)',
      'answer': _dec(future ? amount * factor : amount / factor),
      'hint': future ? 'F = P(1 + i)ⁿ, i = r/m, n = m × ${_l('years', 'taon')}' : 'P = F / (1 + i)ⁿ, i = r/m, n = m × ${_l('years', 'taon')}',
      'why': 'i = ${_dec(i, 6)}, n = $n, (1 + i)ⁿ = ${_dec(factor, 6)}\n${future ? 'F = ${_money(amount)} × ${_dec(factor, 6)}' : 'P = ${_money(amount)} ÷ ${_dec(factor, 6)}'} = ${_pesos(future ? amount * factor : amount / factor)}',
    };
  }
  final p = _in(10, 1000) * 1000;
  switch (_rng.nextInt(3)) {
    case 0:
      final f = p * exp(r / 100 * years);
      return {
        'q': '${_pesos(p)} ${_l('earns', 'ay kumikita ng')} ${_dec(r)}% ${_l('compounded continuously. Find its worth after', 'compounded continuously. Hanapin ang halaga nito pagkatapos ng')} $years ${_l('years', 'taon')} ($_centavos).',
        'answer': _dec(f),
        'hint': 'F = P·e^(rt)',
        'why': 'F = ${_money(p)} × e^(${_dec(r / 100, 4)} × $years) = ${_pesos(f)}',
      };
    case 1:
      final times = _in(11, 50) / 10, t = log(times) / log(1 + r / 100);
      return {
        'q': '${_l('How many years does it take money to grow', 'Ilang taon bago lumaki ang pera ng')} ${_dec(times, 1)} ${_l('times at', 'beses sa')} ${_dec(r)}% ${_l('compounded annually?', 'compounded annually?')} ($_twoDp)',
        'answer': _dec(t),
        'hint': 'n = ln(F/P) / ln(1 + i)',
        'why': 'n = ln(${_dec(times, 1)}) / ln(${_dec(1 + r / 100, 4)}) = ${_dec(t)} ${_l('years', 'taon')}',
      };
    default:
      final f = p * _in(105, 400) / 100, rate = (pow(f / p, 1 / years) - 1) * 100;
      return {
        'q': '${_pesos(p)} ${_l('grew to', 'ay lumaki hanggang')} ${_pesos(f)} ${_l('in', 'sa loob ng')} $years ${_l('years. What annual rate, compounded annually, did it earn, in %?', 'taon. Anong annual rate, compounded annually, ang kinita nito, sa %?')} ($_fourDp)',
        'answer': _dec(rate, 4),
        'hint': 'i = (F/P)^(1/n) − 1',
        'why': 'i = (${_money(f)} / ${_money(p)})^(1/$years) − 1 = ${_dec(rate, 4)}%',
      };
  }
}

// ----- Annuities -----
// (1 + i)ⁿ − 1 over i: the future worth of ₱1 a period.
double _fwFactor(double i, int n) => (pow(1 + i, n) - 1) / i;
double _pwFactor(double i, int n) => (1 - pow(1 + i, -n)) / i;

Map? _annuity(int level) {
  final r = _in(2, 24) / 2;
  if (level == 1) {
    final a = _in(1, 200) * 500, n = _in(2, 30), i = r / 100, f = a * _fwFactor(i, n);
    return {
      'q': '${_pesos(a)} ${_l('is deposited at the end of every year for', 'ay idinedeposito sa katapusan ng bawat taon sa loob ng')} $n ${_l('years at', 'taon sa')} ${_dec(r, 1)}% ${_l('a year. How much is in the account at the end?', 'bawat taon. Magkano ang laman ng account sa dulo?')} ($_centavos)',
      'answer': _dec(f),
      'hint': 'F = A[(1 + i)ⁿ − 1] / i',
      'why': 'F = ${_money(a)} × [(1 + ${_dec(i, 4)})^$n − 1] / ${_dec(i, 4)} = ${_pesos(f)}',
    };
  }
  if (level == 2) {
    // A loan paid monthly.
    final p = _in(10, 2000) * 1000, years = _in(1, 30), i = r / 100 / 12, n = years * 12, a = p / _pwFactor(i, n), askTotal = _rng.nextBool();
    return {
      'q': '${_l('A loan of', 'Ang utang na')} ${_pesos(p)} ${_l('at', 'sa')} ${_dec(r, 1)}% ${_l('a year, compounded monthly, is paid in equal monthly payments for', 'bawat taon, compounded monthly, ay binabayaran nang pantay buwan-buwan sa loob ng')} $years ${_l('years', 'taon')}. '
          '${askTotal ? _l('How much interest is paid in all?', 'Magkano ang kabuuang interest na nabayaran?') : _l('Find the monthly payment.', 'Hanapin ang buwanang bayad.')} ($_centavos)',
      'answer': _dec(askTotal ? a * n - p : a),
      'hint': 'A = P·i / [1 − (1 + i)^(−n)], i = r/12, n = 12 × ${_l('years', 'taon')}',
      'why': 'i = ${_dec(i, 6)}, n = $n\nA = ${_money(p)} × ${_dec(i, 6)} / [1 − (1 + ${_dec(i, 6)})^(−$n)] = ${_pesos(a)}'
          '${askTotal ? '\n${_l('Interest', 'Interest')} = $n × ${_money(a)} − ${_money(p)} = ${_pesos(a * n - p)}' : ''}',
    };
  }
  final n = _in(3, 25), i = r / 100;
  switch (_rng.nextInt(3)) {
    case 0:
      final f = _in(20, 2000) * 1000, a = f / _fwFactor(i, n);
      return {
        'q': '${_l('A sinking fund must reach', 'Ang sinking fund ay dapat umabot ng')} ${_pesos(f)} ${_l('in', 'sa loob ng')} $n ${_l('years at', 'taon sa')} ${_dec(r, 1)}% ${_l('a year. Find the deposit at the end of each year.', 'bawat taon. Hanapin ang deposito sa katapusan ng bawat taon.')} ($_centavos)',
        'answer': _dec(a),
        'hint': 'A = F·i / [(1 + i)ⁿ − 1]',
        'why': 'A = ${_money(f)} × ${_dec(i, 4)} / [(1 + ${_dec(i, 4)})^$n − 1] = ${_pesos(a)}',
      };
    case 1:
      // Deferred: the first payment comes at the end of year d + 1.
      final a = _in(1, 200) * 1000, d = _in(1, 10), p = a * _pwFactor(i, n) / pow(1 + i, d);
      return {
        'q': '${_l('Payments of', 'Mga bayad na')} ${_pesos(a)} ${_l('a year for', 'bawat taon sa loob ng')} $n ${_l('years start at the end of year', 'taon ay magsisimula sa katapusan ng taon')} ${d + 1}. ${_l('Find their present worth at', 'Hanapin ang present worth nila sa')} ${_dec(r, 1)}% ($_centavos).',
        'answer': _dec(p),
        'hint': _l('P = A[1 − (1 + i)^(−n)]/i, then bring it back d more years: ÷ (1 + i)^d.', 'P = A[1 − (1 + i)^(−n)]/i, tapos ibalik pa nang d taon: ÷ (1 + i)^d.'),
        'why': '${_l('Worth at year', 'Halaga sa taon')} $d: ${_money(a)} × ${_dec(_pwFactor(i, n), 6)} = ${_pesos(a * _pwFactor(i, n))}\n÷ (1 + ${_dec(i, 4)})^$d = ${_pesos(p)}',
      };
    default:
      // Annuity due: payments at the start of each period.
      final a = _in(1, 200) * 500, f = a * _fwFactor(i, n) * (1 + i);
      return {
        'q': '${_pesos(a)} ${_l('is deposited at the START of every year for', 'ay idinedeposito sa SIMULA ng bawat taon sa loob ng')} $n ${_l('years at', 'taon sa')} ${_dec(r, 1)}%. ${_l('How much is in the account at the end of year', 'Magkano ang laman ng account sa katapusan ng taon')} $n? ($_centavos)',
        'answer': _dec(f),
        'hint': _l('Annuity due: the ordinary annuity × (1 + i).', 'Annuity due: ang ordinary annuity × (1 + i).'),
        'why': '${_money(a)} × ${_dec(_fwFactor(i, n), 6)} × ${_dec(1 + i, 4)} = ${_pesos(f)}',
      };
  }
}

// ----- Depreciation -----
Map? _depreciation(int level) {
  final cost = _in(20, 2000) * 1000, n = _in(3, 20), salvage = cost * _in(0, 30) ~/ 100 ~/ 100 * 100, k = _in(1, n - 1);
  final what = _l('A machine costs', 'Ang makina ay nagkakahalaga ng');
  final life = '${_l('lasts', 'tumatagal ng')} $n ${_l('years and has a salvage value of', 'taon at may salvage value na')} ${_pesos(salvage)}';
  if (level == 1) {
    final d = (cost - salvage) / n, askBook = _rng.nextBool();
    return {
      'q': '$what ${_pesos(cost)}, $life. ${_l('By straight-line depreciation, find', 'Gamit ang straight-line depreciation, hanapin ang')} '
          '${askBook ? '${_l('its book value after', 'book value nito pagkatapos ng')} $k ${_l('years', 'taon')}' : _l('the yearly depreciation', 'taunang depreciation')} ($_centavos).',
      'answer': _dec(askBook ? cost - k * d : d),
      'hint': 'd = (C − SV) / n; BV = C − k·d',
      'why': 'd = (${_money(cost)} − ${_money(salvage)}) / $n = ${_pesos(d)}${askBook ? '\nBV = ${_money(cost)} − $k × ${_money(d)} = ${_pesos(cost - k * d)}' : ''}',
    };
  }
  final digits = n * (n + 1) ~/ 2;
  if (level == 2) {
    if (_rng.nextBool()) {
      // Sum-of-years'-digits: year k takes (n − k + 1) / (n(n + 1)/2) of the depreciable amount.
      final d = (cost - salvage) * (n - k + 1) / digits;
      return {
        'q': '$what ${_pesos(cost)}, $life. ${_l("By the sum-of-years'-digits method, find the depreciation in year", "Gamit ang sum-of-years'-digits method, hanapin ang depreciation sa taon")} $k ($_centavos).',
        'answer': _dec(d),
        'hint': 'd_k = (C − SV)(n − k + 1) / [n(n + 1)/2]',
        'why': '${_l('Sum of digits', 'Sum ng digits')} = $digits\nd$k = ${_money(cost - salvage)} × ${n - k + 1}/$digits = ${_pesos(d)}',
      };
    }
    // Double declining balance: 2/n of the book value each year.
    final bv = cost * pow(1 - 2 / n, k);
    return {
      'q': '$what ${_pesos(cost)} ${_l('and lasts', 'at tumatagal ng')} $n ${_l('years. By double declining balance, find its book value after', 'taon. Gamit ang double declining balance, hanapin ang book value nito pagkatapos ng')} $k ${_l('years', 'taon')} ($_centavos).',
      'answer': _dec(bv),
      'hint': 'BV_k = C(1 − 2/n)^k',
      'why': 'BV = ${_money(cost)} × (1 − 2/$n)^$k = ${_pesos(bv)}',
    };
  }
  if (salvage == 0) return null;
  switch (_rng.nextInt(3)) {
    case 0:
      final used = [for (var j = 1; j <= k; j++) n - j + 1].reduce((a, b) => a + b), bv = cost - (cost - salvage) * used / digits;
      return {
        'q': '$what ${_pesos(cost)}, $life. ${_l("By the sum-of-years'-digits method, find its book value after", "Gamit ang sum-of-years'-digits method, hanapin ang book value nito pagkatapos ng")} $k ${_l('years', 'taon')} ($_centavos).',
        'answer': _dec(bv),
        'hint': _l('BV = C − (C − SV) × (sum of the first k year-digits) / [n(n + 1)/2]', 'BV = C − (C − SV) × (sum ng unang k year-digits) / [n(n + 1)/2]'),
        'why': '${[for (var j = 1; j <= k; j++) n - j + 1].join(' + ')} = $used; ${_l('sum of digits', 'sum ng digits')} = $digits\nBV = ${_money(cost)} − ${_money(cost - salvage)} × $used/$digits = ${_pesos(bv)}',
      };
    case 1:
      // Declining balance (Matheson): the fixed rate that ends exactly at the salvage value.
      final rate = 1 - pow(salvage / cost, 1 / n), bv = cost * pow(1 - rate, k);
      return {
        'q': '$what ${_pesos(cost)}, $life. ${_l('By the declining balance (Matheson) method, find its book value after', 'Gamit ang declining balance (Matheson) method, hanapin ang book value nito pagkatapos ng')} $k ${_l('years', 'taon')} ($_centavos).',
        'answer': _dec(bv),
        'hint': 'k = 1 − (SV/C)^(1/n); BV = C(1 − k)^years',
        'why': 'k = 1 − (${_money(salvage)}/${_money(cost)})^(1/$n) = ${_dec(rate, 6)}\nBV = ${_money(cost)} × (1 − ${_dec(rate, 6)})^$k = ${_pesos(bv)}',
      };
    default:
      // Sinking fund method.
      final i = _in(2, 24) / 200, bv = cost - (cost - salvage) * _fwFactor(i, k) / _fwFactor(i, n);
      return {
        'q': '$what ${_pesos(cost)}, $life. ${_l('By the sinking fund method at', 'Gamit ang sinking fund method sa')} ${_dec(i * 100, 1)}%, ${_l('find its book value after', 'hanapin ang book value nito pagkatapos ng')} $k ${_l('years', 'taon')} ($_centavos).',
        'answer': _dec(bv),
        'hint': 'BV = C − (C − SV) × [(1 + i)^k − 1] / [(1 + i)ⁿ − 1]',
        'why': 'BV = ${_money(cost)} − ${_money(cost - salvage)} × ${_dec(_fwFactor(i, k), 6)} / ${_dec(_fwFactor(i, n), 6)} = ${_pesos(bv)}',
      };
  }
}

// ----- Break-even -----
Map? _breakEven(int level) {
  final fixed = _in(10, 2000) * 1000, price = _in(20, 2000), unit = price * _in(20, 85) ~/ 100, margin = price - unit;
  if (margin <= 0) return null;
  final costs = '${_l('Fixed costs are', 'Ang fixed costs ay')} ${_pesos(fixed)}. ${_l('Each unit sells for', 'Bawat unit ay ibinebenta sa')} ${_pesos(price)} ${_l('and costs', 'at nagkakahalaga ng')} ${_pesos(unit)} ${_l('to make', 'gawin')}.';
  if (level == 1) {
    final units = (fixed / margin - 1e-9).ceil();
    return {
      'q': '$costs ${_l('How many units must be sold to break even? (round up)', 'Ilang unit ang dapat maibenta para mag-break even? (round up)')}',
      'answer': '$units',
      'check': 'exact',
      'hint': _l('Break-even units = fixed costs ÷ (price − variable cost per unit).', 'Break-even units = fixed costs ÷ (presyo − variable cost bawat unit).'),
      'why': '${_money(fixed)} ÷ (${_money(price)} − ${_money(unit)}) = ${_dec(fixed / margin)}  →  $units',
    };
  }
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final q = _in(1, 20) * (fixed ~/ margin ~/ 10 + 1), profit = q * margin - fixed;
        return {
          'q': '$costs ${_l('Find the profit (− for a loss) when', 'Hanapin ang kita (− kung lugi) kapag')} $q ${_l('units are sold', 'na unit ang naibenta')} ($_centavos).',
          'answer': _dec(profit),
          'hint': _l('Profit = units × (price − variable cost) − fixed costs.', 'Kita = units × (presyo − variable cost) − fixed costs.'),
          'why': '$q × ${_money(margin)} − ${_money(fixed)} = ${_pesos(profit)}',
        };
      case 1:
        final sales = fixed / (margin / price);
        return {
          'q': '$costs ${_l('Find the break-even sales, in pesos', 'Hanapin ang break-even sales, sa piso')} ($_centavos).',
          'answer': _dec(sales),
          'hint': _l('Break-even sales = fixed costs ÷ contribution margin ratio, where the ratio = (price − VC) / price.', 'Break-even sales = fixed costs ÷ contribution margin ratio, kung saan ratio = (presyo − VC) / presyo.'),
          'why': '${_l('Ratio', 'Ratio')} = ${_money(margin)} / ${_money(price)} = ${_dec(margin / price, 6)}\n${_money(fixed)} ÷ ${_dec(margin / price, 6)} = ${_pesos(sales)}',
        };
      default:
        final target = _in(1, 200) * 1000, units = ((fixed + target) / margin - 1e-9).ceil();
        return {
          'q': '$costs ${_l('How many units must be sold for a profit of', 'Ilang unit ang dapat maibenta para kumita ng')} ${_pesos(target)}? (${_l('round up', 'i-round up')})',
          'answer': '$units',
          'check': 'exact',
          'hint': _l('Units = (fixed costs + target profit) ÷ (price − variable cost).', 'Units = (fixed costs + target na kita) ÷ (presyo − variable cost).'),
          'why': '(${_money(fixed)} + ${_money(target)}) ÷ ${_money(margin)} = ${_dec((fixed + target) / margin)}  →  $units',
        };
    }
  }
  if (_rng.nextBool()) {
    // The price needed to break even at a planned volume.
    final volume = _in(1, 100) * 100, need = unit + fixed / volume;
    return {
      'q': '${_l('Fixed costs are', 'Ang fixed costs ay')} ${_pesos(fixed)} ${_l('and each unit costs', 'at bawat unit ay nagkakahalaga ng')} ${_pesos(unit)} ${_l('to make. What price breaks even if', 'gawin. Anong presyo ang mag-break even kung')} $volume ${_l('units are sold?', 'na unit ang maibebenta?')} ($_centavos)',
      'answer': _dec(need),
      'hint': _l('Price = variable cost + fixed costs ÷ units.', 'Presyo = variable cost + fixed costs ÷ units.'),
      'why': '${_money(unit)} + ${_money(fixed)} ÷ $volume = ${_pesos(need)}',
    };
  }
  // Margin of safety: how far sales can drop before a loss.
  final breakUnits = fixed / margin, planned = (breakUnits * _in(110, 300) / 100).ceil(), safety = (planned - breakUnits) / planned * 100;
  return {
    'q': '$costs ${_l('The plan is to sell', 'Ang plano ay magbenta ng')} $planned ${_l('units. Find the margin of safety, in %', 'na unit. Hanapin ang margin of safety, sa %')} ($_twoDp).',
    'answer': _dec(safety),
    'hint': _l('Margin of safety = (planned − break-even) ÷ planned × 100.', 'Margin of safety = (plano − break-even) ÷ plano × 100.'),
    'why': '${_l('Break-even', 'Break-even')} = ${_money(fixed)} ÷ ${_money(margin)} = ${_dec(breakUnits)} ${_l('units', 'units')}\n($planned − ${_dec(breakUnits)}) ÷ $planned × 100 = ${_dec(safety)}%',
  };
}

// ----- Business percentages -----
Map? _bizPercent(int level) {
  final price = _in(50, 50000), pct = _in(1, 60), vat = _pick(const [5, 10, 12, 15, 20]);
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        return {
          'q': '${_l('An item marked', 'Ang item na may presyong')} ${_pesos(price)} ${_l('is sold at', 'ay ibinebenta nang')} $pct% ${_l('off. Find the sale price', 'off. Hanapin ang sale price')} ($_centavos).',
          'answer': _dec(price * (1 - pct / 100)),
          'hint': _l('Sale price = price × (1 − discount).', 'Sale price = presyo × (1 − discount).'),
          'why': '${_money(price)} × ${_dec(1 - pct / 100)} = ${_pesos(price * (1 - pct / 100))}',
        };
      case 1:
        return {
          'q': '${_l('An item costs the store', 'Ang item ay nagkakahalaga sa tindahan ng')} ${_pesos(price)}. ${_l('It is marked up', 'Ito ay may markup na')} $pct% ${_l('on cost. Find the selling price', 'sa cost. Hanapin ang selling price')} ($_centavos).',
          'answer': _dec(price * (1 + pct / 100)),
          'hint': _l('Selling price = cost × (1 + markup).', 'Selling price = cost × (1 + markup).'),
          'why': '${_money(price)} × ${_dec(1 + pct / 100)} = ${_pesos(price * (1 + pct / 100))}',
        };
      default:
        final sales = _in(10, 5000) * 100, rate = _in(1, 20) / 2;
        return {
          'q': '${_l('An agent earns', 'Ang ahente ay kumikita ng')} ${_dec(rate, 1)}% ${_l('commission on sales of', 'na commission sa benta na')} ${_pesos(sales)}. ${_l('Find the commission', 'Hanapin ang commission')} ($_centavos).',
          'answer': _dec(sales * rate / 100),
          'hint': _l('Commission = sales × rate.', 'Commission = benta × rate.'),
          'why': '${_money(sales)} × ${_dec(rate / 100, 3)} = ${_pesos(sales * rate / 100)}',
        };
    }
  }
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        // VAT already in the price: the tax part is price × vat / (100 + vat).
        final tax = price * vat / (100 + vat);
        return {
          'q': '${_l('A price of', 'Ang presyong')} ${_pesos(price)} ${_l('already includes', 'ay kasama na ang')} $vat% VAT. ${_l('How much of it is VAT?', 'Magkano rito ang VAT?')} ($_centavos)',
          'answer': _dec(tax),
          'hint': _l('VAT = price × rate / (100 + rate).', 'VAT = presyo × rate / (100 + rate).'),
          'why': '${_money(price)} × $vat / ${100 + vat} = ${_pesos(tax)}',
        };
      case 1:
        final d2 = _in(1, 40), net = price * (1 - pct / 100) * (1 - d2 / 100);
        return {
          'q': '${_l('A list price of', 'Ang list price na')} ${_pesos(price)} ${_l('gets successive discounts of', 'ay may sunod-sunod na discount na')} $pct% ${_l('and', 'at')} $d2%. ${_l('Find the net price', 'Hanapin ang net price')} ($_centavos).',
          'answer': _dec(net),
          'hint': _l('Take each discount from what is left: price × (1 − d₁)(1 − d₂).', 'Kunin ang bawat discount mula sa natira: presyo × (1 − d₁)(1 − d₂).'),
          'why': '${_money(price)} × ${_dec(1 - pct / 100)} × ${_dec(1 - d2 / 100)} = ${_pesos(net)}',
        };
      default:
        // Markup on selling price to markup on cost.
        final onSelling = _in(5, 60), onCost = onSelling / (100 - onSelling) * 100;
        return {
          'q': '${_l('A store marks up', 'Ang tindahan ay nagma-markup ng')} $onSelling% ${_l('on the selling price. What is that markup as a percent of cost?', 'sa selling price. Ano ang markup na iyon bilang percent ng cost?')} ($_twoDp)',
          'answer': _dec(onCost),
          'hint': _l('On cost = on selling ÷ (1 − on selling).', 'Sa cost = sa selling ÷ (1 − sa selling).'),
          'why': '${_dec(onSelling / 100)} ÷ ${_dec(1 - onSelling / 100)} = ${_dec(onCost / 100, 4)} = ${_dec(onCost)}%',
        };
    }
  }
  switch (_rng.nextInt(3)) {
    case 0:
      // Working back: the price before the discount.
      final sale = _in(50, 50000);
      return {
        'q': '${_l('After a', 'Pagkatapos ng')} $pct% ${_l('discount an item costs', 'discount, ang item ay nagkakahalaga ng')} ${_pesos(sale)}. ${_l('What was the original price?', 'Ano ang orihinal na presyo?')} ($_centavos)',
        'answer': _dec(sale / (1 - pct / 100)),
        'hint': _l('Original = sale price ÷ (1 − discount).', 'Orihinal = sale price ÷ (1 − discount).'),
        'why': '${_money(sale)} ÷ ${_dec(1 - pct / 100)} = ${_pesos(sale / (1 - pct / 100))}',
      };
    case 1:
      final d2 = _in(1, 40), d3 = _in(1, 30), single = (1 - (1 - pct / 100) * (1 - d2 / 100) * (1 - d3 / 100)) * 100;
      return {
        'q': '${_l('What single discount equals the chain discount', 'Anong iisang discount ang katumbas ng chain discount na')} $pct%, $d2%, $d3%? (${_l('in %', 'sa %')}, $_twoDp)',
        'answer': _dec(single),
        'hint': _l('Single = 1 − (1 − d₁)(1 − d₂)(1 − d₃).', 'Iisa = 1 − (1 − d₁)(1 − d₂)(1 − d₃).'),
        'why': '1 − ${_dec(1 - pct / 100)} × ${_dec(1 - d2 / 100)} × ${_dec(1 - d3 / 100)} = ${_dec(single / 100, 4)} = ${_dec(single)}%',
      };
    default:
      // The price before VAT, from a price with VAT added.
      final withVat = price * (100 + vat) / 100, cost = price * (100 - pct) / 100;
      return {
        'q': '${_l('An item costs', 'Ang item ay nagkakahalaga ng')} ${_pesos(cost)} ${_l('and sells for', 'at ibinebenta sa')} ${_pesos(withVat)} ${_l('including', 'kasama ang')} $vat% VAT. ${_l('Find the gross profit before VAT', 'Hanapin ang gross profit bago ang VAT')} ($_centavos).',
        'answer': _dec(withVat / (1 + vat / 100) - _r2(cost)),
        'hint': _l('Price before VAT = price ÷ (1 + rate); profit = that − cost.', 'Presyo bago VAT = presyo ÷ (1 + rate); kita = iyon − cost.'),
        'why': '${_money(withVat)} ÷ ${_dec(1 + vat / 100)} = ${_pesos(withVat / (1 + vat / 100))}\n− ${_money(cost)} = ${_pesos(withVat / (1 + vat / 100) - _r2(cost))}',
      };
  }
}
