part of 'algebra.dart';

// ----- Trigonometry and analytic geometry (Nov 24). Angles are in degrees unless the problem says radians.

double _rad(num degrees) => degrees * pi / 180;
double _deg(num radians) => radians * 180 / pi;

// "π/3", "5π/6", "−π/4", "2π"
String _piText(Rat r) {
  if (r.isZero) return '0';
  final top = r.n.abs() == 1 ? 'π' : '${r.n.abs()}π';
  return '${r.n < 0 ? '−' : ''}$top${r.d == 1 ? '' : '/${r.d}'}';
}

// The exact values students learn for 0°, 30°, 45°, 60°, 90° and their family.
final _exactValues = [
  (0.0, '0'), (.5, '1/2'), (sqrt1_2, '√2/2'), (sqrt(3) / 2, '√3/2'), (1.0, '1'), (sqrt(3) / 3, '√3/3'), (sqrt(3), '√3'),
  (2.0, '2'), (sqrt2, '√2'), (2 * sqrt(3) / 3, '2√3/3'),
];
String? _exact(double v) {
  for (final (x, s) in _exactValues) {
    if ((v.abs() - x).abs() < 1e-9) return v < -1e-9 ? '−$s' : s;
  }
  return null;
}

double _trig(String fn, double radians) => switch (fn) { 'sin' => sin(radians), 'cos' => cos(radians), _ => tan(radians) };

// All six functions; null where one is undefined (tan 90°, csc 0°…).
double? _six(String fn, double x) {
  final s = sin(x), c = cos(x);
  final (top, bottom) = switch (fn) { 'sin' => (s, 1.0), 'cos' => (c, 1.0), 'tan' => (s, c), 'csc' => (1.0, s), 'sec' => (1.0, c), _ => (c, s) };
  return bottom.abs() < 1e-9 ? null : top / bottom;
}

// n√r / d in lowest terms: "3√2/4", "−√3/2", "5/13", "√21".
String _surd(int n, int r, int d) {
  if (d < 0) {
    n = -n;
    d = -d;
  }
  for (var k = 2; k * k <= r; k++) {
    while (r % (k * k) == 0) {
      r ~/= k * k;
      n *= k;
    }
  }
  if (n == 0) return '0';
  final g = _gcd(n.abs(), d);
  n ~/= g;
  d ~/= g;
  final top = r == 1 ? '${n.abs()}' : '${n.abs() == 1 ? '' : n.abs()}√$r';
  return '${n < 0 ? '−' : ''}$top${d == 1 ? '' : '/$d'}';
}

// ----- Angles and radians -----
// Half the time an exact angle in terms of π (15° steps over two turns), half the time any angle as a decimal.
Map? _radians(int level) {
  if (level < 3 && _rng.nextBool()) {
    final degrees = 15 * _nz(level == 1 ? 1 : -48, 48), r = _r(degrees, 180);
    if (level == 1) {
      return {
        'q': '${_l('Change to radians (in terms of π)', 'Gawing radians (gamit ang π)')}: $degrees°',
        'answer': _piText(r),
        'hint': _l('Multiply by π/180 and simplify the fraction.', 'I-multiply sa π/180 at pasimplehin ang fraction.'),
        'why': '$degrees° × π/180 = ${_piText(r)}',
      };
    }
    return {
      'q': '${_l('Change to degrees', 'Gawing degrees')}: ${_piText(r)}',
      'answer': '$degrees',
      'hint': _l('Multiply by 180/π.', 'I-multiply sa 180/π.'),
      'why': '${_piText(r)} × 180/π = ${_r(degrees).show}°',
    };
  }
  if (level == 1) {
    final degrees = _in(1, 720), v = _rad(degrees);
    return {
      'q': '${_l('Change to radians, to 4 decimal places', 'Gawing radians, hanggang 4 decimal places')}: $degrees°',
      'answer': _dec(v, 4),
      'hint': _l('Multiply by π/180.', 'I-multiply sa π/180.'),
      'why': '$degrees × π/180 = ${_dec(v, 4)}',
    };
  }
  if (level == 2) {
    final radians = _in(10, 628) / 100, v = _deg(radians);
    return {
      'q': '${_l('Change', 'Gawing degrees ang')} ${_dec(radians)} ${_l('radians to degrees, to 2 decimal places', 'radians, hanggang 2 decimal places')}.',
      'answer': _dec(v),
      'hint': _l('Multiply by 180/π.', 'I-multiply sa 180/π.'),
      'why': '${_dec(radians)} × 180/π = ${_dec(v)}°',
    };
  }
  final radius = _in(2, 30), degrees = _in(1, 35) * 10;
  final arc = _rng.nextBool(), v = arc ? radius * _rad(degrees) : radius * radius * _rad(degrees) / 2;
  return {
    'q': arc
        ? '${_l('A circle has radius', 'Ang bilog ay may radius na')} $radius cm. '
            '${_l('Find the length of the arc cut by a central angle of', 'Hanapin ang haba ng arc ng central angle na')} $degrees° '
            '(${_l('to 2 decimal places', 'hanggang 2 decimal places')}).'
        : '${_l('A circle has radius', 'Ang bilog ay may radius na')} $radius cm. '
            '${_l('Find the area of the sector with central angle', 'Hanapin ang area ng sector na may central angle na')} $degrees° '
            '(${_l('to 2 decimal places', 'hanggang 2 decimal places')}).',
    'answer': _dec(v),
    'hint': arc
        ? _l('s = rθ, with θ in radians.', 's = rθ, kung saan ang θ ay nasa radians.')
        : _l('A = ½r²θ, with θ in radians.', 'A = ½r²θ, kung saan ang θ ay nasa radians.'),
    'why': 'θ = $degrees° × π/180 = ${_piText(_r(degrees, 180))} = ${_dec(_rad(degrees), 4)}\n'
        '${arc ? 's = rθ = $radius × ${_dec(_rad(degrees), 4)}' : 'A = ½r²θ = ½ × ${radius * radius} × ${_dec(_rad(degrees), 4)}'} = ${_dec(v)}',
  };
}

// ----- Right triangles -----
Map? _rightTriangle(int level) {
  if (level == 1) {
    final c = _in(5, 30), a = _in(15, 75), opposite = _rng.nextBool();
    final v = c * (opposite ? sin(_rad(a)) : cos(_rad(a)));
    return {
      'q': '${_l('A right triangle has hypotenuse', 'Ang right triangle ay may hypotenuse na')} $c '
          '${_l('and an angle of', 'at anggulong')} $a°. ${_l('Find the side', 'Hanapin ang side na')} '
          '${opposite ? _l('opposite', 'kaharap ng') : _l('next to (adjacent)', 'katabi (adjacent) ng')} '
          '${_l('that angle, to 2 decimal places', 'anggulong iyon, hanggang 2 decimal places')}.',
      'answer': _dec(v),
      'hint': opposite ? 'sin θ = opposite / hypotenuse' : 'cos θ = adjacent / hypotenuse',
      'why': opposite ? 'opposite = $c × sin $a° = $c × ${_dec(sin(_rad(a)), 4)} = ${_dec(v)}'
          : 'adjacent = $c × cos $a° = $c × ${_dec(cos(_rad(a)), 4)} = ${_dec(v)}',
    };
  }
  if (level == 2) {
    final opp = _in(3, 20), adj = _in(3, 20), a = _deg(atan(opp / adj));
    return {
      'q': '${_l('The two legs of a right triangle are', 'Ang dalawang leg ng right triangle ay')} $opp ${_l('and', 'at')} $adj. '
          '${_l('Find the angle opposite the leg', 'Hanapin ang anggulong kaharap ng leg na')} $opp, '
          '${_l('in degrees to 2 decimal places', 'sa degrees hanggang 2 decimal places')}.',
      'answer': _dec(a),
      'hint': 'tan θ = opposite / adjacent, ${_l('so', 'kaya')} θ = tan⁻¹(opposite / adjacent)',
      'why': 'θ = tan⁻¹($opp / $adj) = tan⁻¹(${_dec(opp / adj, 4)}) = ${_dec(a)}°',
    };
  }
  final d = _in(10, 80), a = _in(20, 70), eye = _pick(const [0.0, 1.5, 1.6, 1.7]), h = d * tan(_rad(a)) + eye;
  return {
    'q': '${_l('From a point', 'Mula sa puntong')} $d m ${_l('from the foot of a tower, the angle of elevation of its top is', 'mula sa paanan ng tore, ang angle of elevation ng tuktok nito ay')} $a°'
        '${eye == 0 ? '' : _l(' (measured from eye level, ${_dec(eye, 1)} m above the ground)', ' (sinukat mula sa mata, ${_dec(eye, 1)} m mula sa lupa)')}. '
        '${_l('How tall is the tower, to 2 decimal places?', 'Gaano kataas ang tore, hanggang 2 decimal places?')}',
    'answer': _dec(h),
    'hint': _l('Draw the right triangle: tan θ = height / distance.', 'Iguhit ang right triangle: tan θ = taas / layo.'),
    'why': [
      '${_l('Height above the eye', 'Taas mula sa mata')} = $d × tan $a° = $d × ${_dec(tan(_rad(a)), 4)} = ${_dec(h - eye)}',
      if (eye > 0) '${_l('Add the eye level', 'Idagdag ang taas ng mata')}: ${_dec(h - eye)} + ${_dec(eye, 1)} = ${_dec(h)}',
    ].join('\n'),
  };
}

// ----- Unit circle (exact values), reference angles, coterminal angles -----
const _sixFns = ['sin', 'cos', 'tan', 'csc', 'sec', 'cot'];

Map? _unitCircle(int level) {
  if (level == 1 && _rng.nextInt(3) > 0) {
    final reference = _rng.nextBool();
    if (reference) {
      final d = _in(1, 359);
      if (d % 90 == 0) return null;
      final ref = switch (d) { < 90 => d, < 180 => 180 - d, < 270 => d - 180, _ => 360 - d };
      return {
        'q': '${_l('Find the reference angle of', 'Hanapin ang reference angle ng')} $d°.',
        'answer': '$ref',
        'hint': _l('The reference angle is the angle to the nearest part of the x-axis.', 'Ang reference angle ay ang anggulo papunta sa pinakamalapit na bahagi ng x-axis.'),
        'why': '$d° ${_l('is in Quadrant', 'ay nasa Quadrant')} ${['I', 'II', 'III', 'IV'][d ~/ 90]}: ${switch (d) { < 90 => '$d°', < 180 => '180° − $d°', < 270 => '$d° − 180°', _ => '360° − $d°' }} = $ref°',
      };
    }
    final d = _in(-1080, 1440), co = ((d % 360) + 360) % 360;
    if (d == co) return null;
    return {
      'q': '${_l('Find the angle between 0° and 360° that is coterminal with', 'Hanapin ang anggulo mula 0° hanggang 360° na coterminal sa')} ${_r(d).show}°.',
      'answer': '$co',
      'hint': _l('Add or subtract 360° until the angle is between 0° and 360°.', 'Magdagdag o magbawas ng 360° hanggang nasa pagitan ng 0° at 360°.'),
      'why': '${_r(d).show}° ${d > co ? '−' : '+'} ${(d - co).abs() ~/ 360} × 360° = $co°',
    };
  }
  final fn = _pick(_sixFns);
  final Rat turn; // the angle as a fraction of π
  if (level == 1) {
    turn = _r(_rng.nextBool() ? 30 * _in(0, 11) : 45 * _in(0, 7), 180);
  } else if (level == 2) {
    turn = _r(_rng.nextBool() ? 30 * _nz(-24, 24) : 45 * _nz(-16, 16), 180);
  } else {
    turn = switch (_rng.nextInt(3)) { 0 => _r(_nz(-24, 24), 6), 1 => _r(_nz(-16, 16), 4), _ => _r(_nz(-12, 12), 3) };
  }
  final degrees = (turn.n * 180 / turn.d).round(), x = turn.n * pi / turn.d, raw = _six(fn, x);
  if (raw == null) return null; // undefined there
  final value = _exact(raw);
  if (value == null) return null;
  final shown = level == 3 ? _piText(turn) : '${_r(degrees).show}°', inTurn = ((degrees % 360) + 360) % 360;
  final ref = switch (inTurn) { < 90 => inTurn, < 180 => 180 - inTurn, < 270 => inTurn - 180, _ => 360 - inTurn };
  final quadrant = inTurn % 90 == 0 ? null : inTurn ~/ 90 + 1;
  const flip = {'csc': 'sin', 'sec': 'cos', 'cot': 'tan'};
  return {
    'q': '${_l('Give the exact value', 'Ibigay ang eksaktong value')}: $fn $shown',
    'answer': value,
    'hint': '${_l('Find the reference angle, then use the sign of the quadrant (All Students Take Calculus).', 'Hanapin ang reference angle, tapos gamitin ang sign ng quadrant (All Students Take Calculus).')}'
        '${flip[fn] == null ? '' : ' $fn = 1 / ${flip[fn]}.'}',
    'why': [
      if (inTurn != degrees || level == 3) '$shown = ${_r(degrees).show}°${inTurn != degrees ? ', ${_l('the same place as', 'kapareho ng')} $inTurn°' : ''}',
      quadrant == null
          ? '$inTurn° ${_l('is on an axis', 'ay nasa axis')}.'
          : '${_l('Quadrant', 'Quadrant')} ${['I', 'II', 'III', 'IV'][quadrant - 1]}, ${_l('reference angle', 'reference angle')} $ref°.',
      '$fn $shown = $value',
    ].join('\n'),
  };
}

// ----- Identities: one ratio and the quadrant give all the others -----
// Any sides, not just 3-4-5 triangles: the other side can be a root (cos θ = √21/5).
Map? _identities(int level) {
  final a = _in(1, 24), c = _in(a + 1, 30), b2 = c * c - a * a;
  final quadrant = level == 1 ? 1 : _in(2, 4), sy = quadrant <= 2 ? 1 : -1, sx = quadrant == 1 || quadrant == 4 ? 1 : -1;
  final givenSin = _rng.nextBool(), q = ['I', 'II', 'III', 'IV'][quadrant - 1];
  // The given ratio's side is a; the other is √b2.
  final sinT = givenSin ? _surd(sy * a, 1, c) : _surd(sy, b2, c), cosT = givenSin ? _surd(sx, b2, c) : _surd(sx * a, 1, c);
  final values = {
    'sin θ': sinT,
    'cos θ': cosT,
    'tan θ': givenSin ? _surd(sy * sx * a, b2, b2) : _surd(sy * sx, b2, a),
    'csc θ': givenSin ? _surd(sy * c, 1, a) : _surd(sy * c, b2, b2),
    'sec θ': givenSin ? _surd(sx * c, b2, b2) : _surd(sx * c, 1, a),
    'cot θ': givenSin ? _surd(sx * sy, b2, a) : _surd(sx * sy * a, b2, b2),
    'sin 2θ': _surd(2 * sy * sx * a, b2, c * c),
    'cos 2θ': _surd(givenSin ? b2 - a * a : a * a - b2, 1, c * c),
  };
  final ask = switch (level) {
    1 => givenSin ? 'cos θ' : 'sin θ',
    2 => _pick(const ['tan θ', 'csc θ', 'sec θ', 'cot θ']),
    _ => _pick(const ['sin 2θ', 'cos 2θ']),
  };
  final given = givenSin ? 'sin θ = $sinT' : 'cos θ = $cosT';
  return {
    'q': '${_l('If', 'Kung')} $given ${_l('and θ is in Quadrant', 'at ang θ ay nasa Quadrant')} $q, ${_l('find', 'hanapin ang')} $ask.',
    'answer': values[ask]!,
    'hint': level == 3
        ? 'sin 2θ = 2 sin θ cos θ;  cos 2θ = cos²θ − sin²θ'
        : _l('Use sin²θ + cos²θ = 1, then the sign of the quadrant.', 'Gamitin ang sin²θ + cos²θ = 1, tapos ang sign ng quadrant.'),
    'why': [
      'sin²θ + cos²θ = 1  →  ${givenSin ? 'cos θ = ±√(1 − ($a/$c)²) = ±${_surd(1, b2, c)}' : 'sin θ = ±√(1 − ($a/$c)²) = ±${_surd(1, b2, c)}'}',
      '${_l('In Quadrant', 'Sa Quadrant')} $q: sin θ = $sinT, cos θ = $cosT',
      '$ask = ${values[ask]}',
    ].join('\n'),
  };
}

// ----- Sine law and cosine law -----
Map? _triangleLaws(int level) {
  if (level == 1) {
    final a = _in(20, 100), b = _in(20, 100), side = _in(5, 30);
    if (a + b > 150) return null;
    final v = side * sin(_rad(b)) / sin(_rad(a));
    return {
      'q': '${_l('In triangle ABC', 'Sa triangle ABC')}, A = $a°, B = $b° ${_l('and', 'at')} a = $side. '
          '${_l('Find b, to 2 decimal places', 'Hanapin ang b, hanggang 2 decimal places')}.',
      'answer': _dec(v),
      'hint': _l('Sine law: a / sin A = b / sin B.', 'Sine law: a / sin A = b / sin B.'),
      'why': 'b = a · sin B / sin A = $side × ${_dec(sin(_rad(b)), 4)} / ${_dec(sin(_rad(a)), 4)} = ${_dec(v)}',
    };
  }
  if (level == 2) {
    final b = _in(4, 20), c = _in(4, 20), a = _in(20, 140), v = sqrt(b * b + c * c - 2 * b * c * cos(_rad(a)));
    return {
      'q': '${_l('In triangle ABC', 'Sa triangle ABC')}, b = $b, c = $c ${_l('and', 'at')} A = $a°. '
          '${_l('Find a, to 2 decimal places', 'Hanapin ang a, hanggang 2 decimal places')}.',
      'answer': _dec(v),
      'hint': _l('Cosine law: a² = b² + c² − 2bc cos A.', 'Cosine law: a² = b² + c² − 2bc cos A.'),
      'why': 'a² = ${b * b} + ${c * c} − 2($b)($c) cos $a° = ${_dec(v * v, 4)}\na = ${_dec(v)}',
    };
  }
  final a = _in(3, 20), b = _in(3, 20), c = _in(3, 20);
  if (a + b <= c || a + c <= b || b + c <= a) return null;
  final k = (a * a + b * b - c * c) / (2 * a * b), v = _deg(acos(k));
  return {
    'q': '${_l('A triangle has sides', 'Ang triangle ay may sides na')} a = $a, b = $b ${_l('and', 'at')} c = $c. '
        '${_l('Find angle C, in degrees to 2 decimal places', 'Hanapin ang angle C, sa degrees hanggang 2 decimal places')}.',
    'answer': _dec(v),
    'hint': _l('Cosine law for an angle: cos C = (a² + b² − c²) / 2ab.', 'Cosine law para sa anggulo: cos C = (a² + b² − c²) / 2ab.'),
    'why': 'cos C = (${a * a} + ${b * b} − ${c * c}) / (2 · $a · $b) = ${_dec(k, 4)}\nC = cos⁻¹(${_dec(k, 4)}) = ${_dec(v)}°',
  };
}

// ----- Trigonometric equations, 0° ≤ x < 360° -----
// Built from parts: the function, a multiple angle (sin 2x), an exact value, and how the equation is written
// ("4 sin x − 2 = 0", "2 sin x + 3 = 4", "4 sin x = 2√3"). The value is num·√rad/den.
final _eqValues = {
  'sin': [(0.0, 0, 1, 1), (.5, 1, 1, 2), (-.5, -1, 1, 2), (1.0, 1, 1, 1), (-1.0, -1, 1, 1), (sqrt1_2, 1, 2, 2), (-sqrt1_2, -1, 2, 2), (sqrt(3) / 2, 1, 3, 2), (-sqrt(3) / 2, -1, 3, 2)],
  'tan': [(0.0, 0, 1, 1), (1.0, 1, 1, 1), (-1.0, -1, 1, 1), (sqrt(3), 1, 3, 1), (-sqrt(3), -1, 3, 1), (sqrt(3) / 3, 1, 3, 3), (-sqrt(3) / 3, -1, 3, 3)],
};

// Every angle in one turn (steps of 2.5°, enough for 2x and 3x) where fn(n·x) has the value.
List<double> _anglesWhere(String fn, double value, [int n = 1]) => [
      for (var i = 0; i < 144; i++)
        if (_six(fn, _rad(n * i * 2.5)) case final v? when (v - value).abs() < 1e-9) i * 2.5
    ];

String _deg1(double d) => _dec(d, 1);

Map? _trigEquation(int level) {
  final String equation, step;
  final List<double> angles;
  if (level < 3) {
    final fn = level == 1 ? _pick(const ['sin', 'cos']) : _pick(const ['sin', 'cos', 'tan']);
    final n = level == 1 ? 1 : (fn == 'tan' ? _in(1, 2) : _in(2, 3));
    final (value, top, rad, den) = _pick(_eqValues[fn == 'cos' ? 'sin' : fn]!);
    final m = _in(1, 4), a = den * m, fx = n == 1 ? '$fn x' : '$fn ${n}x';
    if (rad == 1) {
      final b = _in(-9, 9), right = top * m + b;
      equation = _rng.nextBool() ? '${_sum([(_r(a), fx), (_r(b - right), '')])} = 0' : '${_sum([(_r(a), fx), (_r(b), '')])} = ${_r(right).show}';
    } else {
      final k = top * m, root = '${k.abs() == 1 ? '' : k.abs()}√$rad';
      equation = _rng.nextBool() ? '${_term(_r(a), fx)} = ${k < 0 ? '−' : ''}$root' : '${_term(_r(a), fx)} ${k < 0 ? '+' : '−'} $root = 0';
    }
    angles = _anglesWhere(fn, value, n);
    step = '$fx = ${_exact(value)}${n == 1 ? '' : '  (${_l('so', 'kaya')} ${n}x ${_l('goes around', 'umiikot nang')} $n ${_l('times', 'beses')})'}';
  } else {
    // A quadratic in sin x or cos x with roots u and v, sometimes written with the other function squared
    // (sin²x = 1 − cos²x), and multiplied through by m.
    final fn = _pick(const ['sin', 'cos']), other = fn == 'sin' ? 'cos' : 'sin';
    const values = [-1.0, -.5, 0.0, .5, 1.0];
    final u = _pick(values), v = _pick(values);
    if (u == v) return null;
    final k = [4, (-4 * (u + v)).round(), (4 * u * v).round()], g = _gcd(_gcd(k[0], k[1]), k[2]), m = _in(1, 5);
    final a = _r(m * k[0] ~/ g), b = _r(m * k[1] ~/ g), c = _r(m * k[2] ~/ g);
    equation = switch (_rng.nextInt(3)) {
      0 => '${_sum([(a, '$fn² x'), (b, '$fn x'), (c, '')])} = 0',
      1 => '${_sum([(a, '$fn² x'), (b, '$fn x')])} = ${(-c).show}',
      _ => '${_sum([(-a, '$other² x'), (b, '$fn x'), (a + c, '')])} = 0',
    };
    angles = {..._anglesWhere(fn, u), ..._anglesWhere(fn, v)}.toList()..sort();
    step = [
      if (equation.contains('$other²')) '$other² x = 1 − $fn² x  →  ${_sum([(a, '$fn² x'), (b, '$fn x'), (c, '')])} = 0',
      '${_l('It factors like a quadratic', 'Nafa-factor ito tulad ng quadratic')}: $fn x = ${_exact(u)} ${_l('or', 'o')} $fn x = ${_exact(v)}',
    ].join('\n');
  }
  if (angles.isEmpty) return null;
  final answer = angles.map(_deg1).join(', ');
  return {
    'q': '${_l('Solve for 0° ≤ x < 360°. Give every answer in degrees', 'Lutasin para sa 0° ≤ x < 360°. Ibigay ang lahat ng sagot sa degrees')}: $equation',
    'answer': answer,
    'check': 'set',
    'hint': _l('Get the trig function alone, then find every angle in one turn with that value.',
        'Ihiwalay ang trig function, tapos hanapin ang lahat ng anggulo sa isang ikot na may ganoong value.'),
    'why': '$step\nx = ${angles.map((a) => '${_deg1(a)}°').join(', ')}',
  };
}

// ----- Distance and midpoint -----
Map? _distance(int level) {
  final x1 = _in(-9, 9), y1 = _in(-9, 9), x2 = _in(-9, 9), y2 = _in(-9, 9);
  if (x1 == x2 && y1 == y2) return null;
  final p = '(${_r(x1).show}, ${_r(y1).show}) ${_l('and', 'at')} (${_r(x2).show}, ${_r(y2).show})';
  if (level == 1) {
    final s = (x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1), d = sqrt(s), whole = d == d.roundToDouble();
    return {
      'q': '${_l('Find the distance between', 'Hanapin ang layo ng')} $p${whole ? '' : _l(', to 2 decimal places', ', hanggang 2 decimal places')}.',
      'answer': whole ? '${d.round()}' : _dec(d),
      'hint': 'd = √((x₂ − x₁)² + (y₂ − y₁)²)',
      'why': 'd = √((${_r(x2 - x1).show})² + (${_r(y2 - y1).show})²) = √$s${whole ? ' = ${d.round()}' : ' ≈ ${_dec(d)}'}',
    };
  }
  if (level == 2) {
    final mx = _r(x1 + x2, 2), my = _r(y1 + y2, 2);
    return {
      'q': '${_l('Find the midpoint of', 'Hanapin ang midpoint ng')} $p. ${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
      'answer': '(${mx.show}, ${my.show})',
      'check': 'pair',
      'hint': _l('Average the x values and the y values.', 'Kunin ang average ng mga x at ng mga y.'),
      'why': 'M = ((${_r(x1).show} + ${_times(_r(x2))}) / 2, (${_r(y1).show} + ${_times(_r(y2))}) / 2) = (${mx.show}, ${my.show})',
    };
  }
  final a = _in(-6, 6), b = _in(-6, 6), c = _in(-10, 10);
  if (a == 0 && b == 0) return null;
  final top = (a * x1 + b * y1 + c).abs(), d = top / sqrt(a * a + b * b);
  if (top == 0) return null;
  return {
    'q': '${_l('Find the distance from the point', 'Hanapin ang layo ng point na')} (${_r(x1).show}, ${_r(y1).show}) '
        '${_l('to the line', 'sa linyang')} ${_sum([(_r(a), 'x'), (_r(b), 'y'), (_r(c), '')])} = 0, ${_l('to 2 decimal places', 'hanggang 2 decimal places')}.',
    'answer': _dec(d),
    'hint': 'd = |Ax₀ + By₀ + C| / √(A² + B²)',
    'why': 'd = |${_r(a).show}(${_r(x1).show}) + ${_times(_r(b))}(${_r(y1).show}) + ${_times(_r(c))}| / √(${a * a} + ${b * b}) = $top / √${a * a + b * b} = ${_dec(d)}',
  };
}

// ----- Conic sections -----
// "(x − 3)²", "(y + 2)²", "x²"
String _shift(String v, int h) => h == 0 ? '$v²' : '($v ${h > 0 ? '−' : '+'} ${h.abs()})²';

Map? _circle(int level) {
  final h = _in(-9, 9), k = _in(-9, 9);
  if (level == 3) {
    final a = _in(-6, 6), b = _in(-6, 6), r2 = a * a + b * b;
    if (r2 == 0) return null;
    final d = -2 * h, e = -2 * k, f = h * h + k * k - r2;
    return {
      'q': '${_l('A circle has center', 'Ang bilog ay may center na')} (${_r(h).show}, ${_r(k).show}) '
          '${_l('and passes through', 'at dumadaan sa')} (${_r(h + a).show}, ${_r(k + b).show}). '
          '${_l('Write it as', 'Isulat ito bilang')} x² + y² + Dx + Ey + F = 0. ${_l('Answer as (D, E, F)', 'Isagot bilang (D, E, F)')}.',
      'answer': '(${_r(d).show}, ${_r(e).show}, ${_r(f).show})',
      'check': 'pair',
      'hint': _l('r² is the squared distance from the center to the point. Then expand (x − h)² + (y − k)² = r².',
          'Ang r² ay ang squared na layo ng center sa point. Tapos i-expand ang (x − h)² + (y − k)² = r².'),
      'why': [
        'r² = (${_r(a).show})² + (${_r(b).show})² = $r2',
        '${_shift('x', h)} + ${_shift('y', k)} = $r2',
        '${_sum([(_r(1), 'x²'), (_r(1), 'y²'), (_r(d), 'x'), (_r(e), 'y'), (_r(f), '')])} = 0',
      ].join('\n'),
    };
  }
  final r = _in(1, 10), answer = '(${_r(h).show}, ${_r(k).show}, $r)';
  if (level == 1) {
    return {
      'q': '${_l('Find the center and radius of', 'Hanapin ang center at radius ng')} ${_shift('x', h)} + ${_shift('y', k)} = ${r * r}. '
          '${_l('Answer as (h, k, r)', 'Isagot bilang (h, k, r)')}.',
      'answer': answer,
      'check': 'pair',
      'hint': '(x − h)² + (y − k)² = r²',
      'why': 'h = ${_r(h).show}, k = ${_r(k).show}, r = √${r * r} = $r',
    };
  }
  final d = -2 * h, e = -2 * k, f = h * h + k * k - r * r;
  return {
    'q': '${_l('Find the center and radius of', 'Hanapin ang center at radius ng')} '
        '${_sum([(_r(1), 'x²'), (_r(1), 'y²'), (_r(d), 'x'), (_r(e), 'y'), (_r(f), '')])} = 0. '
        '${_l('Answer as (h, k, r)', 'Isagot bilang (h, k, r)')}.',
    'answer': answer,
    'check': 'pair',
    'hint': _l('Complete the square for x and for y.', 'I-complete the square ang x at ang y.'),
    'why': '${_l('Complete the square', 'I-complete the square')}: ${_shift('x', h)} + ${_shift('y', k)} = ${_r(-f).show} + ${h * h} + ${k * k} = ${r * r}\n'
        'h = ${_r(h).show}, k = ${_r(k).show}, r = $r',
  };
}

Map? _parabola(int level) {
  if (level == 1) {
    final a = _nz(-3, 3), h = _in(-6, 6), k = _in(-6, 6);
    return {
      'q': '${_l('Find the vertex of', 'Hanapin ang vertex ng')} y = ${_x2(_r(a), _r(-2 * a * h), _r(a * h * h + k))}. '
          '${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
      'answer': '(${_r(h).show}, ${_r(k).show})',
      'check': 'pair',
      'hint': 'x = −b / 2a, ${_l('then put it in to get y', 'tapos ilagay para makuha ang y')}.',
      'why': 'x = −(${_r(-2 * a * h).show}) / (2 · ${_r(a).show}) = ${_r(h).show}\ny = ${_r(k).show}',
    };
  }
  final p = _nz(-5, 5);
  if (level == 2) {
    // Vertex anywhere: (x − h)² = 4p(y − k) or (y − k)² = 4p(x − h)
    final up = _rng.nextBool(), h = _in(-6, 6), k = _in(-6, 6), pp = _nz(-12, 12);
    String side(String v, int at) => at == 0 ? v : '($v ${at > 0 ? '−' : '+'} ${at.abs()})';
    final eq = up ? '${_shift('x', h)} = ${_term(_r(4 * pp), '')}${side('y', k)}' : '${_shift('y', k)} = ${_term(_r(4 * pp), '')}${side('x', h)}';
    return {
      'q': '${_l('Find the focus of', 'Hanapin ang focus ng')} $eq. ${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
      'answer': up ? '(${_r(h).show}, ${_r(k + pp).show})' : '(${_r(h + pp).show}, ${_r(k).show})',
      'check': 'pair',
      'hint': up
          ? '(x − h)² = 4p(y − k) ${_l('has its vertex at (h, k) and focus at', 'ay may vertex sa (h, k) at focus sa')} (h, k + p).'
          : '(y − k)² = 4p(x − h) ${_l('has its vertex at (h, k) and focus at', 'ay may vertex sa (h, k) at focus sa')} (h + p, k).',
      'why': '${_l('Vertex', 'Vertex')} (${_r(h).show}, ${_r(k).show}); 4p = ${_r(4 * pp).show}  →  p = ${_r(pp).show}\n'
          '${_l('Focus', 'Focus')}: ${up ? '(${_r(h).show}, ${_r(k + pp).show})' : '(${_r(h + pp).show}, ${_r(k).show})'}',
    };
  }
  final h = _in(-6, 6), k = _in(-6, 6);
  return {
    'q': '${_l('Find the focus of', 'Hanapin ang focus ng')} ${_sum([(_r(1), 'y²'), (_r(-2 * k), 'y'), (_r(-4 * p), 'x'), (_r(k * k + 4 * p * h), '')])} = 0. '
        '${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
    'answer': '(${_r(h + p).show}, ${_r(k).show})',
    'check': 'pair',
    'hint': _l('Complete the square in y to get (y − k)² = 4p(x − h). The focus is (h + p, k).',
        'I-complete the square sa y para makuha ang (y − k)² = 4p(x − h). Ang focus ay (h + p, k).'),
    'why': '${_shift('y', k)} = ${_term(_r(4 * p), '')}${_shift('x', h).replaceAll('²', '')}\n'
        'vertex (${_r(h).show}, ${_r(k).show}), p = ${_r(p).show}  →  focus (${_r(h + p).show}, ${_r(k).show})',
  };
}

// a² = b² + c² for an ellipse; c² = a² + b² for a hyperbola.
const _ellipses = [(5, 4, 3), (5, 3, 4), (10, 8, 6), (10, 6, 8), (13, 12, 5), (13, 5, 12), (17, 15, 8), (17, 8, 15)];

Map? _ellipse(int level) {
  if (level < 3) {
    final a = _in(2, 12), b = _in(1, a - 1), wide = _rng.nextBool(), h = _rng.nextBool() ? _in(-6, 6) : 0, k = _rng.nextBool() ? _in(-6, 6) : 0;
    final eq = '${_shift('x', h)}/${(wide ? a : b) * (wide ? a : b)} + ${_shift('y', k)}/${(wide ? b : a) * (wide ? b : a)} = 1';
    final c = _surd(1, a * a - b * b, 1), base = 'c² = a² − b² = ${a * a} − ${b * b} = ${a * a - b * b}  →  c = $c';
    return level == 1
        ? {
            'q': '${_l('Find the distance from the center to each focus (c) of', 'Hanapin ang layo ng center sa bawat focus (c) ng')} $eq.',
            'answer': c,
            'hint': _l('For an ellipse, c² = a² − b² (a² is the bigger number).', 'Sa ellipse, c² = a² − b² (ang a² ang mas malaking numero).'),
            'why': base,
          }
        : {
            'q': '${_l('Find the eccentricity of', 'Hanapin ang eccentricity ng')} $eq.',
            'answer': _surd(1, a * a - b * b, a),
            'hint': 'e = c / a, ${_l('with', 'kung saan')} c² = a² − b².',
            'why': '$base\ne = c / a = ${_surd(1, a * a - b * b, a)}',
          };
  }
  final (a, b, c) = _pick(_ellipses);
  final wide = _rng.nextBool(), h = level == 3 ? _in(-6, 6) : 0, k = level == 3 ? _in(-6, 6) : 0;
  final x = '${_shift('x', h)}/${(wide ? a : b) * (wide ? a : b)}', y = '${_shift('y', k)}/${(wide ? b : a) * (wide ? b : a)}';
  final eq = '$x + $y = 1';
  final base = 'c² = a² − b² = ${a * a} − ${b * b} = ${c * c}  →  c = $c';
  if (level == 1) {
    return {
      'q': '${_l('Find the distance from the center to each focus (c) of', 'Hanapin ang layo ng center sa bawat focus (c) ng')} $eq.',
      'answer': '$c',
      'hint': _l('For an ellipse, c² = a² − b² (a² is the bigger number).', 'Sa ellipse, c² = a² − b² (ang a² ang mas malaking numero).'),
      'why': base,
    };
  }
  if (level == 2) {
    return {
      'q': '${_l('Find the eccentricity of', 'Hanapin ang eccentricity ng')} $eq.',
      'answer': '${_r(c, a)}',
      'hint': 'e = c / a, ${_l('with', 'kung saan')} c² = a² − b².',
      'why': '$base\ne = c / a = $c/$a${_gcd(c, a) > 1 ? ' = ${_r(c, a).show}' : ''}',
    };
  }
  return {
    'q': '${_l('Find the', 'Hanapin ang')} ${wide ? _l('right focus', 'kanang focus') : _l('upper focus', 'itaas na focus')} '
        '${_l('of', 'ng')} $eq. ${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
    'answer': wide ? '(${_r(h + c).show}, ${_r(k).show})' : '(${_r(h).show}, ${_r(k + c).show})',
    'check': 'pair',
    'hint': _l('Find the center (h, k) and c; the foci are c away along the longer axis.',
        'Hanapin ang center (h, k) at c; ang foci ay c ang layo sa mas mahabang axis.'),
    'why': '${_l('Center', 'Center')} (${_r(h).show}, ${_r(k).show}); $base\n'
        '${wide ? '(${_r(h).show} + $c, ${_r(k).show}) = (${_r(h + c).show}, ${_r(k).show})' : '(${_r(h).show}, ${_r(k).show} + $c) = (${_r(h).show}, ${_r(k + c).show})'}',
  };
}

const _hyperbolas = [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (6, 8, 10), (8, 6, 10), (8, 15, 17), (15, 8, 17)];

Map? _hyperbola(int level) {
  if (level < 3) {
    final a = _in(1, 12), b = _in(1, 12), wide = _rng.nextBool(), h = _rng.nextBool() ? _in(-6, 6) : 0, k = _rng.nextBool() ? _in(-6, 6) : 0;
    final first = wide ? '${_shift('x', h)}/${a * a}' : '${_shift('y', k)}/${a * a}';
    final second = wide ? '${_shift('y', k)}/${b * b}' : '${_shift('x', h)}/${b * b}';
    final eq = '$first − $second = 1', c = _surd(1, a * a + b * b, 1);
    if (level == 1) {
      return {
        'q': '${_l('Find the distance from the center to each focus (c) of', 'Hanapin ang layo ng center sa bawat focus (c) ng')} $eq.',
        'answer': c,
        'hint': _l('For a hyperbola, c² = a² + b².', 'Sa hyperbola, c² = a² + b².'),
        'why': 'c² = a² + b² = ${a * a} + ${b * b} = ${a * a + b * b}  →  c = $c',
      };
    }
    final m = wide ? _r(b, a) : _r(a, b);
    return {
      'q': '${_l('Find the positive slope of the asymptotes of', 'Hanapin ang positive na slope ng asymptotes ng')} $eq.',
      'answer': '$m',
      'hint': wide ? 'x²/a² − y²/b² = 1: y − k = ±(b/a)(x − h)' : 'y²/a² − x²/b² = 1: y − k = ±(a/b)(x − h)',
      'why': wide ? 'b / a = $b/$a = ${m.show}' : 'a / b = $a/$b = ${m.show}',
    };
  }
  final (a, b, c) = _pick(_hyperbolas);
  final wide = _rng.nextBool(), h = level == 3 ? _in(-6, 6) : 0, k = level == 3 ? _in(-6, 6) : 0;
  final first = wide ? '${_shift('x', h)}/${a * a}' : '${_shift('y', k)}/${a * a}';
  final second = wide ? '${_shift('y', k)}/${b * b}' : '${_shift('x', h)}/${b * b}';
  final eq = '$first − $second = 1', base = 'c² = a² + b² = ${a * a} + ${b * b} = ${c * c}  →  c = $c';
  if (level == 1) {
    return {
      'q': '${_l('Find the distance from the center to each focus (c) of', 'Hanapin ang layo ng center sa bawat focus (c) ng')} $eq.',
      'answer': '$c',
      'hint': _l('For a hyperbola, c² = a² + b².', 'Sa hyperbola, c² = a² + b².'),
      'why': base,
    };
  }
  if (level == 2) {
    final m = wide ? _r(b, a) : _r(a, b);
    return {
      'q': '${_l('Find the positive slope of the asymptotes of', 'Hanapin ang positive na slope ng asymptotes ng')} $eq.',
      'answer': '$m',
      'hint': wide ? 'x²/a² − y²/b² = 1: y = ±(b/a)x' : 'y²/a² − x²/b² = 1: y = ±(a/b)x',
      'why': wide ? 'b / a = $b/$a = ${m.show}' : 'a / b = $a/$b = ${m.show}',
    };
  }
  return {
    'q': '${_l('Find the', 'Hanapin ang')} ${wide ? _l('right focus', 'kanang focus') : _l('upper focus', 'itaas na focus')} '
        '${_l('of', 'ng')} $eq. ${_l('Answer as (x, y)', 'Isagot bilang (x, y)')}.',
    'answer': wide ? '(${_r(h + c).show}, ${_r(k).show})' : '(${_r(h).show}, ${_r(k + c).show})',
    'check': 'pair',
    'hint': _l('Find the center (h, k) and c; the foci are c away along the axis of the positive term.',
        'Hanapin ang center (h, k) at c; ang foci ay c ang layo sa axis ng positive na term.'),
    'why': '${_l('Center', 'Center')} (${_r(h).show}, ${_r(k).show}); $base',
  };
}
