import '../../data/money_repo.dart';
import '../../money/categories.dart';
import '../../money/dates.dart';

/// About three months of made-up Maybank and TNG eWallet rows, from the
/// first of the month two months back to [today]. Same seed every time.
/// Ported from the HTML's sampleData, with whole-sen random amounts.
List<NewTx> sampleMoney(DateTime today) {
  const m = 2147483647;
  var seed = 7;
  int next() => seed = (seed * 16807) % m;

  /// True about [pct]% of the time.
  bool chance(int pct) => next() * 100 < pct * m;

  /// RM[a] to RM[b], in sen.
  int between(int a, int b) => a * 100 + next() * (b - a) * 100 ~/ m;

  int pick(int n) => next() * n ~/ m;

  const out = Direction.moneyOut, inn = Direction.moneyIn;
  const bank = 'Maybank', tng = 'TNG eWallet';
  final rows = <NewTx>[];
  void add(DateTime d, String desc, int sen, Direction dir, String b) =>
      rows.add(NewTx(date: d, description: desc, sen: sen, dir: dir, bank: b));

  const meals = [
    ('GrabFood', 15, 38),
    ('Restoran Ali Maju (mamak)', 8, 19),
    ('ZUS Coffee', 9, 15),
    ('Tealive', 7, 12),
    ('Nasi Kandar Pelita', 12, 24),
    ("McDonald's", 14, 28),
  ];
  const treats = [
    ('Sushi King', 45, 95),
    ('Secret Recipe', 38, 80),
    ('GSC Cinemas', 28, 60),
    ('Chagee Bubble Tea', 14, 22),
  ];

  final end = dayOf(today);
  for (
    var d = DateTime.utc(end.year, end.month - 2);
    !d.isAfter(end);
    d = addDays(d, 1)
  ) {
    final dd = d.day, wd = d.weekday;
    final weekend = wd == DateTime.saturday || wd == DateTime.sunday;
    if (dd == 25) add(d, 'SALARY ABC TECH SDN BHD', 385000, inn, bank);
    if (dd == 1) add(d, 'DUITNOW TRF RENT - EN AZMAN', 70000, out, bank);
    if (dd == 5) add(d, 'TNB ELECTRICITY BILL', between(62, 118), out, bank);
    if (dd == 8) add(d, 'UNIFI FIBRE 100MBPS', 12900, out, bank);
    if (dd == 10) add(d, 'MAXIS POSTPAID', 5800, out, bank);
    if (dd == 3) add(d, 'SPOTIFY PREMIUM', 1690, out, bank);
    if (dd == 15) add(d, 'NETFLIX.COM', 5500, out, bank);
    if (dd == 20) add(d, 'PTPTN LOAN REPAYMENT', 15000, out, bank);
    if (wd == DateTime.monday) {
      add(d, 'TNG EWALLET RELOAD', 10000, out, bank);
      add(d, 'Reload from Maybank', 10000, inn, tng);
    }
    final n = weekend ? 2 + pick(2) : 1 + pick(2);
    for (var i = 0; i < n; i++) {
      final x = meals[pick(meals.length)];
      add(d, x.$1, between(x.$2, x.$3), out, tng);
    }
    if (weekend && chance(55)) {
      final x = treats[pick(treats.length)];
      add(d, x.$1, between(x.$2, x.$3), out, chance(50) ? bank : tng);
    }
    if (wd == DateTime.saturday) {
      add(d, "Lotus's Supermarket", between(60, 160), out, bank);
    }
    if (dd % 9 == 4) add(d, 'PETRONAS SETIA ALAM', 5000, out, tng);
    if (chance(12)) add(d, 'Grab ride', between(11, 26), out, tng);
    if (chance(8)) add(d, 'Shopee Malaysia', between(25, 180), out, bank);
    if (dd == 12 && d.month != end.month) {
      add(d, 'UNIQLO MID VALLEY', between(180, 420), out, bank);
    }
    if (dd == 18 && chance(60)) {
      add(d, 'DUITNOW TRF FROM KAVIN (makan)', between(20, 45), inn, bank);
    }
  }
  return rows;
}
