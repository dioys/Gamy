part of 'algebra.dart';

// ----- Linear algebra (Nov 29): matrix operations, determinants, inverses, eigenvalues. Matrices are written
// row by row, "[[1, −2], [3, 4]]", and a matrix answer is checked number by number in that order (the pair check).

typedef _M = List<List<int>>;

_M _randM(int rows, int cols, [int big = 9]) => [for (var i = 0; i < rows; i++) [for (var j = 0; j < cols; j++) _in(-big, big)]];
String _row(List<Object> r) => '[${r.map((v) => v is Rat ? v.show : '$v'.replaceFirst('-', '−')).join(', ')}]';
String _mat(List<List<Object>> m) => '[${m.map(_row).join(', ')}]';
_M _mul(_M a, _M b) => [
      for (var i = 0; i < a.length; i++)
        [for (var j = 0; j < b[0].length; j++) [for (var k = 0; k < b.length; k++) a[i][k] * b[k][j]].reduce((x, y) => x + y)]
    ];
int _det2(_M m) => m[0][0] * m[1][1] - m[0][1] * m[1][0];
int _det3(_M m) =>
    m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) -
    m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
    m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]);
// The cofactor of entry (i, j) of a 3×3: the sign times the 2×2 left when its row and column are crossed out.
int _cofactor(_M m, int i, int j) {
  final minor = [for (var r = 0; r < 3; r++) if (r != i) [for (var c = 0; c < 3; c++) if (c != j) m[r][c]]];
  return ((i + j).isEven ? 1 : -1) * _det2(minor);
}

String get _rowsNote => _l('(write it row by row, like [[1, 2], [3, 4]])', '(isulat nang row by row, gaya ng [[1, 2], [3, 4]])');

// ----- Matrix operations -----
Map? _matrices(int level) {
  if (level == 1) {
    final rows = _in(2, 3), cols = _in(2, 3), a = _randM(rows, cols), b = _randM(rows, cols);
    switch (_rng.nextInt(3)) {
      case 0:
      case 1:
        final plus = _rng.nextBool(), out = [for (var i = 0; i < rows; i++) [for (var j = 0; j < cols; j++) plus ? a[i][j] + b[i][j] : a[i][j] - b[i][j]]];
        return {
          'q': 'A = ${_mat(a)}, B = ${_mat(b)}. ${_l('Find', 'Hanapin ang')} A ${plus ? '+' : '−'} B. $_rowsNote',
          'answer': _mat(out),
          'check': 'pair',
          'hint': _l('Add or subtract the entries in the same place.', 'I-add o i-subtract ang mga entry na nasa parehong puwesto.'),
          'why': 'A ${plus ? '+' : '−'} B = ${_mat(out)}',
        };
      default:
        final k = _nz(-6, 6), j = _nz(-6, 6), out = [for (var i = 0; i < rows; i++) [for (var c = 0; c < cols; c++) k * a[i][c] + j * b[i][c]]];
        final how = _sum([(_r(k), 'A'), (_r(j), 'B')]);
        return {
          'q': 'A = ${_mat(a)}, B = ${_mat(b)}. ${_l('Find', 'Hanapin ang')} $how. $_rowsNote',
          'answer': _mat(out),
          'check': 'pair',
          'hint': _l('Multiply every entry by the number in front, then add the matrices.', 'I-multiply ang bawat entry sa numero sa harap, tapos i-add ang mga matrix.'),
          'why': '$how = ${_mat(out)}',
        };
    }
  }
  if (level == 2) {
    final n = _in(2, 3), m = _in(2, 3), a = _randM(n, m, 6), b = _randM(m, _in(2, 3), 6), out = _mul(a, b);
    return {
      'q': 'A = ${_mat(a)}, B = ${_mat(b)}. ${_l('Find', 'Hanapin ang')} AB. $_rowsNote',
      'answer': _mat(out),
      'check': 'pair',
      'hint': _l('Entry (i, j) of AB is row i of A times column j of B: multiply in pairs and add.', 'Ang entry (i, j) ng AB ay row i ng A times column j ng B: i-multiply nang pares at i-add.'),
      'why': [
        for (var i = 0; i < out.length; i++)
          for (var j = 0; j < out[0].length; j++)
            '(${i + 1}, ${j + 1}): ${[for (var k = 0; k < m; k++) '${_times(_r(a[i][k]))}·${_times(_r(b[k][j]))}'].join(' + ')} = ${_r(out[i][j]).show}',
        'AB = ${_mat(out)}',
      ].join('\n'),
    };
  }
  final a = _randM(3, 3, 6), b = _rng.nextBool() ? a : _randM(3, 3, 6), same = identical(a, b), out = _mul(a, b);
  final i = _in(0, 2), j = _in(0, 2);
  if (_rng.nextBool()) {
    return {
      'q': '${same ? 'A = ${_mat(a)}. ${_l('Find', 'Hanapin ang')} A².' : 'A = ${_mat(a)}, B = ${_mat(b)}. ${_l('Find', 'Hanapin ang')} AB.'} $_rowsNote',
      'answer': _mat(out),
      'check': 'pair',
      'hint': _l('Row times column for each of the 9 entries.', 'Row times column para sa bawat isa sa 9 na entry.'),
      'why': '${same ? 'A²' : 'AB'} = ${_mat(out)}',
    };
  }
  return {
    'q': 'A = ${_mat(a)}, B = ${_mat(b)}. ${_l('What is the entry in row', 'Ano ang entry sa row')} ${i + 1}, ${_l('column', 'column')} ${j + 1} ${_l('of', 'ng')} AB?',
    'answer': '${out[i][j]}',
    'hint': _l('Only row i of A and column j of B are needed.', 'Row i ng A at column j ng B lang ang kailangan.'),
    'why': '${[for (var k = 0; k < 3; k++) '${_times(_r(a[i][k]))}·${_times(_r(b[k][j]))}'].join(' + ')} = ${_r(out[i][j]).show}',
  };
}

// ----- Determinants -----
Map? _determinants(int level) {
  final det = _l('Find the determinant of', 'Hanapin ang determinant ng');
  if (level == 1) {
    final m = _randM(2, 2, 12), d = _det2(m);
    return {
      'q': '$det ${_mat(m)}.',
      'answer': '$d',
      'hint': 'det [[a, b], [c, d]] = ad − bc',
      'why': '${_times(_r(m[0][0]))}·${_times(_r(m[1][1]))} − ${_times(_r(m[0][1]))}·${_times(_r(m[1][0]))} = ${_r(d).show}',
    };
  }
  if (level == 2) {
    final m = _randM(3, 3, 7), d = _det3(m);
    return {
      'q': '$det ${_mat(m)}.',
      'answer': '$d',
      'hint': _l('Expand along the first row: a(ei − fh) − b(di − fg) + c(dh − eg).', 'I-expand sa unang row: a(ei − fh) − b(di − fg) + c(dh − eg).'),
      'why': '${[for (var j = 0; j < 3; j++) '${j == 0 ? '' : j == 1 ? '− ' : '+ '}${_times(_r(m[0][j]))}(${_r(_cofactor(m, 0, j) * (j == 1 ? -1 : 1)).show})'].join(' ')} = ${_r(d).show}',
    };
  }
  // Which x makes the matrix singular (determinant 0)?
  final ask = _l('For what value of x is the determinant 0?', 'Sa anong halaga ng x magiging 0 ang determinant?');
  if (_rng.nextBool()) {
    final a = _nz(-9, 9), b = _nz(-9, 9), c = _nz(-9, 9), x = _r(a * b, c);
    return {
      'q': 'M = [[x, ${_r(a).show}], [${_r(b).show}, ${_r(c).show}]]. $ask',
      'answer': '$x',
      'hint': _l('Write the determinant with x in it, set it to 0 and solve.', 'Isulat ang determinant na may x, gawing 0 at lutasin.'),
      'why': '${_times(_r(c))}x − ${_times(_r(a))}·${_times(_r(b))} = 0  →  x = ${x.show}',
    };
  }
  final m = _randM(3, 3, 6), i = _in(0, 2), j = _in(0, 2), co = _cofactor(m, i, j);
  if (co == 0) return null;
  m[i][j] = 0;
  final rest = _det3(m), x = _r(-rest, co); // det = co·x + rest
  final shown = [for (var r = 0; r < 3; r++) [for (var c = 0; c < 3; c++) r == i && c == j ? 'x' : _r(m[r][c]).show]];
  return {
    'q': 'M = [${shown.map((r) => '[${r.join(', ')}]').join(', ')}]. $ask',
    'answer': '$x',
    'hint': _l('Expand along the row with x: the determinant is (cofactor)·x + (the rest).', 'I-expand sa row na may x: ang determinant ay (cofactor)·x + (ang natitira).'),
    'why': 'det M = ${_sum([(_r(co), 'x'), (_r(rest), '')])} = 0  →  x = ${x.show}',
  };
}

// ----- Inverses -----
Map? _matInverse(int level) {
  final find = _l('Find the inverse of', 'Hanapin ang inverse ng');
  if (level < 3) {
    // Easy: determinant ±1, so the inverse has whole numbers. Medium: any nonzero determinant (fractions).
    final a = _nz(-9, 9), b = _in(-9, 9), c = _in(-9, 9);
    int d;
    if (level == 1) {
      final s = _pick(const [1, -1]);
      if ((b * c + s) % a != 0) return null;
      d = (b * c + s) ~/ a;
    } else {
      d = _in(-9, 9);
    }
    final m = [[a, b], [c, d]], det = _det2(m);
    if (det == 0 || (level == 2 && det.abs() == 1)) return null;
    final inv = [for (final r in [[d, -b], [-c, a]]) [for (final v in r) _r(v, det)]];
    return {
      'q': '$find ${_mat(m)}. $_rowsNote',
      'answer': _mat(inv),
      'check': 'pair',
      'hint': _l('Swap a and d, change the signs of b and c, then divide by the determinant.', 'Pagpalitin ang a at d, palitan ang sign ng b at c, tapos i-divide sa determinant.'),
      'why': 'det = ${_r(det).show}\n(1/${_r(det).show}) × ${_mat([[d, -b], [-c, a]])} = ${_mat(inv)}',
    };
  }
  final m = _randM(3, 3, 5), det = _det3(m), i = _in(0, 2), j = _in(0, 2);
  if (det == 0) return null;
  final v = _r(_cofactor(m, j, i), det); // inverse = adjugate / det; the adjugate is the cofactors turned over
  return {
    'q': 'A = ${_mat(m)}. ${_l('What is the entry in row', 'Ano ang entry sa row')} ${i + 1}, ${_l('column', 'column')} ${j + 1} ${_l('of', 'ng')} A⁻¹?',
    'answer': '$v',
    'hint': _l('A⁻¹ = adj(A) / det(A); entry (i, j) of adj(A) is the cofactor of entry (j, i).', 'A⁻¹ = adj(A) / det(A); ang entry (i, j) ng adj(A) ay ang cofactor ng entry (j, i).'),
    'why': 'det A = ${_r(det).show}\nC${j + 1}${i + 1} = ${_r(_cofactor(m, j, i)).show}\n${_r(_cofactor(m, j, i)).show} / ${_r(det).show} = ${v.show}',
  };
}

// ----- Eigenvalues -----
Map? _eigen(int level) {
  final ask = _l('Find the eigenvalues of', 'Hanapin ang eigenvalues ng');
  final note = _l('(give all of them)', '(ibigay lahat)');
  final charPoly = _l('Solve det(A − λI) = 0.', 'Lutasin ang det(A − λI) = 0.');
  if (level == 1) {
    // A triangular matrix: the eigenvalues are on the diagonal.
    final n = _in(2, 3), upper = _rng.nextBool();
    final m = [for (var i = 0; i < n; i++) [for (var j = 0; j < n; j++) (upper ? j < i : j > i) ? 0 : _in(-9, 9)]];
    final diag = [for (var i = 0; i < n; i++) m[i][i]];
    return {
      'q': '$ask ${_mat(m)}. $note',
      'answer': diag.join(', '),
      'check': 'set',
      'hint': _l('For a triangular matrix, the eigenvalues are the numbers on the diagonal.', 'Sa triangular matrix, ang eigenvalues ay ang mga numero sa diagonal.'),
      'why': '${_l('Triangular, so read the diagonal', 'Triangular, kaya basahin ang diagonal')}: ${diag.map((v) => _r(v).show).join(', ')}',
    };
  }
  if (level == 2) {
    // A = P·D·P⁻¹ with det P = 1, so A has whole numbers and eigenvalues p and q.
    final b = _in(-3, 3), c = _in(-3, 3), p = _in(-9, 9), q = _in(-9, 9);
    final a = _mul(_mul([[1, b], [c, 1 + b * c]], [[p, 0], [0, q]]), [[1 + b * c, -b], [-c, 1]]);
    if (a[0][1] == 0 && a[1][0] == 0) return null; // diagonal: too easy for Medium
    final tr = a[0][0] + a[1][1], det = _det2(a);
    return {
      'q': '$ask ${_mat(a)}. $note',
      'answer': '$p, $q',
      'check': 'set',
      'hint': '$charPoly ${_l('For 2×2: λ² − (trace)λ + det = 0.', 'Para sa 2×2: λ² − (trace)λ + det = 0.')}',
      'why': '${_l('trace', 'trace')} = ${_r(tr).show}, det = ${_r(det).show}\n${_sum([(_r(1), 'λ²'), (_r(-tr), 'λ'), (_r(det), '')])} = 0  →  λ = ${_r(p).show}, ${_r(q).show}',
    };
  }
  if (_rng.nextBool()) {
    final m = _randM(2, 2), tr = m[0][0] + m[1][1], det = _det2(m), disc = tr * tr - 4 * det;
    final root = sqrt(disc.toDouble());
    if (disc <= 0 || root == root.roundToDouble()) return null; // whole-number roots belong to Medium
    final l1 = (tr - root) / 2, l2 = (tr + root) / 2;
    return {
      'q': '$ask ${_mat(m)}. $note ($_twoDp)',
      'answer': '${_dec(l1)}, ${_dec(l2)}',
      'check': 'set',
      'hint': '$charPoly ${_l('Use the quadratic formula on λ² − (trace)λ + det = 0.', 'Gamitin ang quadratic formula sa λ² − (trace)λ + det = 0.')}',
      'why': '${_sum([(_r(1), 'λ²'), (_r(-tr), 'λ'), (_r(det), '')])} = 0\nλ = (${_r(tr).show} ± √$disc) / 2 = ${_dec(l1)}, ${_dec(l2)}',
    };
  }
  // A 3×3 with a 2×2 block: the eigenvalues are the block's two and the corner number.
  final b = _in(-3, 3), c = _in(-3, 3), p = _in(-9, 9), q = _in(-9, 9), e = _in(-9, 9);
  final a = _mul(_mul([[1, b], [c, 1 + b * c]], [[p, 0], [0, q]]), [[1 + b * c, -b], [-c, 1]]);
  final top = _rng.nextBool(), k = _in(-9, 9);
  final m = top
      ? [[a[0][0], a[0][1], k], [a[1][0], a[1][1], _in(-9, 9)], [0, 0, e]]
      : [[e, k, _in(-9, 9)], [0, a[0][0], a[0][1]], [0, a[1][0], a[1][1]]];
  return {
    'q': '$ask ${_mat(m)}. $note',
    'answer': '$p, $q, $e',
    'check': 'set',
    'hint': _l('Expand det(A − λI) along the row or column with two zeros.', 'I-expand ang det(A − λI) sa row o column na may dalawang zero.'),
    'why': '(${_sum([(_r(e), ''), (_r(-1), 'λ')])}) × (${_sum([(_r(1), 'λ²'), (_r(-(p + q)), 'λ'), (_r(p * q), '')])}) = 0  →  λ = ${_r(e).show}, ${_r(p).show}, ${_r(q).show}',
  };
}
