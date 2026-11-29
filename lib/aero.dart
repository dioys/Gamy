part of 'algebra.dart';

// ----- Aviation, aeration (water treatment) and aerospace math (Nov 29). Every level mixes several kinds of
// problem built from random parts (the no-repeat rule). Constants a problem needs are given in its words.

String get _twoDp => _l('to 2 decimal places', 'hanggang 2 decimal places');
String get _oneDp => _l('to 1 decimal place', 'hanggang 1 decimal place');

// ----- Aviation (flight math) -----
Map? _aviation(int level) {
  final kind = _rng.nextInt(3);
  if (level == 1) {
    switch (kind) {
      case 0:
        final gs = _in(60, 480), minutes = _in(10, 240), nm = gs * minutes / 60;
        return _rng.nextBool()
            ? {
                'q': '${_l('An airplane flies at a groundspeed of', 'Ang eroplano ay lumilipad sa groundspeed na')} $gs ${_l('knots for', 'knots sa loob ng')} $minutes '
                    '${_l('minutes. How far does it go, in nautical miles?', 'minuto. Gaano kalayo ang narating, sa nautical miles?')} ($_oneDp)',
                'answer': _dec(nm, 1),
                'hint': _l('Distance = speed × time (in hours).', 'Layo = bilis × oras (sa hours).'),
                'why': '$gs × $minutes/60 = ${_dec(nm, 1)} NM',
              }
            : {
                'q': '${_l('How many minutes does it take to fly', 'Ilang minuto ang paglipad ng')} ${_dec(nm, 1)} NM ${_l('at a groundspeed of', 'sa groundspeed na')} $gs ${_l('knots?', 'knots?')} ($_oneDp)',
                'answer': _dec(minutes, 1),
                'hint': _l('Time = distance ÷ speed, × 60 for minutes.', 'Oras = layo ÷ bilis, × 60 para sa minuto.'),
                'why': '${_dec(nm, 1)} ÷ $gs × 60 = ${_dec(minutes, 1)} min',
              };
      case 1:
        final burn = _in(6, 60), fuel = _in(20, 300), hours = fuel / burn;
        return _rng.nextBool()
            ? {
                'q': '${_l('An engine burns', 'Ang makina ay gumagamit ng')} $burn ${_l('gallons per hour. How many gallons are used in', 'gallons bawat oras. Ilang gallons ang magagamit sa')} ${_dec(hours, 1)} '
                    '${_l('hours?', 'oras?')} ($_oneDp)',
                'answer': _dec(burn * double.parse(_dec(hours, 1)), 1),
                'hint': _l('Fuel = burn rate × time.', 'Fuel = burn rate × oras.'),
                'why': '$burn × ${_dec(hours, 1)} = ${_dec(burn * double.parse(_dec(hours, 1)), 1)} gal',
              }
            : {
                'q': '${_l('With', 'Sa')} $fuel ${_l('gallons of usable fuel and a burn of', 'gallons na magagamit na fuel at burn na')} $burn ${_l('gallons per hour, what is the endurance in hours?', 'gallons bawat oras, ano ang endurance sa oras?')} ($_twoDp)',
                'answer': _dec(hours),
                'hint': _l('Endurance = fuel ÷ burn rate.', 'Endurance = fuel ÷ burn rate.'),
                'why': '$fuel ÷ $burn = ${_dec(hours)} hr',
              };
      default:
        final (String from, String to, double k) = _pick([('knots', 'km/h', 1.852), ('nautical miles', 'statute miles', 1.15078), ('feet', 'meters', .3048), ('nautical miles', 'kilometers', 1.852), ('meters', 'feet', 1 / .3048)]);
        final v = _in(5, 5000) * 1.0;
        return {
          'q': '${_l('Convert', 'I-convert ang')} ${_dec(v)} $from ${_l('to', 'sa')} $to ($_twoDp).',
          'answer': _dec(v * k),
          'hint': '1 ${from.replaceFirst(RegExp(r's$'), '')} = ${_dec(k, 5)} $to',
          'why': '${_dec(v)} × ${_dec(k, 5)} = ${_dec(v * k)} $to',
        };
    }
  }
  if (level == 2) {
    switch (kind) {
      case 0:
        final wind = _in(5, 40), angle = _in(5, 85), head = wind * cos(_rad(angle)), cross = wind * sin(_rad(angle)), askCross = _rng.nextBool();
        return {
          'q': '${_l('The wind is', 'Ang hangin ay')} $wind ${_l('knots,', 'knots,')} $angle° ${_l('off the runway heading. What is the', 'mula sa runway heading. Ano ang')} '
              '${askCross ? _l('crosswind', 'crosswind') : _l('headwind', 'headwind')} ${_l('component in knots?', 'component sa knots?')} ($_oneDp)',
          'answer': _dec(askCross ? cross : head, 1),
          'hint': askCross ? _l('Crosswind = wind × sin(angle).', 'Crosswind = hangin × sin(angle).') : _l('Headwind = wind × cos(angle).', 'Headwind = hangin × cos(angle).'),
          'why': askCross ? '$wind × sin $angle° = ${_dec(cross, 1)} kt' : '$wind × cos $angle° = ${_dec(head, 1)} kt',
        };
      case 1:
        final tas = _in(80, 450), wind = _in(5, 60), headwind = _rng.nextBool(), gs = headwind ? tas - wind : tas + wind, nm = _in(30, 600), minutes = nm / gs * 60;
        return {
          'q': '${_l('True airspeed is', 'Ang true airspeed ay')} $tas ${_l('knots with a', 'knots na may')} $wind-${_l('knot', 'knot na')} ${headwind ? _l('headwind', 'headwind') : _l('tailwind', 'tailwind')}. '
              '${_l('How many minutes to fly', 'Ilang minuto para lumipad ng')} $nm NM? ($_oneDp)',
          'answer': _dec(minutes, 1),
          'hint': _l('Groundspeed = TAS − headwind (or + tailwind); time = distance ÷ groundspeed.', 'Groundspeed = TAS − headwind (o + tailwind); oras = layo ÷ groundspeed.'),
          'why': 'GS = $tas ${headwind ? '−' : '+'} $wind = $gs kt\n$nm ÷ $gs × 60 = ${_dec(minutes, 1)} min',
        };
      default:
        final ias = _in(80, 250), alt = _in(1, 25) * 1000, tas = ias * (1 + .02 * alt / 1000);
        return {
          'q': '${_l('Using the rule of thumb (TAS rises 2% per 1,000 ft), what is the true airspeed for', 'Gamit ang rule of thumb (tumataas ang TAS ng 2% bawat 1,000 ft), ano ang true airspeed para sa')} '
              '$ias ${_l('knots indicated at', 'knots indicated sa')} $alt ft? ($_oneDp)',
          'answer': _dec(tas, 1),
          'hint': 'TAS ≈ IAS × (1 + 0.02 × altitude/1000)',
          'why': '$ias × (1 + 0.02 × ${alt ~/ 1000}) = ${_dec(tas, 1)} kt',
        };
    }
  }
  switch (kind) {
    case 0:
      final tas = _in(90, 450), wind = _in(10, 60), angle = _in(10, 170), wca = _deg(asin(wind * sin(_rad(angle)) / tas));
      final gs = tas * cos(_rad(wca)) - wind * cos(_rad(angle)), askGs = _rng.nextBool();
      return {
        'q': '${_l('TAS is', 'Ang TAS ay')} $tas kt. ${_l('The wind is', 'Ang hangin ay')} $wind kt, ${_l('blowing from', 'galing sa')} $angle° ${_l('to the right of the course. What is the', 'sa kanan ng course. Ano ang')} '
            '${askGs ? _l('groundspeed in knots', 'groundspeed sa knots') : _l('wind correction angle in degrees', 'wind correction angle sa degrees')}? ($_oneDp)',
        'answer': _dec(askGs ? gs : wca, 1),
        'hint': 'WCA = sin⁻¹(wind × sin(angle) ÷ TAS);  GS = TAS × cos(WCA) − wind × cos(angle)',
        'why': 'WCA = sin⁻¹($wind × sin $angle° ÷ $tas) = ${_dec(wca, 1)}°${askGs ? '\nGS = $tas × cos ${_dec(wca, 1)}° − $wind × cos $angle° = ${_dec(gs, 1)} kt' : ''}',
      };
    case 1:
      final elevation = _in(0, 80) * 100, setting = _in(2880, 3050) / 100, pa = elevation + (29.92 - setting) * 1000;
      final oat = _in(-5, 40), isa = 15 - 2 * pa / 1000, da = pa + 120 * (oat - isa), askDa = _rng.nextBool();
      return {
        'q': '${_l('Field elevation is', 'Ang field elevation ay')} $elevation ft ${_l('and the altimeter setting is', 'at ang altimeter setting ay')} ${_dec(setting)} inHg'
            '${askDa ? '${_l('; the temperature is', '; ang temperatura ay')} $oat°C. ${_l('Estimate the density altitude in feet', 'Tantiyahin ang density altitude sa feet')}' : '. ${_l('What is the pressure altitude in feet', 'Ano ang pressure altitude sa feet')}'}'
            ' (${_l('to the nearest foot', 'pinakamalapit na foot')}).',
        'answer': _dec(askDa ? da : pa, 0),
        'hint': 'PA = elevation + (29.92 − setting) × 1000${askDa ? ';  ISA = 15 − 2 × PA/1000;  DA ≈ PA + 120 × (OAT − ISA)' : ''}',
        'why': 'PA = $elevation + (29.92 − ${_dec(setting)}) × 1000 = ${_dec(pa, 0)} ft'
            '${askDa ? '\nISA = 15 − 2 × ${_dec(pa / 1000, 3)} = ${_dec(isa)}°C\nDA = ${_dec(pa, 0)} + 120 × ($oat − ${_dec(isa)}) = ${_dec(da, 0)} ft' : ''}',
      };
    default:
      final lose = _in(10, 120) * 100, rate = _in(4, 20) * 100, gs = _in(90, 300), nm = lose / rate * gs / 60;
      return {
        'q': '${_l('You must descend', 'Kailangan mong bumaba ng')} $lose ft ${_l('at', 'sa')} $rate ${_l('feet per minute with a groundspeed of', 'feet bawat minuto na may groundspeed na')} $gs kt. '
            '${_l('How many NM before the destination should you start down?', 'Ilang NM bago ang destinasyon ka dapat magsimulang bumaba?')} ($_oneDp)',
        'answer': _dec(nm, 1),
        'hint': _l('Minutes to descend = height ÷ rate; distance = groundspeed × minutes ÷ 60.', 'Minuto pababa = taas ÷ rate; layo = groundspeed × minuto ÷ 60.'),
        'why': '$lose ÷ $rate = ${_dec(lose / rate)} min\n$gs × ${_dec(lose / rate)} ÷ 60 = ${_dec(nm, 1)} NM',
      };
  }
}

// ----- Aeration (water and wastewater treatment) -----
Map? _aeration(int level) {
  final kind = _rng.nextBool();
  if (level == 1) {
    if (kind) {
      final l = _in(5, 60), w = _in(3, 20), d = _in(2, 6), v = l * w * d, flow = _in(50, 2000) * 10, hours = v / flow * 24;
      return {
        'q': '${_l('An aeration tank is', 'Ang aeration tank ay')} $l m × $w m × $d m. ${_l('The flow is', 'Ang daloy ay')} $flow m³/day. '
            '${_l('What is the detention time in hours?', 'Ano ang detention time sa oras?')} ($_twoDp)',
        'answer': _dec(hours),
        'hint': _l('Volume = L × W × D; detention time = volume ÷ flow (× 24 for hours).', 'Volume = L × W × D; detention time = volume ÷ daloy (× 24 para sa oras).'),
        'why': 'V = $l × $w × $d = $v m³\n$v ÷ $flow × 24 = ${_dec(hours)} hr',
      };
    }
    final sat = _in(70, 140) / 10, now = _in(5, 65) / 10;
    if (now >= sat) return null;
    final pct = now / sat * 100, askPct = _rng.nextBool();
    return {
      'q': '${_l('Water can hold', 'Ang tubig ay kayang maglaman ng')} ${_dec(sat, 1)} mg/L ${_l('of dissolved oxygen at saturation and now has', 'na dissolved oxygen sa saturation at ngayon ay may')} ${_dec(now, 1)} mg/L. '
          '${askPct ? _l('What percent saturation is that?', 'Ilang percent saturation iyon?') : _l('What is the oxygen deficit in mg/L?', 'Ano ang oxygen deficit sa mg/L?')} ($_twoDp)',
      'answer': _dec(askPct ? pct : sat - now),
      'hint': askPct ? _l('% saturation = DO ÷ saturation DO × 100.', '% saturation = DO ÷ saturation DO × 100.') : _l('Deficit = saturation DO − actual DO.', 'Deficit = saturation DO − aktuwal na DO.'),
      'why': askPct ? '${_dec(now, 1)} ÷ ${_dec(sat, 1)} × 100 = ${_dec(pct)}%' : '${_dec(sat, 1)} − ${_dec(now, 1)} = ${_dec(sat - now)} mg/L',
    };
  }
  if (level == 2) {
    if (kind) {
      final o2 = _in(50, 3000), eff = _in(5, 35), air = o2 / (.232 * 1.2 * eff / 100);
      return {
        'q': '${_l('A plant needs', 'Ang planta ay nangangailangan ng')} $o2 kg ${_l('of oxygen per day. Air is 23.2% oxygen by mass and weighs 1.2 kg/m³, and the diffusers transfer', 'na oxygen bawat araw. Ang hangin ay 23.2% oxygen sa mass at may bigat na 1.2 kg/m³, at ang diffusers ay naglilipat ng')} '
            '$eff% ${_l('of it. How many m³ of air are needed per day?', 'nito. Ilang m³ ng hangin ang kailangan bawat araw?')} (${_l('to the nearest whole number', 'buong numero')})',
        'answer': _dec(air, 0),
        'hint': _l('Air = O₂ needed ÷ (0.232 × 1.2 × efficiency).', 'Hangin = O₂ na kailangan ÷ (0.232 × 1.2 × efficiency).'),
        'why': '$o2 ÷ (0.232 × 1.2 × ${_dec(eff / 100)}) = ${_dec(air, 0)} m³/day',
      };
    }
    final kla = _in(20, 200) / 10, cs = _in(80, 110) / 10, c = _in(0, 40) / 10, otr = kla * (cs - c);
    return {
      'q': '${_l('An aerator has', 'Ang aerator ay may')} KLa = ${_dec(kla, 1)} /hr. ${_l('The saturation DO is', 'Ang saturation DO ay')} ${_dec(cs, 1)} mg/L ${_l('and the tank has', 'at ang tank ay may')} ${_dec(c, 1)} mg/L. '
          '${_l('What is the oxygen transfer rate in mg/L per hour?', 'Ano ang oxygen transfer rate sa mg/L bawat oras?')} ($_twoDp)',
      'answer': _dec(otr),
      'hint': 'OTR = KLa × (Cs − C)',
      'why': '${_dec(kla, 1)} × (${_dec(cs, 1)} − ${_dec(c, 1)}) = ${_dec(otr)} mg/L/hr',
    };
  }
  if (kind) {
    final flow = _in(100, 5000) * 10, bod = _in(100, 400), mlvss = _in(15, 40) * 100, volume = _in(200, 5000);
    final load = flow * bod / 1000, mass = mlvss * volume / 1000, fm = load / mass, askFm = _rng.nextBool();
    return {
      'q': '${_l('Flow is', 'Ang daloy ay')} $flow m³/day ${_l('with a BOD of', 'na may BOD na')} $bod mg/L. '
          '${askFm ? '${_l('The aeration tank holds', 'Ang aeration tank ay may')} $volume m³ ${_l('at an MLVSS of', 'na may MLVSS na')} $mlvss mg/L. ${_l('What is the F/M ratio (per day)?', 'Ano ang F/M ratio (bawat araw)?')} (${_l('to 3 decimal places', 'hanggang 3 decimal places')})' : '${_l('What is the BOD load in kg/day?', 'Ano ang BOD load sa kg/day?')} ($_oneDp)'}',
      'answer': askFm ? _dec(fm, 3) : _dec(load, 1),
      'hint': _l('Load (kg/day) = flow (m³/day) × BOD (mg/L) ÷ 1000; F/M = load ÷ (MLVSS × volume ÷ 1000).', 'Load (kg/day) = daloy (m³/day) × BOD (mg/L) ÷ 1000; F/M = load ÷ (MLVSS × volume ÷ 1000).'),
      'why': 'BOD load = $flow × $bod ÷ 1000 = ${_dec(load, 1)} kg/day'
          '${askFm ? '\nMLVSS = $mlvss × $volume ÷ 1000 = ${_dec(mass, 1)} kg\nF/M = ${_dec(load, 1)} ÷ ${_dec(mass, 1)} = ${_dec(fm, 3)}' : ''}',
    };
  }
  final sotr = _in(10, 200), alpha = _in(40, 90) / 100, beta = .95, cs = _in(70, 95) / 10, c = _in(10, 30) / 10, t = _in(10, 32);
  final aotr = sotr * alpha * (beta * cs - c) / 9.09 * pow(1.024, t - 20);
  return {
    'q': '${_l('An aerator is rated at', 'Ang aerator ay may rating na')} $sotr kg O₂/hr ${_l('in clean water at 20°C (Cs = 9.09 mg/L). In the field: α =', 'sa malinis na tubig sa 20°C (Cs = 9.09 mg/L). Sa field: α =')} ${_dec(alpha)}, β = 0.95, '
        'Cs = ${_dec(cs, 1)} mg/L, C = ${_dec(c, 1)} mg/L, T = $t°C, θ = 1.024. ${_l('What is the actual transfer rate in kg O₂/hr?', 'Ano ang aktuwal na transfer rate sa kg O₂/hr?')} ($_twoDp)',
    'answer': _dec(aotr),
    'hint': 'AOTR = SOTR × α × (βCs − C) ÷ 9.09 × θ^(T − 20)',
    'why': '$sotr × ${_dec(alpha)} × (0.95 × ${_dec(cs, 1)} − ${_dec(c, 1)}) ÷ 9.09 × 1.024^${t - 20} = ${_dec(aotr)} kg/hr',
  };
}

// ----- Aerospace (aerodynamics) -----
Map? _aerospace(int level) {
  final kind = _rng.nextInt(3);
  if (level == 1) {
    final v = _in(20, 120), s = _in(10, 120), cl = _in(2, 16) / 10, q = .5 * 1.225 * v * v;
    switch (kind) {
      case 0:
        return {
          'q': '${_l('Air density is 1.225 kg/m³. Find the dynamic pressure at', 'Ang air density ay 1.225 kg/m³. Hanapin ang dynamic pressure sa')} $v m/s, ${_l('in Pa', 'sa Pa')} ($_oneDp).',
          'answer': _dec(q, 1),
          'hint': 'q = ½ρv²',
          'why': '0.5 × 1.225 × $v² = ${_dec(q, 1)} Pa',
        };
      case 1:
        final lift = q * s * cl;
        return {
          'q': '${_l('A wing of', 'Ang pakpak na may')} $s m² ${_l('flies at', 'ay lumilipad sa')} $v m/s ${_l('with a lift coefficient of', 'na may lift coefficient na')} ${_dec(cl, 1)} (ρ = 1.225 kg/m³). '
              '${_l('Find the lift in newtons', 'Hanapin ang lift sa newtons')} (${_l('to the nearest whole number', 'buong numero')}).',
          'answer': _dec(lift, 0),
          'hint': 'L = ½ρv²SC_L',
          'why': '0.5 × 1.225 × $v² × $s × ${_dec(cl, 1)} = ${_dec(lift, 0)} N',
        };
      default:
        final cd = _in(2, 60) / 1000, drag = q * s * cd;
        return {
          'q': '${_l('A body with reference area', 'Ang bagay na may reference area na')} $s m² ${_l('moves at', 'ay gumagalaw sa')} $v m/s ${_l('with a drag coefficient of', 'na may drag coefficient na')} ${_dec(cd, 3)} (ρ = 1.225 kg/m³). '
              '${_l('Find the drag in newtons', 'Hanapin ang drag sa newtons')} ($_oneDp).',
          'answer': _dec(drag, 1),
          'hint': 'D = ½ρv²SC_D',
          'why': '0.5 × 1.225 × $v² × $s × ${_dec(cd, 3)} = ${_dec(drag, 1)} N',
        };
    }
  }
  if (level == 2) {
    switch (kind) {
      case 0:
        final v1 = _in(10, 80), v2 = v1 + _in(5, 60), dp = .5 * 1.225 * (v2 * v2 - v1 * v1);
        return {
          'q': '${_l('Air (ρ = 1.225 kg/m³) speeds up from', 'Ang hangin (ρ = 1.225 kg/m³) ay bumilis mula')} $v1 ${_l('to', 'hanggang')} $v2 m/s ${_l('over a wing. By how many Pa does the pressure drop (Bernoulli)?', 'sa ibabaw ng pakpak. Ilang Pa ang ibinaba ng pressure (Bernoulli)?')} ($_oneDp)',
          'answer': _dec(dp, 1),
          'hint': 'ΔP = ½ρ(v₂² − v₁²)',
          'why': '0.5 × 1.225 × ($v2² − $v1²) = ${_dec(dp, 1)} Pa',
        };
      case 1:
        final a1 = _in(20, 200) / 100, a2 = _in(5, 100) / 100, v1 = _in(5, 60), v2 = a1 * v1 / a2;
        if (a2 >= a1) return null;
        return {
          'q': '${_l('Air flows at', 'Ang hangin ay dumadaloy sa')} $v1 m/s ${_l('through a duct of', 'sa duct na may')} ${_dec(a1)} m² ${_l('into a section of', 'papunta sa bahaging may')} ${_dec(a2)} m². '
              '${_l('What is the new speed in m/s (continuity)?', 'Ano ang bagong bilis sa m/s (continuity)?')} ($_twoDp)',
          'answer': _dec(v2),
          'hint': 'A₁v₁ = A₂v₂',
          'why': '${_dec(a1)} × $v1 ÷ ${_dec(a2)} = ${_dec(v2)} m/s',
        };
      default:
        final ld = _in(50, 250) / 10, h = _in(5, 120) * 100, dist = h * ld / 1000;
        return {
          'q': '${_l('A glider with a lift-to-drag ratio of', 'Ang glider na may lift-to-drag ratio na')} ${_dec(ld, 1)} ${_l('starts at', 'ay nagsimula sa')} $h m. '
              '${_l('How many km can it glide in still air?', 'Ilang km ito makaka-glide sa walang hangin?')} ($_twoDp)',
          'answer': _dec(dist),
          'hint': _l('Glide distance = height × L/D.', 'Layo ng glide = taas × L/D.'),
          'why': '$h × ${_dec(ld, 1)} = ${_dec(h * ld, 0)} m = ${_dec(dist)} km',
        };
    }
  }
  switch (kind) {
    case 0:
      final mass = _in(5, 800) * 10, s = _in(10, 120), cl = _in(8, 18) / 10, weight = mass * 9.81, v = sqrt(2 * weight / (1.225 * s * cl));
      return {
        'q': '${_l('An airplane of', 'Ang eroplanong may')} $mass kg ${_l('has', 'ay may')} $s m² ${_l('of wing and a maximum lift coefficient of', 'na pakpak at maximum lift coefficient na')} ${_dec(cl, 1)}. '
            '${_l('What is its stall speed in m/s? (ρ = 1.225 kg/m³, g = 9.81 m/s²)', 'Ano ang stall speed nito sa m/s? (ρ = 1.225 kg/m³, g = 9.81 m/s²)')} ($_twoDp)',
        'answer': _dec(v),
        'hint': _l('At stall, lift = weight: v = √(2W ÷ (ρSC_L)).', 'Sa stall, lift = weight: v = √(2W ÷ (ρSC_L)).'),
        'why': 'W = $mass × 9.81 = ${_dec(weight, 1)} N\nv = √(2 × ${_dec(weight, 1)} ÷ (1.225 × $s × ${_dec(cl, 1)})) = ${_dec(v)} m/s',
      };
    case 1:
      final flow = _in(10, 300), vin = _in(0, 250), vout = vin + _in(100, 900), thrust = flow * (vout - vin);
      return {
        'q': '${_l('An engine moves', 'Ang makina ay nagpapadaan ng')} $flow kg/s ${_l('of air, taking it in at', 'na hangin, papasok sa')} $vin m/s ${_l('and pushing it out at', 'at palabas sa')} $vout m/s. '
            '${_l('What is the thrust in newtons?', 'Ano ang thrust sa newtons?')}',
        'answer': '$thrust',
        'hint': _l('Thrust = mass flow × (exit speed − intake speed).', 'Thrust = mass flow × (bilis palabas − bilis papasok).'),
        'why': '$flow × ($vout − $vin) = $thrust N',
      };
    default:
      final km = _in(0, 110) / 10, t = 15 - 6.5 * km, a = sqrt(1.4 * 287 * (t + 273.15)), v = _in(50, 700), mach = v / a;
      return {
        'q': '${_l('In the standard atmosphere, temperature falls 6.5°C per km from 15°C at sea level. An aircraft flies at', 'Sa standard atmosphere, bumababa ang temperatura ng 6.5°C bawat km mula 15°C sa sea level. Ang eroplano ay lumilipad sa')} '
            '$v m/s ${_l('at', 'sa')} ${_dec(km, 1)} km. ${_l('What is its Mach number? (a = √(1.4 × 287 × T), T in kelvin)', 'Ano ang Mach number nito? (a = √(1.4 × 287 × T), T sa kelvin)')} '
            '(${_l('to 3 decimal places', 'hanggang 3 decimal places')})',
        'answer': _dec(mach, 3),
        'hint': 'T = 15 − 6.5h (°C);  a = √(1.4 × 287 × (T + 273.15));  M = v ÷ a',
        'why': 'T = 15 − 6.5 × ${_dec(km, 1)} = ${_dec(t, 2)}°C\na = √(1.4 × 287 × ${_dec(t + 273.15, 2)}) = ${_dec(a, 2)} m/s\nM = $v ÷ ${_dec(a, 2)} = ${_dec(mach, 3)}',
      };
  }
}
