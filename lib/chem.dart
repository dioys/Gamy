part of 'algebra.dart';

// ----- General chemistry (Nov 29): significant figures, moles, percent composition and empirical formulas,
// stoichiometry, gas laws, molarity, pH. Every level mixes several kinds of problem built from random parts
// (the no-repeat rule). Answers are checked within 1%, so a periodic table with fewer decimals is fine.

const _atomic = {
  'H': 1.008, 'C': 12.011, 'N': 14.007, 'O': 15.999, 'Na': 22.990, 'Mg': 24.305, 'Al': 26.982, 'P': 30.974,
  'S': 32.06, 'Cl': 35.45, 'K': 39.098, 'Ca': 40.078, 'Mn': 54.938, 'Fe': 55.845, 'Cu': 63.546, 'Zn': 65.38,
};
const _compounds = ['H2O', 'CO2', 'NaCl', 'C6H12O6', 'NH3', 'CH4', 'H2SO4', 'CaCO3', 'NaOH', 'HCl', 'KMnO4', 'MgO',
  'Fe2O3', 'C2H6O', 'NaHCO3', 'KCl', 'CaCl2', 'Al2O3', 'C3H8', 'CuSO4', 'ZnO', 'Na2CO3', 'KNO3', 'H3PO4', 'C12H22O11'];

// "C6H12O6" → {C: 6, H: 12, O: 6}
Map<String, int> _atoms(String f) {
  final out = <String, int>{};
  for (final m in RegExp(r'([A-Z][a-z]?)(\d*)').allMatches(f)) {
    out[m[1]!] = (out[m[1]!] ?? 0) + (m[2]!.isEmpty ? 1 : int.parse(m[2]!));
  }
  return out;
}

double _molar(String f) => _atoms(f).entries.fold(0.0, (s, e) => s + _atomic[e.key]! * e.value);
String _chem(String f) => f.replaceAllMapped(RegExp(r'\d'), (m) => _subs[int.parse(m[0]!)]); // H2O → H₂O
String _sci(num v, [int digits = 3]) {
  // 10.0, not 10: a whole-number 10^24 overflows (Nov 30: 188 g of KNO₃ came out as "558846.12 × 10^24").
  var e = (log(v.abs()) / ln10).floor();
  var m = v / pow(10.0, e);
  if (double.parse(m.abs().toStringAsFixed(digits - 1)) >= 10) {
    m /= 10; // 9.996 rounds up to 10.0: write 1.00 × 10^(e + 1)
    e++;
  }
  return '${_dec(m, digits - 1)} × 10^${e < 0 ? '($e)' : e}'.replaceAll('-', '−');
}

const _avogadro = 6.022e23;

// ----- Significant figures -----
Map? _sigfigs(int level) {
  if (level == 1) {
    // Built so the count is known: leading zeros never count, zeros between digits do, trailing zeros count
    // only with a decimal point.
    final n = _in(2, 6), digits = [_in(1, 9), for (var i = 1; i < n - 1; i++) _in(0, 9), _in(1, 9)].take(n).join();
    final (String shown, int count, String why) = switch (_rng.nextInt(4)) {
      0 => ('0.${'0' * _in(1, 3)}$digits', n, _l('Leading zeros never count.', 'Hindi kailanman bilang ang zeros sa unahan.')),
      1 => ('$digits${'0' * _in(1, 3)}', n, _l('Trailing zeros with no decimal point don\'t count.', 'Hindi bilang ang zeros sa dulo kapag walang decimal point.')),
      2 => ('$digits.${'0' * _in(1, 2)}', -1, _l('Trailing zeros after a decimal point count.', 'Bilang ang zeros sa dulo pagkatapos ng decimal point.')),
      _ => ('${digits.substring(0, 1)}.${digits.substring(1)}${'0' * _in(0, 2)}', -1, _l('Trailing zeros after a decimal point count.', 'Bilang ang zeros sa dulo pagkatapos ng decimal point.')),
    };
    final sig = count > 0 ? count : shown.replaceAll('.', '').replaceFirst(RegExp(r'^0+'), '').length;
    return {
      'q': '${_l('How many significant figures are in', 'Ilang significant figures ang nasa')} $shown?',
      'answer': '$sig',
      'hint': _l('Non-zero digits and zeros between them count; leading zeros don\'t; trailing zeros count only with a decimal point.',
          'Bilang ang non-zero digits at zeros sa pagitan nila; hindi bilang ang zeros sa unahan; ang zeros sa dulo ay bilang lang kapag may decimal point.'),
      'why': '$why\n$shown → $sig',
    };
  }
  String round(double v, int n) {
    final p = double.parse(v.toStringAsPrecision(n));
    return p.toStringAsFixed(max(0, n - 1 - (log(p.abs()) / ln10).floor())); // keeps zeros that count: 2.00
  }
  if (level == 2) {
    final v = _in(10000, 9999999) / pow(10, _in(0, 7)), n = _in(2, 4), r = round(v.toDouble(), n);
    return {
      'q': '${_l('Round', 'I-round ang')} ${_dec(v, 7)} ${_l('to', 'sa')} $n ${_l('significant figures.', 'significant figures.')}',
      'answer': r,
      'check': 'exact',
      'hint': _l('Count from the first non-zero digit, then round the next digit.', 'Magbilang mula sa unang non-zero digit, tapos i-round ang kasunod na digit.'),
      'why': '${_dec(v, 7)} → $r',
    };
  }
  // Multiply/divide (fewest significant figures) or add/subtract (fewest decimal places).
  final a = _in(100, 9999) / pow(10, _in(0, 3)), b = _in(10, 999) / pow(10, _in(0, 2));
  // Whole numbers ending in 0 are left out: whether "120" has 2 or 3 significant figures is unclear.
  if (RegExp(r'^\d*0$').hasMatch(_dec(a, 6)) || RegExp(r'^\d*0$').hasMatch(_dec(b, 6))) return null;
  int sigOf(num v) => _dec(v, 6).replaceAll('.', '').replaceAll('−', '').replaceFirst(RegExp(r'^0+'), '').length;
  int placesOf(num v) => _dec(v, 6).contains('.') ? _dec(v, 6).split('.')[1].length : 0;
  final op = _pick(const ['×', '÷', '+', '−']);
  final raw = switch (op) { '×' => a * b, '÷' => a / b, '+' => a + b, _ => a - b }.toDouble();
  final multiply = op == '×' || op == '÷', keep = multiply ? min(sigOf(a), sigOf(b)) : min(placesOf(a), placesOf(b));
  final answer = multiply ? round(raw, keep) : raw.toStringAsFixed(keep);
  return {
    'q': '${_l('Work out', 'Kalkulahin')} ${_dec(a, 6)} $op ${_dec(b, 6)} ${_l('with the right number of significant figures.', 'gamit ang tamang dami ng significant figures.')}',
    'answer': answer,
    'check': 'exact',
    'hint': multiply
        ? _l('× and ÷: keep as many significant figures as the least precise number.', '× at ÷: panatilihin ang significant figures ng pinakakaunti.')
        : _l('+ and −: keep as many decimal places as the number with the fewest.', '+ at −: panatilihin ang decimal places ng may pinakakaunti.'),
    'why': '${_dec(a, 6)} $op ${_dec(b, 6)} = ${_dec(raw, 6)}\n'
        '${multiply ? '${_l('Fewest significant figures', 'Pinakakaunting significant figures')}: $keep' : '${_l('Fewest decimal places', 'Pinakakaunting decimal places')}: $keep'}  →  $answer',
  };
}

// ----- Moles -----
Map? _moles(int level) {
  final f = _pick(_compounds), mm = _molar(f), shown = _chem(f);
  if (level == 1) {
    final grams = _in(1, 500) * 1.0 + _in(0, 9) / 10, mol = grams / mm;
    return _rng.nextBool()
        ? {
            'q': '${_l('How many moles are in', 'Ilang moles ang nasa')} ${_dec(grams, 1)} g ${_l('of', 'ng')} $shown? (${_l('to 3 significant figures', 'hanggang 3 significant figures')})',
            'answer': _dec(mol, 4),
            'hint': 'n = m ÷ M',
            'why': 'M($shown) = ${_dec(mm, 2)} g/mol\n${_dec(grams, 1)} ÷ ${_dec(mm, 2)} = ${_dec(mol, 4)} mol',
          }
        : {
            'q': '${_l('What is the mass of', 'Ano ang mass ng')} ${_dec(mol, 3)} mol ${_l('of', 'ng')} $shown, ${_l('in grams?', 'sa gramo?')} ($_twoDp)',
            'answer': _dec(double.parse(_dec(mol, 3)) * mm),
            'hint': 'm = n × M',
            'why': 'M($shown) = ${_dec(mm, 2)} g/mol\n${_dec(mol, 3)} × ${_dec(mm, 2)} = ${_dec(double.parse(_dec(mol, 3)) * mm)} g',
          };
  }
  final grams = _in(1, 200) * 1.0, mol = grams / mm, molecules = mol * _avogadro;
  if (level == 2) {
    return {
      'q': '${_l('How many molecules (formula units) are in', 'Ilang molecules (formula units) ang nasa')} ${_dec(grams)} g ${_l('of', 'ng')} $shown? '
          '(${_l('like 3.01 × 10^23', 'gaya ng 3.01 × 10^23')})',
      'answer': _sci(molecules),
      'hint': _l('Grams → moles (÷ molar mass) → particles (× 6.022 × 10^23).', 'Gramo → moles (÷ molar mass) → particles (× 6.022 × 10^23).'),
      'why': '${_dec(grams)} ÷ ${_dec(mm, 2)} = ${_dec(mol, 4)} mol\n${_dec(mol, 4)} × 6.022 × 10^23 = ${_sci(molecules)}',
    };
  }
  final atoms = _atoms(f), el = _pick(atoms.keys.toList()), count = atoms[el]!, elementAtoms = molecules * count;
  return {
    'q': '${_l('How many', 'Ilang')} $el ${_l('atoms are in', 'atoms ang nasa')} ${_dec(grams)} g ${_l('of', 'ng')} $shown? (${_l('like 3.01 × 10^23', 'gaya ng 3.01 × 10^23')})',
    'answer': _sci(elementAtoms),
    'hint': _l('Grams → moles → molecules, then × the number of those atoms in one formula.', 'Gramo → moles → molecules, tapos × dami ng atoms na iyon sa isang formula.'),
    'why': '${_dec(grams)} ÷ ${_dec(mm, 2)} = ${_dec(mol, 4)} mol\n${_dec(mol, 4)} × 6.022 × 10^23 × $count = ${_sci(elementAtoms)}',
  };
}

// ----- Percent composition and empirical formulas -----
// A made-up formula of carbon, hydrogen and maybe O, N or Cl, with whole-number subscripts in lowest terms
// ("C3H8O"). Null when the subscripts share a factor.
String? _organic() {
  final third = _pick(const ['', 'O', 'N', 'Cl']);
  final subs = [_in(1, 6), _in(1, 12), if (third.isNotEmpty) _in(1, 3)];
  if (subs.reduce(_gcd) > 1) return null;
  final els = ['C', 'H', if (third.isNotEmpty) third];
  return [for (var i = 0; i < els.length; i++) '${els[i]}${subs[i] == 1 ? '' : subs[i]}'].join();
}

Map? _composition(int level) {
  if (level < 3) {
    final f = _rng.nextBool() ? _pick(_compounds) : _organic();
    if (f == null) return null;
    final atoms = _atoms(f), el = _pick(atoms.keys.toList()), mm = _molar(f);
    final part = _atomic[el]! * atoms[el]!, pct = part / mm * 100;
    if (level == 1) {
      return {
        'q': '${_l('What is the percent by mass of', 'Ano ang percent by mass ng')} $el ${_l('in', 'sa')} ${_chem(f)}? ($_twoDp)',
        'answer': _dec(pct),
        'hint': _l('% = (atomic mass × number of atoms) ÷ molar mass × 100.', '% = (atomic mass × dami ng atoms) ÷ molar mass × 100.'),
        'why': '${atoms[el]} × ${_dec(_atomic[el]!, 3)} = ${_dec(part, 3)}\n${_dec(part, 3)} ÷ ${_dec(mm, 3)} × 100 = ${_dec(pct)}%',
      };
    }
    final grams = _in(5, 500) * 1.0, mass = grams * part / mm;
    return {
      'q': '${_l('How many grams of', 'Ilang gramo ng')} $el ${_l('are in', 'ang nasa')} ${_dec(grams)} g ${_l('of', 'ng')} ${_chem(f)}? ($_twoDp)',
      'answer': _dec(mass),
      'hint': _l('Mass of element = mass of compound × its mass fraction.', 'Mass ng element = mass ng compound × mass fraction nito.'),
      'why': '${_l('Fraction', 'Fraction')} = ${_dec(part, 3)} ÷ ${_dec(mm, 3)} = ${_dec(part / mm, 4)}\n${_dec(grams)} × ${_dec(part / mm, 4)} = ${_dec(mass)} g',
    };
  }
  // Empirical formula from percents.
  final formula = _organic();
  if (formula == null) return null;
  final atoms = _atoms(formula), els = atoms.keys.toList(), subs = atoms.values.toList(), mm = _molar(formula);
  final pct = [for (var i = 0; i < els.length; i++) _atomic[els[i]]! * subs[i] / mm * 100];
  final multiple = _rng.nextBool(), k = _in(2, 4);
  return {
    'q': '${_l('A compound is', 'Ang isang compound ay')} ${[for (var i = 0; i < els.length; i++) '${_dec(pct[i])}% ${els[i]}'].join(', ')}. '
        '${multiple ? '${_l('Its molar mass is', 'Ang molar mass nito ay')} ${_dec(mm * k, 2)} g/mol. ${_l('What is its molecular formula?', 'Ano ang molecular formula nito?')}' : _l('What is its empirical formula?', 'Ano ang empirical formula nito?')}',
    'answer': _chem(multiple ? [for (var i = 0; i < els.length; i++) '${els[i]}${subs[i] * k == 1 ? '' : subs[i] * k}'].join() : formula),
    'check': 'formula',
    'hint': _l('Assume 100 g: grams ÷ atomic mass for each, then divide by the smallest.', 'Ipagpalagay na 100 g: gramo ÷ atomic mass ng bawat isa, tapos hatiin sa pinakamaliit.'),
    'why': [
      for (var i = 0; i < els.length; i++) '${els[i]}: ${_dec(pct[i])} ÷ ${_dec(_atomic[els[i]]!, 3)} = ${_dec(pct[i] / _atomic[els[i]]!, 3)}',
      '${_l('Divide by the smallest; whole-number ratio', 'Hatiin sa pinakamaliit; buong ratio')}: ${subs.join(' : ')}  →  ${_chem(formula)}',
      if (multiple) '${_dec(mm * k, 2)} ÷ ${_dec(mm, 2)} = $k  →  ${_chem([for (var i = 0; i < els.length; i++) '${els[i]}${subs[i] * k == 1 ? '' : subs[i] * k}'].join())}',
    ].join('\n'),
  };
}

// ----- Stoichiometry -----
// Balanced reactions: (coefficient, formula) for each side.
const _reactions = [
  ([(2, 'H2'), (1, 'O2')], [(2, 'H2O')]),
  ([(1, 'CH4'), (2, 'O2')], [(1, 'CO2'), (2, 'H2O')]),
  ([(1, 'N2'), (3, 'H2')], [(2, 'NH3')]),
  ([(2, 'Na'), (1, 'Cl2')], [(2, 'NaCl')]),
  ([(1, 'CaCO3')], [(1, 'CaO'), (1, 'CO2')]),
  ([(4, 'Fe'), (3, 'O2')], [(2, 'Fe2O3')]),
  ([(1, 'C3H8'), (5, 'O2')], [(3, 'CO2'), (4, 'H2O')]),
  ([(2, 'Mg'), (1, 'O2')], [(2, 'MgO')]),
  ([(1, 'Zn'), (2, 'HCl')], [(1, 'ZnCl2'), (1, 'H2')]),
  ([(2, 'Al'), (3, 'Cl2')], [(2, 'AlCl3')]),
  ([(1, 'C6H12O6'), (6, 'O2')], [(6, 'CO2'), (6, 'H2O')]),
  ([(2, 'KClO3')], [(2, 'KCl'), (3, 'O2')]),
  ([(1, 'NaOH'), (1, 'HCl')], [(1, 'NaCl'), (1, 'H2O')]),
];

String _side(List<(int, String)> s) => s.map((t) => '${t.$1 == 1 ? '' : t.$1}${_chem(t.$2)}').join(' + ');

Map? _stoich(int level) {
  final (left, right) = _pick(_reactions);
  final eq = '${_side(left)} → ${_side(right)}';
  final (ca, a) = _pick(left);
  final (cb, b) = _pick(right);
  if (level == 1) {
    final mol = _in(1, 200) / 10, v = mol * cb / ca;
    return {
      'q': '$eq. ${_l('How many moles of', 'Ilang moles ng')} ${_chem(b)} ${_l('come from', 'ang galing sa')} ${_dec(mol, 1)} mol ${_l('of', 'ng')} ${_chem(a)}? ($_twoDp)',
      'answer': _dec(v),
      'hint': _l('Use the mole ratio from the coefficients.', 'Gamitin ang mole ratio mula sa coefficients.'),
      'why': '${_dec(mol, 1)} × $cb/$ca = ${_dec(v)} mol',
    };
  }
  if (level == 2) {
    final grams = _in(1, 500) * 1.0, v = grams / _molar(a) * cb / ca * _molar(b);
    return {
      'q': '$eq. ${_l('How many grams of', 'Ilang gramo ng')} ${_chem(b)} ${_l('come from', 'ang galing sa')} ${_dec(grams)} g ${_l('of', 'ng')} ${_chem(a)}? ($_twoDp)',
      'answer': _dec(v),
      'hint': _l('Grams A → moles A → moles B (ratio) → grams B.', 'Gramo A → moles A → moles B (ratio) → gramo B.'),
      'why': '${_dec(grams)} ÷ ${_dec(_molar(a), 2)} = ${_dec(grams / _molar(a), 4)} mol\n× $cb/$ca = ${_dec(grams / _molar(a) * cb / ca, 4)} mol ${_chem(b)}\n'
          '× ${_dec(_molar(b), 2)} = ${_dec(v)} g',
    };
  }
  if (left.length < 2) return null;
  final (c1, r1) = left[0];
  final (c2, r2) = left[1];
  final g1 = _in(5, 300) * 1.0, g2 = _in(5, 300) * 1.0;
  final n1 = g1 / _molar(r1) / c1, n2 = g2 / _molar(r2) / c2, limiting = n1 <= n2 ? r1 : r2, runs = min(n1, n2);
  final product = runs * cb * _molar(b), yieldAsk = _rng.nextBool(), actual = product * _in(50, 98) / 100;
  return {
    'q': '$eq. ${_dec(g1)} g ${_l('of', 'ng')} ${_chem(r1)} ${_l('reacts with', 'ay nag-react sa')} ${_dec(g2)} g ${_l('of', 'ng')} ${_chem(r2)}. '
        '${yieldAsk ? '${_l('If', 'Kung')} ${_dec(actual)} g ${_l('of', 'ng')} ${_chem(b)} ${_l('is collected, what is the percent yield?', 'ang nakuha, ano ang percent yield?')}' : '${_l('How many grams of', 'Ilang gramo ng')} ${_chem(b)} ${_l('can form?', 'ang mabubuo?')}'} ($_twoDp)',
    'answer': _dec(yieldAsk ? actual / product * 100 : product),
    'hint': _l('Find the limiting reactant (fewest "reaction runs": moles ÷ coefficient), then go to the product.',
        'Hanapin ang limiting reactant (pinakakaunting "reaction runs": moles ÷ coefficient), tapos papunta sa product.'),
    'why': [
      '${_chem(r1)}: ${_dec(g1)} ÷ ${_dec(_molar(r1), 2)} ÷ $c1 = ${_dec(n1, 4)};  ${_chem(r2)}: ${_dec(g2)} ÷ ${_dec(_molar(r2), 2)} ÷ $c2 = ${_dec(n2, 4)}',
      '${_l('Limiting', 'Limiting')}: ${_chem(limiting)}',
      '${_l('Theoretical', 'Theoretical')} ${_chem(b)} = ${_dec(runs, 4)} × $cb × ${_dec(_molar(b), 2)} = ${_dec(product)} g',
      if (yieldAsk) '${_dec(actual)} ÷ ${_dec(product)} × 100 = ${_dec(actual / product * 100)}%',
    ].join('\n'),
  };
}

// ----- Gas laws -----
Map? _gasLaws(int level) {
  final p1 = _in(50, 300) / 100, v1 = _in(10, 500) / 10, t1c = _in(-20, 100), t1 = t1c + 273.15;
  if (level == 1) {
    switch (_rng.nextInt(3)) {
      case 0:
        final p2 = _in(50, 300) / 100, v2 = p1 * v1 / p2;
        return {
          'q': '${_l('A gas fills', 'Ang gas ay pumupuno ng')} ${_dec(v1, 1)} L ${_l('at', 'sa')} ${_dec(p1)} atm. ${_l('What is its volume at', 'Ano ang volume nito sa')} ${_dec(p2)} atm '
              '${_l('(same temperature)?', '(parehong temperatura)?')} ($_twoDp)',
          'answer': _dec(v2),
          'hint': "Boyle's law: P₁V₁ = P₂V₂",
          'why': '${_dec(p1)} × ${_dec(v1, 1)} ÷ ${_dec(p2)} = ${_dec(v2)} L',
        };
      case 1:
        final t2c = _in(-20, 150), v2 = v1 * (t2c + 273.15) / t1;
        if (t2c == t1c) return null;
        return {
          'q': '${_l('A gas fills', 'Ang gas ay pumupuno ng')} ${_dec(v1, 1)} L ${_l('at', 'sa')} $t1c°C. ${_l('What is its volume at', 'Ano ang volume nito sa')} $t2c°C '
              '${_l('(same pressure)?', '(parehong pressure)?')} ($_twoDp)',
          'answer': _dec(v2),
          'hint': "Charles's law: V₁/T₁ = V₂/T₂, with T in kelvin (°C + 273.15)",
          'why': 'T₁ = ${_dec(t1)} K, T₂ = ${_dec(t2c + 273.15)} K\nV₂ = ${_dec(v1, 1)} × ${_dec(t2c + 273.15)} ÷ ${_dec(t1)} = ${_dec(v2)} L',
        };
      default:
        final t2c = _in(-20, 200), p2 = p1 * (t2c + 273.15) / t1;
        if (t2c == t1c) return null;
        return {
          'q': '${_l('A sealed gas is at', 'Ang nakasarang gas ay nasa')} ${_dec(p1)} atm ${_l('and', 'at')} $t1c°C. ${_l('What is its pressure at', 'Ano ang pressure nito sa')} $t2c°C? ($_twoDp)',
          'answer': _dec(p2),
          'hint': "Gay-Lussac's law: P₁/T₁ = P₂/T₂, with T in kelvin",
          'why': 'P₂ = ${_dec(p1)} × ${_dec(t2c + 273.15)} ÷ ${_dec(t1)} = ${_dec(p2)} atm',
        };
    }
  }
  if (level == 2) {
    final p2 = _in(50, 300) / 100, t2c = _in(-20, 150), v2 = p1 * v1 * (t2c + 273.15) / (t1 * p2);
    return {
      'q': '${_l('A gas fills', 'Ang gas ay pumupuno ng')} ${_dec(v1, 1)} L ${_l('at', 'sa')} ${_dec(p1)} atm ${_l('and', 'at')} $t1c°C. ${_l('What is its volume at', 'Ano ang volume nito sa')} '
          '${_dec(p2)} atm ${_l('and', 'at')} $t2c°C? ($_twoDp)',
      'answer': _dec(v2),
      'hint': 'Combined gas law: P₁V₁/T₁ = P₂V₂/T₂ (T in kelvin)',
      'why': 'V₂ = ${_dec(p1)} × ${_dec(v1, 1)} × ${_dec(t2c + 273.15)} ÷ (${_dec(t1)} × ${_dec(p2)}) = ${_dec(v2)} L',
    };
  }
  const r = 0.08206;
  final n = _in(1, 500) / 100;
  switch (_rng.nextInt(3)) {
    case 0:
      final v = n * r * t1 / p1;
      return {
        'q': '${_l('What volume does', 'Anong volume ang')} ${_dec(n)} mol ${_l('of gas fill at', 'na gas sa')} ${_dec(p1)} atm ${_l('and', 'at')} $t1c°C? (R = 0.08206 L·atm/mol·K, $_twoDp)',
        'answer': _dec(v),
        'hint': 'PV = nRT',
        'why': 'V = nRT/P = ${_dec(n)} × 0.08206 × ${_dec(t1)} ÷ ${_dec(p1)} = ${_dec(v)} L',
      };
    case 1:
      final moles = p1 * v1 / (r * t1);
      return {
        'q': '${_l('How many moles of gas fill', 'Ilang moles ng gas ang pumupuno ng')} ${_dec(v1, 1)} L ${_l('at', 'sa')} ${_dec(p1)} atm ${_l('and', 'at')} $t1c°C? (R = 0.08206 L·atm/mol·K, ${_l('to 3 decimal places', 'hanggang 3 decimal places')})',
        'answer': _dec(moles, 3),
        'hint': 'n = PV / RT',
        'why': 'n = ${_dec(p1)} × ${_dec(v1, 1)} ÷ (0.08206 × ${_dec(t1)}) = ${_dec(moles, 3)} mol',
      };
    default:
      final gas = _pick(const ['O2', 'N2', 'CO2', 'CH4', 'NH3', 'H2']), grams = p1 * v1 / (r * t1) * _molar(gas);
      return {
        'q': '${_l('What mass of', 'Anong mass ng')} ${_chem(gas)} ${_l('fills', 'ang pumupuno ng')} ${_dec(v1, 1)} L ${_l('at', 'sa')} ${_dec(p1)} atm ${_l('and', 'at')} $t1c°C? (R = 0.08206 L·atm/mol·K, $_twoDp)',
        'answer': _dec(grams),
        'hint': _l('n = PV/RT, then grams = n × molar mass.', 'n = PV/RT, tapos gramo = n × molar mass.'),
        'why': 'n = ${_dec(p1)} × ${_dec(v1, 1)} ÷ (0.08206 × ${_dec(t1)}) = ${_dec(p1 * v1 / (r * t1), 4)} mol\n× ${_dec(_molar(gas), 2)} = ${_dec(grams)} g',
      };
  }
}

// ----- Molarity -----
Map? _molarity(int level) {
  final f = _pick(const ['NaCl', 'NaOH', 'KCl', 'C6H12O6', 'CuSO4', 'KNO3', 'CaCl2', 'Na2CO3', 'HCl', 'KMnO4']), mm = _molar(f);
  if (level == 1) {
    final mol = _in(1, 500) / 100, ml = _in(5, 200) * 10, m = mol / (ml / 1000);
    return {
      'q': '${_dec(mol)} mol ${_l('of', 'ng')} ${_chem(f)} ${_l('is dissolved to make', 'ang tinunaw para makagawa ng')} $ml mL ${_l('of solution. What is the molarity?', 'na solution. Ano ang molarity?')} '
          '(${_l('to 3 decimal places', 'hanggang 3 decimal places')})',
      'answer': _dec(m, 3),
      'hint': _l('M = moles ÷ liters (mL ÷ 1000).', 'M = moles ÷ liters (mL ÷ 1000).'),
      'why': '$ml mL = ${_dec(ml / 1000, 3)} L\n${_dec(mol)} ÷ ${_dec(ml / 1000, 3)} = ${_dec(m, 3)} M',
    };
  }
  if (level == 2) {
    final m = _in(1, 300) / 100, ml = _in(5, 200) * 10, grams = m * ml / 1000 * mm;
    return {
      'q': '${_l('How many grams of', 'Ilang gramo ng')} ${_chem(f)} ${_l('are needed to make', 'ang kailangan para makagawa ng')} $ml mL ${_l('of a', 'ng')} ${_dec(m)} M ${_l('solution?', 'na solution?')} ($_twoDp)',
      'answer': _dec(grams),
      'hint': _l('moles = M × L; grams = moles × molar mass.', 'moles = M × L; gramo = moles × molar mass.'),
      'why': '${_dec(m)} × ${_dec(ml / 1000, 3)} = ${_dec(m * ml / 1000, 4)} mol\n× ${_dec(mm, 2)} = ${_dec(grams)} g',
    };
  }
  if (_rng.nextBool()) {
    final m1 = _in(10, 180) / 10, m2 = _in(1, (m1 * 10).floor() - 1) / 10, v2 = _in(5, 100) * 10, v1 = m2 * v2 / m1;
    return {
      'q': '${_l('How many mL of', 'Ilang mL ng')} ${_dec(m1, 1)} M ${_chem(f)} ${_l('are needed to make', 'ang kailangan para makagawa ng')} $v2 mL ${_l('of', 'ng')} ${_dec(m2, 1)} M? ($_twoDp)',
      'answer': _dec(v1),
      'hint': 'M₁V₁ = M₂V₂',
      'why': 'V₁ = ${_dec(m2, 1)} × $v2 ÷ ${_dec(m1, 1)} = ${_dec(v1)} mL',
    };
  }
  final sulfuric = _rng.nextBool(), base = _in(5, 200) / 100, vb = _in(50, 500) / 10, va = _in(50, 500) / 10, ma = base * vb / (va * (sulfuric ? 2 : 1));
  return {
    'q': '${_dec(va, 1)} mL ${_l('of', 'ng')} ${sulfuric ? _chem('H2SO4') : 'HCl'} ${_l('is neutralized by', 'ay na-neutralize ng')} ${_dec(vb, 1)} mL ${_l('of', 'ng')} ${_dec(base)} M NaOH. '
        '${_l('What is the molarity of the acid?', 'Ano ang molarity ng acid?')} (${_l('to 4 decimal places', 'hanggang 4 decimal places')})',
    'answer': _dec(ma, 4),
    'hint': sulfuric ? 'H₂SO₄ + 2NaOH: ${_l('moles acid = moles base ÷ 2', 'moles acid = moles base ÷ 2')}' : 'HCl + NaOH: ${_l('moles acid = moles base', 'moles acid = moles base')}',
    'why': '${_l('moles NaOH', 'moles NaOH')} = ${_dec(base)} × ${_dec(vb / 1000, 4)} = ${_dec(base * vb / 1000, 5)}\n'
        '${sulfuric ? '÷ 2 = ${_dec(base * vb / 2000, 5)} mol acid\n' : ''}M = ${_dec(base * vb / 1000 / (sulfuric ? 2 : 1), 5)} ÷ ${_dec(va / 1000, 4)} = ${_dec(ma, 4)} M',
  };
}

// ----- pH -----
Map? _ph(int level) {
  final mant = _in(10, 99) / 10, exp10 = _in(1, 13), c = mant * pow(10, -exp10);
  final cText = '${_dec(mant, 1)} × 10^(−$exp10)';
  if (level == 1) {
    if (_rng.nextBool()) {
      final ph = -log(c) / ln10;
      return {
        'q': '[H⁺] = $cText M. ${_l('What is the pH?', 'Ano ang pH?')} ($_twoDp)',
        'answer': _dec(ph),
        'hint': 'pH = −log[H⁺]',
        'why': '−log($cText) = ${_dec(ph)}',
      };
    }
    final ph = _in(100, 1300) / 100, h = pow(10, -ph).toDouble();
    return {
      'q': '${_l('A solution has a pH of', 'Ang solution ay may pH na')} ${_dec(ph)}. ${_l('What is [H⁺] in M?', 'Ano ang [H⁺] sa M?')} (${_l('like 3.2 × 10^(−5)', 'gaya ng 3.2 × 10^(−5)')})',
      'answer': _sci(h, 2),
      'hint': '[H⁺] = 10^(−pH)',
      'why': '10^(−${_dec(ph)}) = ${_sci(h, 2)} M',
    };
  }
  if (level == 2) {
    final strongBase = _rng.nextBool(), poh = -log(c) / ln10, ph = 14 - poh;
    return {
      'q': strongBase
          ? '${_l('What is the pH of a', 'Ano ang pH ng')} $cText M NaOH ${_l('solution?', 'na solution?')} ($_twoDp)'
          : '[OH⁻] = $cText M. ${_l('What is the pH?', 'Ano ang pH?')} ($_twoDp)',
      'answer': _dec(ph),
      'hint': 'pOH = −log[OH⁻];  pH = 14 − pOH',
      'why': '${strongBase ? '[OH⁻] = $cText M (NaOH ${_l('fully dissociates', 'buong naghihiwalay')})\n' : ''}pOH = ${_dec(poh)}\npH = 14 − ${_dec(poh)} = ${_dec(ph)}',
    };
  }
  final ka = _in(10, 99) / 10 * pow(10, -_in(3, 7)), conc = _in(1, 100) / 100, h = sqrt(ka * conc), ph = -log(h) / ln10;
  return {
    'q': '${_l('A weak acid has Ka =', 'Ang weak acid ay may Ka =')} ${_sci(ka, 2)}. ${_l('What is the pH of a', 'Ano ang pH ng')} ${_dec(conc)} M ${_l('solution? (use [H⁺] ≈ √(Ka × C))', 'na solution? (gamitin ang [H⁺] ≈ √(Ka × C))')} ($_twoDp)',
    'answer': _dec(ph),
    'hint': '[H⁺] ≈ √(Ka × C);  pH = −log[H⁺]',
    'why': '[H⁺] = √(${_sci(ka, 2)} × ${_dec(conc)}) = ${_sci(h, 3)}\npH = ${_dec(ph)}',
  };
}
