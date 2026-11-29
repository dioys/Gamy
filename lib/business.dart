part of 'algebra.dart';

// ----- Accounting and economics (Nov 30): the accounting equation, financial ratios, the income statement,
// inventory costing, partnership profit sharing, elasticity, market equilibrium, macroeconomic measures.
// Money in pesos (_pesos in econ.dart). Every level mixes kinds of problem built from random parts.

int _k(int lo, int hi) => _in(lo, hi) * 1000; // a round amount in thousands

// ----- The accounting equation -----
Map? _acctEquation(int level) {
  final a = _k(50, 9000), l = _k(0, 49) * a ~/ 50000 ~/ 1000 * 1000, e = a - l;
  if (level == 1) {
    final ask = _in(0, 2), names = [_l('assets', 'assets'), _l('liabilities', 'liabilities'), _l("owner's equity", "owner's equity")];
    final known = [for (var i = 0; i < 3; i++) if (i != ask) '${names[i]} ${_l('of', 'na')} ${_pesos([a, l, e][i])}'].join(_l(' and ', ' at '));
    return {
      'q': '${_l('A business has', 'Ang negosyo ay may')} $known. ${_l('Find its', 'Hanapin ang')} ${names[ask]}.',
      'answer': '${[a, l, e][ask]}',
      'hint': 'Assets = Liabilities + Owner\'s Equity',
      'why': '${_pesos(a)} = ${_pesos(l)} + ${_pesos(e)}',
    };
  }
  final invest = _k(0, 500), income = _k(-200, 900), draw = _k(0, 300), end = e + invest + income - draw;
  if (level == 2) {
    return {
      'q': "${_l("Owner's equity was", "Ang owner's equity ay")} ${_pesos(e)} ${_l('at the start of the year. The owner invested', 'sa simula ng taon. Ang may-ari ay nag-invest ng')} ${_pesos(invest)}, "
          '${_l('the business had a net', 'ang negosyo ay may net')} ${income < 0 ? _l('loss', 'loss') : _l('income', 'income')} ${_l('of', 'na')} ${_pesos(income.abs())}, ${_l('and the owner withdrew', 'at ang may-ari ay nag-withdraw ng')} ${_pesos(draw)}. '
          "${_l("Find the ending owner's equity.", "Hanapin ang ending owner's equity.")}",
      'answer': '$end',
      'hint': _l('End = start + investments + net income (− net loss) − withdrawals', 'End = simula + investments + net income (− net loss) − withdrawals'),
      'why': '${_pesos(e)} + ${_pesos(invest)} ${income < 0 ? '−' : '+'} ${_pesos(income.abs())} − ${_pesos(draw)} = ${_pesos(end)}',
    };
  }
  // Working back to the year's net income from the balance sheets.
  final a2 = a + _k(-40, 900), l2 = l + _k(-20, 400), e2 = a2 - l2, ni = e2 - e - invest + draw;
  if (l2 < 0 || a2 <= 0) return null;
  return {
    'q': '${_l('At the start of the year assets were', 'Sa simula ng taon, ang assets ay')} ${_pesos(a)} ${_l('and liabilities', 'at ang liabilities ay')} ${_pesos(l)}. ${_l('At the end, assets were', 'Sa dulo, ang assets ay')} ${_pesos(a2)} ${_l('and liabilities', 'at ang liabilities ay')} ${_pesos(l2)}. '
        '${_l('The owner invested', 'Ang may-ari ay nag-invest ng')} ${_pesos(invest)} ${_l('and withdrew', 'at nag-withdraw ng')} ${_pesos(draw)}. ${_l('Find the net income (− for a net loss).', 'Hanapin ang net income (− kung net loss).')}',
    'answer': '$ni',
    'hint': _l('Net income = change in equity − investments + withdrawals.', 'Net income = pagbabago sa equity − investments + withdrawals.'),
    'why': '${_l('Equity', 'Equity')}: ${_pesos(e)} → ${_pesos(e2)}\n${_pesos(e2)} − ${_pesos(e)} − ${_pesos(invest)} + ${_pesos(draw)} = ${_pesos(ni)}',
  };
}

// ----- Financial ratios -----
Map? _ratios(int level) {
  final ca = _k(50, 5000), cl = _k(20, 3000), inv = ca * _in(10, 60) ~/ 100 ~/ 1000 * 1000;
  if (level == 1) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('Current assets are', 'Ang current assets ay')} ${_pesos(ca)} ${_l('and current liabilities', 'at ang current liabilities ay')} ${_pesos(cl)}. ${_l('Find the current ratio', 'Hanapin ang current ratio')} ($_twoDp).',
        'answer': _dec(ca / cl),
        'hint': _l('Current ratio = current assets ÷ current liabilities.', 'Current ratio = current assets ÷ current liabilities.'),
        'why': '${_money(ca)} ÷ ${_money(cl)} = ${_dec(ca / cl)}',
      };
    }
    final sales = _k(100, 20000), ni = sales * _in(-10, 40) ~/ 100;
    return {
      'q': '${_l('Net sales were', 'Ang net sales ay')} ${_pesos(sales)} ${_l('and net income', 'at ang net income ay')} ${_pesos(ni)}. ${_l('Find the net profit margin, in %', 'Hanapin ang net profit margin, sa %')} ($_twoDp).',
      'answer': _dec(ni / sales * 100),
      'hint': _l('Net profit margin = net income ÷ net sales × 100.', 'Net profit margin = net income ÷ net sales × 100.'),
      'why': '${_money(ni)} ÷ ${_money(sales)} × 100 = ${_dec(ni / sales * 100)}%',
    };
  }
  if (level == 2) {
    switch (_rng.nextInt(3)) {
      case 0:
        final prepaid = _k(0, 50);
        if (inv + prepaid >= ca) return null;
        final quick = (ca - inv - prepaid) / cl;
        return {
          'q': '${_l('Current assets are', 'Ang current assets ay')} ${_pesos(ca)}, ${_l('including inventory of', 'kasama ang inventory na')} ${_pesos(inv)} ${_l('and prepaid expenses of', 'at prepaid expenses na')} ${_pesos(prepaid)}. ${_l('Current liabilities are', 'Ang current liabilities ay')} ${_pesos(cl)}. ${_l('Find the quick (acid-test) ratio', 'Hanapin ang quick (acid-test) ratio')} ($_twoDp).',
          'answer': _dec(quick),
          'hint': _l('Quick ratio = (current assets − inventory − prepaid) ÷ current liabilities.', 'Quick ratio = (current assets − inventory − prepaid) ÷ current liabilities.'),
          'why': '(${_money(ca)} − ${_money(inv)} − ${_money(prepaid)}) ÷ ${_money(cl)} = ${_dec(quick)}',
        };
      case 1:
        final assets = _k(100, 20000), debt = assets * _in(5, 90) ~/ 100;
        return {
          'q': '${_l('Total liabilities are', 'Ang total liabilities ay')} ${_pesos(debt)} ${_l('and total assets', 'at ang total assets ay')} ${_pesos(assets)}. ${_l('Find the debt ratio, in %', 'Hanapin ang debt ratio, sa %')} ($_twoDp).',
          'answer': _dec(debt / assets * 100),
          'hint': _l('Debt ratio = total liabilities ÷ total assets × 100.', 'Debt ratio = total liabilities ÷ total assets × 100.'),
          'why': '${_money(debt)} ÷ ${_money(assets)} × 100 = ${_dec(debt / assets * 100)}%',
        };
      default:
        final begin = _k(100, 8000), end = _k(100, 8000), ni = _k(-200, 3000), avg = (begin + end) / 2;
        return {
          'q': '${_l('Total assets were', 'Ang total assets ay')} ${_pesos(begin)} ${_l('at the start and', 'sa simula at')} ${_pesos(end)} ${_l('at the end of the year. Net income was', 'sa dulo ng taon. Ang net income ay')} ${_pesos(ni)}. ${_l('Find the return on assets, in %', 'Hanapin ang return on assets, sa %')} ($_twoDp).',
          'answer': _dec(ni / avg * 100),
          'hint': _l('ROA = net income ÷ average total assets × 100.', 'ROA = net income ÷ average total assets × 100.'),
          'why': '${_l('Average', 'Average')} = (${_money(begin)} + ${_money(end)}) / 2 = ${_money(avg)}\n${_money(ni)} ÷ ${_money(avg)} × 100 = ${_dec(ni / avg * 100)}%',
        };
    }
  }
  final cogs = _k(100, 20000), begin = _k(10, 3000), end = _k(10, 3000), avg = (begin + end) / 2, turns = cogs / avg, inDays = _rng.nextBool();
  if (_rng.nextBool()) {
    return {
      'q': '${_l('Cost of goods sold was', 'Ang cost of goods sold ay')} ${_pesos(cogs)}. ${_l('Inventory was', 'Ang inventory ay')} ${_pesos(begin)} ${_l('at the start and', 'sa simula at')} ${_pesos(end)} ${_l('at the end. Find the', 'sa dulo. Hanapin ang')} '
          '${inDays ? _l('days in inventory (365-day year)', 'days in inventory (365-araw na taon)') : _l('inventory turnover', 'inventory turnover')} ($_twoDp).',
      'answer': _dec(inDays ? 365 / turns : turns),
      'hint': _l('Turnover = COGS ÷ average inventory; days = 365 ÷ turnover.', 'Turnover = COGS ÷ average inventory; days = 365 ÷ turnover.'),
      'why': '${_l('Average', 'Average')} = ${_money(avg)}\n${_l('Turnover', 'Turnover')} = ${_money(cogs)} ÷ ${_money(avg)} = ${_dec(turns, 4)}${inDays ? '\n365 ÷ ${_dec(turns, 4)} = ${_dec(365 / turns)}' : ''}',
    };
  }
  final credit = _k(100, 20000), arTurns = credit / avg;
  return {
    'q': '${_l('Net credit sales were', 'Ang net credit sales ay')} ${_pesos(credit)}. ${_l('Accounts receivable were', 'Ang accounts receivable ay')} ${_pesos(begin)} ${_l('at the start and', 'sa simula at')} ${_pesos(end)} ${_l('at the end. Find the average collection period, in days (365-day year)', 'sa dulo. Hanapin ang average collection period, sa araw (365-araw na taon)')} ($_twoDp).',
    'answer': _dec(365 / arTurns),
    'hint': _l('Receivable turnover = credit sales ÷ average receivables; days = 365 ÷ turnover.', 'Receivable turnover = credit sales ÷ average receivables; days = 365 ÷ turnover.'),
    'why': '${_l('Turnover', 'Turnover')} = ${_money(credit)} ÷ ${_money(avg)} = ${_dec(arTurns, 4)}\n365 ÷ ${_dec(arTurns, 4)} = ${_dec(365 / arTurns)}',
  };
}

// ----- The income statement -----
Map? _incomeStatement(int level) {
  final sales = _k(200, 20000), cogs = sales * _in(30, 85) ~/ 100 ~/ 1000 * 1000, gp = sales - cogs;
  if (level == 1) {
    return {
      'q': '${_l('Net sales were', 'Ang net sales ay')} ${_pesos(sales)} ${_l('and the cost of goods sold', 'at ang cost of goods sold ay')} ${_pesos(cogs)}. ${_l('Find the gross profit.', 'Hanapin ang gross profit.')}',
      'answer': '$gp',
      'hint': _l('Gross profit = net sales − cost of goods sold.', 'Gross profit = net sales − cost of goods sold.'),
      'why': '${_pesos(sales)} − ${_pesos(cogs)} = ${_pesos(gp)}',
    };
  }
  if (level == 2) {
    if (_rng.nextBool()) {
      final begin = _k(10, 3000), buy = _k(100, 15000), end = _k(10, 3000), c = begin + buy - end;
      if (c <= 0) return null;
      return {
        'q': '${_l('Beginning inventory', 'Beginning inventory')} ${_pesos(begin)}, ${_l('purchases', 'purchases')} ${_pesos(buy)}, ${_l('ending inventory', 'ending inventory')} ${_pesos(end)}. ${_l('Find the cost of goods sold.', 'Hanapin ang cost of goods sold.')}',
        'answer': '$c',
        'hint': 'COGS = ${_l('beginning inventory + purchases − ending inventory', 'beginning inventory + purchases − ending inventory')}',
        'why': '${_pesos(begin)} + ${_pesos(buy)} − ${_pesos(end)} = ${_pesos(c)}',
      };
    }
    final returns = _k(0, 300), discounts = _k(0, 200), gross = sales + returns + discounts;
    return {
      'q': '${_l('Gross sales were', 'Ang gross sales ay')} ${_pesos(gross)}, ${_l('with sales returns of', 'na may sales returns na')} ${_pesos(returns)} ${_l('and sales discounts of', 'at sales discounts na')} ${_pesos(discounts)}. ${_l('Cost of goods sold was', 'Ang cost of goods sold ay')} ${_pesos(cogs)}. ${_l('Find the gross profit.', 'Hanapin ang gross profit.')}',
      'answer': '$gp',
      'hint': _l('Net sales = gross sales − returns − discounts; gross profit = net sales − COGS.', 'Net sales = gross sales − returns − discounts; gross profit = net sales − COGS.'),
      'why': '${_l('Net sales', 'Net sales')} = ${_pesos(gross)} − ${_pesos(returns)} − ${_pesos(discounts)} = ${_pesos(sales)}\n${_pesos(sales)} − ${_pesos(cogs)} = ${_pesos(gp)}',
    };
  }
  final selling = _k(10, 2000), admin = _k(10, 2000), other = _k(-100, 300), tax = _pick(const [20, 25, 30]);
  final before = gp - selling - admin + other, ni = before > 0 ? before * (100 - tax) / 100 : before.toDouble();
  return {
    'q': '${_l('Net sales', 'Net sales')} ${_pesos(sales)}, COGS ${_pesos(cogs)}, ${_l('selling expenses', 'selling expenses')} ${_pesos(selling)}, ${_l('administrative expenses', 'administrative expenses')} ${_pesos(admin)}, '
        '${_l('other', 'other')} ${other < 0 ? _l('expense', 'expense') : _l('income', 'income')} ${_pesos(other.abs())}. ${_l('Income tax is', 'Ang income tax ay')} $tax% ${_l('of a profit (none on a loss). Find the net income (− for a loss)', 'ng kita (wala kung lugi). Hanapin ang net income (− kung lugi)')} ($_centavos).',
    'answer': _dec(ni),
    'hint': _l('Gross profit − operating expenses ± other items = income before tax; then take the tax off.', 'Gross profit − operating expenses ± other items = income before tax; tapos ibawas ang tax.'),
    'why': '${_l('Gross profit', 'Gross profit')} = ${_pesos(gp)}\n${_l('Before tax', 'Bago tax')} = ${_pesos(gp)} − ${_pesos(selling)} − ${_pesos(admin)} ${other < 0 ? '−' : '+'} ${_pesos(other.abs())} = ${_pesos(before)}'
        '${before > 0 ? '\n× ${_dec(1 - tax / 100)} = ${_pesos(ni)}' : ''}',
  };
}

// ----- Inventory costing: FIFO, LIFO, weighted average -----
Map? _inventory(int level) {
  final n = level == 1 ? 2 : 3, units = [for (var i = 0; i < n; i++) _in(1, 50) * 10], costs = <int>[_in(10, 500)];
  for (var i = 1; i < n; i++) {
    costs.add(costs.last + _in(-20, 60));
  }
  if (costs.any((c) => c <= 0)) return null;
  final total = units.reduce((a, b) => a + b), sold = _in(1, total ~/ 10 - 1) * 10, left = total - sold;
  final lots = [for (var i = 0; i < n; i++) '${units[i]} ${_l('units at', 'units sa')} ${_pesos(costs[i])}'].join(', ');
  // Ending inventory: FIFO keeps the newest units, LIFO the oldest.
  double keep(bool newest) {
    var need = left, value = 0.0;
    for (final i in newest ? [for (var j = n - 1; j >= 0; j--) j] : [for (var j = 0; j < n; j++) j]) {
      final take = min(need, units[i]);
      value += take * costs[i];
      need -= take;
    }
    return value;
  }

  final allCost = [for (var i = 0; i < n; i++) units[i] * costs[i]].reduce((a, b) => a + b), avg = allCost / total;
  final method = level == 1 ? 'FIFO' : _pick(const ['FIFO', 'LIFO', 'average']), askCogs = level == 3 && _rng.nextBool();
  final ending = switch (method) { 'FIFO' => keep(true), 'LIFO' => keep(false), _ => left * avg };
  final methodName = method == 'average' ? _l('the weighted average method', 'weighted average method') : method;
  return {
    'q': '${_l('In order, a store bought', 'Sunod-sunod, ang tindahan ay bumili ng')} $lots. ${_l('It sold', 'Nakabenta ito ng')} $sold ${_l('units. Using', 'units. Gamit ang')} $methodName, ${_l('find the', 'hanapin ang')} '
        '${askCogs ? _l('cost of goods sold', 'cost of goods sold') : _l('ending inventory', 'ending inventory')} ($_centavos).',
    'answer': _dec(askCogs ? allCost - ending : ending),
    'hint': switch (method) {
      'FIFO' => _l('FIFO: the first units bought are sold first, so the newest stay.', 'FIFO: ang unang nabili ang unang naibenta, kaya ang pinakabago ang natitira.'),
      'LIFO' => _l('LIFO: the last units bought are sold first, so the oldest stay.', 'LIFO: ang huling nabili ang unang naibenta, kaya ang pinakaluma ang natitira.'),
      _ => _l('Average cost = total cost ÷ total units; value every unit at it.', 'Average cost = kabuuang cost ÷ kabuuang units; gamitin ito sa bawat unit.'),
    },
    'why': '${_l('Total', 'Kabuuan')}: $total ${_l('units', 'units')}, ${_pesos(allCost)}; ${_l('left', 'natira')}: $left\n'
        '${method == 'average' ? '${_l('Average', 'Average')} = ${_dec(avg, 4)}; $left × ${_dec(avg, 4)} = ' : '${_l('Ending inventory', 'Ending inventory')} = '}${_pesos(ending)}'
        '${askCogs ? '\nCOGS = ${_pesos(allCost)} − ${_pesos(ending)} = ${_pesos(allCost - ending)}' : ''}',
  };
}

// ----- Partnership: sharing profit or loss -----
Map? _partnership(int level) {
  final a = _in(1, 9), b = _in(1, 9), profit = _k(-300, 3000);
  if (level == 1) {
    if (profit <= 0) return null;
    final share = profit * a / (a + b);
    return {
      'q': '${_l('Partners A and B share profit', 'Ang partners A at B ay naghahati ng kita')} $a:$b. ${_l('The profit is', 'Ang kita ay')} ${_pesos(profit)}. ${_l("Find A's share", 'Hanapin ang bahagi ni A')} ($_centavos).',
      'answer': _dec(share),
      'hint': _l("A's share = profit × a / (a + b).", 'Bahagi ni A = kita × a / (a + b).'),
      'why': '${_money(profit)} × $a/${a + b} = ${_pesos(share)}',
    };
  }
  final sa = _k(0, 400), sb = _k(0, 400), rest = profit - sa - sb, share = sa + rest * a / (a + b);
  if (level == 2) {
    return {
      'q': '${_l('Partners A and B get salaries of', 'Ang partners A at B ay may sahod na')} ${_pesos(sa)} ${_l('and', 'at')} ${_pesos(sb)}, ${_l('and share the rest', 'at hinahati ang natitira')} $a:$b. ${_l('The', 'Ang')} ${profit < 0 ? _l('loss', 'lugi') : _l('profit', 'kita')} ${_l('is', 'ay')} ${_pesos(profit.abs())}. '
          "${_l("Find A's total share (− if A loses)", 'Hanapin ang kabuuang bahagi ni A (− kung lugi si A)')} ($_centavos).",
      'answer': _dec(share),
      'hint': _l('Give the salaries first, even if that leaves a loss to share; split what is left by the ratio.', 'Ibigay muna ang sahod, kahit mag-iwan ito ng lugi na hahatiin; hatiin ang natira ayon sa ratio.'),
      'why': '${_l('Left to share', 'Natirang hahatiin')} = ${_money(profit)} − ${_money(sa)} − ${_money(sb)} = ${_pesos(rest)}\n${_l('A', 'A')} = ${_money(sa)} + ${_money(rest)} × $a/${a + b} = ${_pesos(share)}',
    };
  }
  // Interest on capital, then salaries, then the ratio.
  final ca = _k(50, 2000), cb = _k(50, 2000), rate = _pick(const [5, 8, 10, 12]);
  final ia = ca * rate / 100, ib = cb * rate / 100, left = profit - ia - ib - sa - sb, total = ia + sa + left * a / (a + b);
  return {
    'q': '${_l('A has', 'Si A ay may')} ${_pesos(ca)} ${_l('of capital and B has', 'na capital at si B ay may')} ${_pesos(cb)}. ${_l('Each gets', 'Bawat isa ay may')} $rate% ${_l('interest on capital; salaries are', 'na interest sa capital; ang sahod ay')} ${_pesos(sa)} ${_l('for A and', 'kay A at')} ${_pesos(sb)} ${_l('for B; the rest is shared', 'kay B; ang natira ay hinahati')} $a:$b. '
        '${_l('The', 'Ang')} ${profit < 0 ? _l('loss', 'lugi') : _l('profit', 'kita')} ${_l('is', 'ay')} ${_pesos(profit.abs())}. ${_l("Find A's total share", 'Hanapin ang kabuuang bahagi ni A')} ($_centavos).',
    'answer': _dec(total),
    'hint': _l('Interest on capital, then salaries, then split what is left (even a negative rest) by the ratio.', 'Interest sa capital, tapos sahod, tapos hatiin ang natira (kahit negative) ayon sa ratio.'),
    'why': '${_l('Interest', 'Interest')}: A ${_pesos(ia)}, B ${_pesos(ib)}\n${_l('Left', 'Natira')} = ${_money(profit)} − ${_money(ia)} − ${_money(ib)} − ${_money(sa)} − ${_money(sb)} = ${_pesos(left)}\n'
        'A = ${_money(ia)} + ${_money(sa)} + ${_money(left)} × $a/${a + b} = ${_pesos(total)}',
  };
}

// ----- Elasticity -----
Map? _elasticity(int level) {
  final p1 = _in(10, 500), p2 = p1 + _nz(-p1 ~/ 2, p1 ~/ 2), q1 = _in(10, 2000), q2 = q1 + _nz(-q1 ~/ 2, q1 ~/ 2);
  if (p1 == p2 || q1 == q2) return null;
  if (level == 1) {
    final pct = (q2 - q1) / q1 * 100, ppct = (p2 - p1) / p1 * 100, e = (pct / ppct).abs();
    return {
      'q': '${_l('When the price changed from', 'Nang magbago ang presyo mula')} ${_pesos(p1)} ${_l('to', 'hanggang')} ${_pesos(p2)}, ${_l('the quantity demanded went from', 'ang quantity demanded ay nagbago mula')} $q1 ${_l('to', 'hanggang')} $q2. '
          '${_l('Find the price elasticity of demand (as a positive number, using the starting values)', 'Hanapin ang price elasticity of demand (bilang positive, gamit ang unang values)')} ($_twoDp).',
      'answer': _dec(e),
      'hint': _l('E = |%ΔQ ÷ %ΔP|, with % change = (new − old) ÷ old × 100.', 'E = |%ΔQ ÷ %ΔP|, kung saan % change = (bago − luma) ÷ luma × 100.'),
      'why': '%ΔQ = ${_dec(pct)}%, %ΔP = ${_dec(ppct)}%\nE = |${_dec(pct)} ÷ ${_dec(ppct)}| = ${_dec(e)}',
    };
  }
  final mq = (q2 - q1) / ((q1 + q2) / 2), mp = (p2 - p1) / ((p1 + p2) / 2), e = (mq / mp).abs();
  if (level == 2) {
    return {
      'q': '${_l('The price moves from', 'Ang presyo ay gumalaw mula')} ${_pesos(p1)} ${_l('to', 'hanggang')} ${_pesos(p2)} ${_l('and the quantity demanded from', 'at ang quantity demanded mula')} $q1 ${_l('to', 'hanggang')} $q2. '
          '${_l('Find the price elasticity by the midpoint (arc) method, as a positive number', 'Hanapin ang price elasticity gamit ang midpoint (arc) method, bilang positive')} ($_twoDp).',
      'answer': _dec(e),
      'hint': _l('E = |(ΔQ ÷ average Q) ÷ (ΔP ÷ average P)|', 'E = |(ΔQ ÷ average Q) ÷ (ΔP ÷ average P)|'),
      'why': 'ΔQ/Q̄ = ${q2 - q1} ÷ ${_dec((q1 + q2) / 2)} = ${_dec(mq, 4)}\nΔP/P̄ = ${p2 - p1} ÷ ${_dec((p1 + p2) / 2)} = ${_dec(mp, 4)}\nE = ${_dec(e)}',
    };
  }
  if (_rng.nextBool()) {
    // Income elasticity: a positive number means a normal good, a negative one an inferior good.
    final i1 = _k(10, 100), i2 = i1 + _nz(-5, 20) * 1000, ie = ((q2 - q1) / ((q1 + q2) / 2)) / ((i2 - i1) / ((i1 + i2) / 2));
    if (i2 <= 0) return null;
    return {
      'q': '${_l('When monthly income changed from', 'Nang ang buwanang kita ay nagbago mula')} ${_pesos(i1)} ${_l('to', 'hanggang')} ${_pesos(i2)}, ${_l('the quantity bought went from', 'ang dami ng binili ay nagbago mula')} $q1 ${_l('to', 'hanggang')} $q2. '
          '${_l('Find the income elasticity by the midpoint method (keep the sign)', 'Hanapin ang income elasticity gamit ang midpoint method (panatilihin ang sign)')} ($_twoDp).',
      'answer': _dec(ie),
      'hint': _l('Eᵢ = (ΔQ ÷ average Q) ÷ (ΔI ÷ average I); > 0 normal good, < 0 inferior good.', 'Eᵢ = (ΔQ ÷ average Q) ÷ (ΔI ÷ average I); > 0 normal good, < 0 inferior good.'),
      'why': 'Eᵢ = ${_dec((q2 - q1) / ((q1 + q2) / 2), 4)} ÷ ${_dec((i2 - i1) / ((i1 + i2) / 2), 4)} = ${_dec(ie)}  →  ${ie > 0 ? _l('normal good', 'normal good') : _l('inferior good', 'inferior good')}',
    };
  }
  // What happens to total revenue.
  final r1 = p1 * q1, r2 = p2 * q2;
  return {
    'q': '${_l('The price moves from', 'Ang presyo ay gumalaw mula')} ${_pesos(p1)} ${_l('to', 'hanggang')} ${_pesos(p2)} ${_l('and the quantity demanded from', 'at ang quantity demanded mula')} $q1 ${_l('to', 'hanggang')} $q2. ${_l('By how much does total revenue change (− for a fall)?', 'Gaano nagbago ang total revenue (− kung bumaba)?')}',
    'answer': '${r2 - r1}',
    'hint': _l('Revenue = price × quantity; elastic demand (E > 1) means a price rise lowers revenue.', 'Revenue = presyo × dami; elastic demand (E > 1) ay nangangahulugang bababa ang revenue kapag tumaas ang presyo.'),
    'why': '${_pesos(r1)} → ${_pesos(r2)}: ${_pesos(r2 - r1)} (E = ${_dec(e)})',
  };
}

// ----- Market equilibrium -----
Map? _equilibrium(int level) {
  // Qd = a − bP and Qs = c + dP, built from a whole-number equilibrium price.
  final b = _in(1, 20), d = _in(1, 20), price = _in(5, 200), qty = _in(50, 5000), a = qty + b * price, c = qty - d * price;
  final demand = 'Qd = $a − ${b == 1 ? '' : b}P', supply = 'Qs = ${c == 0 ? '' : '$c '}${c == 0 ? '' : (d < 0 ? '− ' : '+ ')}${d == 1 ? '' : d}P'.replaceAll('-', '−');
  if (level == 1) {
    final askQ = _rng.nextBool();
    return {
      'q': '$demand ${_l('and', 'at')} $supply. ${_l('Find the equilibrium', 'Hanapin ang equilibrium')} ${askQ ? _l('quantity', 'quantity') : _l('price', 'price')}.',
      'answer': '${askQ ? qty : price}',
      'hint': _l('At equilibrium Qd = Qs: solve for P, then put it back in.', 'Sa equilibrium Qd = Qs: lutasin ang P, tapos ibalik.'),
      'why': '$a − ${b}P = $c + ${d}P  →  ${b + d}P = ${a - c}  →  P = $price\nQ = $a − $b × $price = $qty',
    };
  }
  if (level == 2) {
    // A price ceiling or floor away from equilibrium.
    final ceiling = _rng.nextBool(), fixedP = ceiling ? price - _in(1, price - 1) : price + _in(1, 100), qd = a - b * fixedP, qs = c + d * fixedP;
    if (qd < 0 || qs < 0) return null;
    return {
      'q': '$demand ${_l('and', 'at')} $supply. ${_l('The government sets a price', 'Ang gobyerno ay nagtakda ng price')} ${ceiling ? _l('ceiling', 'ceiling') : _l('floor', 'floor')} ${_l('of', 'na')} ${_pesos(fixedP)}. '
          '${ceiling ? _l('How big is the shortage?', 'Gaano kalaki ang shortage?') : _l('How big is the surplus?', 'Gaano kalaki ang surplus?')}',
      'answer': '${(qd - qs).abs()}',
      'check': 'exact',
      'hint': _l('Put the fixedP price into both: the gap between Qd and Qs.', 'Ilagay ang itinakdang presyo sa dalawa: ang agwat ng Qd at Qs.'),
      'why': 'Qd = $a − $b × $fixedP = $qd; Qs = $c + $d × $fixedP = $qs\n|$qd − $qs| = ${(qd - qs).abs()}',
    };
  }
  // Consumer and producer surplus: the triangles above and below the equilibrium price.
  final choke = a / b, consumer = _rng.nextBool(), floorP = -c / d;
  if (!consumer && floorP < 0) return null;
  final surplus = consumer ? (choke - price) * qty / 2 : (price - floorP) * qty / 2;
  return {
    'q': '$demand ${_l('and', 'at')} $supply. ${_l('Find the', 'Hanapin ang')} ${consumer ? _l('consumer', 'consumer') : _l('producer', 'producer')} ${_l('surplus at equilibrium', 'surplus sa equilibrium')} ($_twoDp).',
    'answer': _dec(surplus),
    'hint': consumer
        ? _l('Consumer surplus = ½ × (highest price buyers pay − equilibrium price) × equilibrium quantity.', 'Consumer surplus = ½ × (pinakamataas na presyo − equilibrium price) × equilibrium quantity.')
        : _l('Producer surplus = ½ × (equilibrium price − lowest price sellers take) × equilibrium quantity.', 'Producer surplus = ½ × (equilibrium price − pinakamababang presyo) × equilibrium quantity.'),
    'why': 'P = $price, Q = $qty\n${consumer ? '${_l('Highest price (Qd = 0)', 'Pinakamataas na presyo (Qd = 0)')} = $a/$b = ${_dec(choke)}' : '${_l('Lowest price (Qs = 0)', 'Pinakamababang presyo (Qs = 0)')} = ${_dec(floorP)}'}\n'
        '½ × ${_dec(consumer ? choke - price : price - floorP)} × $qty = ${_dec(surplus)}',
  };
}

// ----- Macroeconomic measures -----
Map? _macro(int level) {
  final g1 = _in(1000, 30000), g2 = (g1 * _in(90, 115) / 100).round();
  if (level == 1) {
    if (_rng.nextBool()) {
      return {
        'q': '${_l('GDP grew from', 'Ang GDP ay nagbago mula')} ₱$g1 ${_l('billion to', 'bilyon hanggang')} ₱$g2 ${_l('billion. Find the growth rate, in %', 'bilyon. Hanapin ang growth rate, sa %')} ($_twoDp).',
        'answer': _dec((g2 - g1) / g1 * 100),
        'hint': _l('Growth = (new − old) ÷ old × 100.', 'Growth = (bago − luma) ÷ luma × 100.'),
        'why': '($g2 − $g1) ÷ $g1 × 100 = ${_dec((g2 - g1) / g1 * 100)}%',
      };
    }
    final force = _in(100, 5000) * 100, jobless = force * _in(10, 150) ~/ 1000;
    return {
      'q': '${_l('The labor force is', 'Ang labor force ay')} $force ${_l('people and', 'na tao at')} $jobless ${_l('are unemployed. Find the unemployment rate, in %', 'ang walang trabaho. Hanapin ang unemployment rate, sa %')} ($_twoDp).',
      'answer': _dec(jobless / force * 100),
      'hint': _l('Unemployment rate = unemployed ÷ labor force × 100.', 'Unemployment rate = walang trabaho ÷ labor force × 100.'),
      'why': '$jobless ÷ $force × 100 = ${_dec(jobless / force * 100)}%',
    };
  }
  final cpi1 = _in(1000, 2500) / 10, cpi2 = _in(950, 1150) / 1000 * cpi1;
  if (level == 2) {
    final c2 = _r1(cpi2);
    return {
      'q': '${_l('The CPI went from', 'Ang CPI ay nagbago mula')} ${_dec(cpi1, 1)} ${_l('to', 'hanggang')} ${_dec(c2, 1)}. ${_l('Find the inflation rate, in %', 'Hanapin ang inflation rate, sa %')} ($_twoDp).',
      'answer': _dec((c2 - cpi1) / cpi1 * 100),
      'hint': _l('Inflation = (CPI new − CPI old) ÷ CPI old × 100.', 'Inflation = (bagong CPI − lumang CPI) ÷ lumang CPI × 100.'),
      'why': '(${_dec(c2, 1)} − ${_dec(cpi1, 1)}) ÷ ${_dec(cpi1, 1)} × 100 = ${_dec((c2 - cpi1) / cpi1 * 100)}%',
    };
  }
  if (_rng.nextBool()) {
    final deflator = _in(900, 1600) / 10, real = g1 / deflator * 100;
    return {
      'q': '${_l('Nominal GDP is', 'Ang nominal GDP ay')} ₱$g1 ${_l('billion and the GDP deflator is', 'bilyon at ang GDP deflator ay')} ${_dec(deflator, 1)}. ${_l('Find real GDP, in billions', 'Hanapin ang real GDP, sa bilyon')} ($_twoDp).',
      'answer': _dec(real),
      'hint': _l('Real GDP = nominal GDP ÷ deflator × 100.', 'Real GDP = nominal GDP ÷ deflator × 100.'),
      'why': '$g1 ÷ ${_dec(deflator, 1)} × 100 = ${_dec(real)}',
    };
  }
  // Real wage: what a raise is worth after prices rose.
  final w1 = _in(300, 2000) * 10, w2 = (w1 * _in(100, 130) / 100).round(), c2 = _r1(cpi1 * _in(100, 125) / 100), change = (w2 / c2) / (w1 / cpi1) * 100 - 100;
  return {
    'q': '${_l('A daily wage rose from', 'Ang arawang sahod ay tumaas mula')} ${_pesos(w1)} ${_l('to', 'hanggang')} ${_pesos(w2)} ${_l('while the CPI went from', 'habang ang CPI ay nagbago mula')} ${_dec(cpi1, 1)} ${_l('to', 'hanggang')} ${_dec(c2, 1)}. '
        '${_l('By what percent did the real wage change (− for a fall)?', 'Ilang percent nagbago ang real wage (− kung bumaba)?')} ($_twoDp)',
    'answer': _dec(change),
    'hint': _l('Real wage = wage ÷ CPI × 100; compare the two real wages.', 'Real wage = sahod ÷ CPI × 100; ikumpara ang dalawang real wage.'),
    'why': '${_l('Real wage', 'Real wage')}: ${_dec(w1 / cpi1 * 100)} → ${_dec(w2 / c2 * 100)}\n${_l('Change', 'Pagbabago')} = ${_dec(change)}%',
  };
}
