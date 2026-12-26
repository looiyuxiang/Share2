import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../data/stall_repo.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../../money/tng_fee.dart';
import '../common/fields.dart';
import 'stall_book.dart';
import 'stock_sheet.dart';

/// Everything about the stall that tonight doesn't need: one tap away, so the
/// Stall page stays calm.
Future<void> showStallMore(BuildContext context) =>
    showFormSheet<void>(context, (ctx) => _StallMore(outer: context));

class _StallMore extends ConsumerWidget {
  const _StallMore({required this.outer});

  /// The page under the sheet, which opens what is picked.
  final BuildContext outer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(stallBookProvider).value;
    if (book == null) return const SizedBox();
    final toCheck = book.toCheck().length;
    final today = nightDateFor(ref.watch(clockProvider)());
    final tng = book.tngMonth(today.year, today.month);

    void open(String path) {
      Navigator.of(context).pop();
      outer.push(path);
    }

    Widget item(
      IconData icon,
      String title,
      VoidCallback onTap, {
      String? note,
    }) => ListTile(
      minTileHeight: 56,
      leading: Icon(icon),
      title: Text(title),
      subtitle: note == null ? null : Text(note),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpansionTile(
          leading: const Icon(Icons.history),
          title: Text(S.lastNights),
          shape: const Border(),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            if (book.recent.isEmpty) ListTile(title: Text(S.noNightsYet)),
            for (final n in book.recent.take(7))
              AmountTile(
                title: dayLabel(n.date),
                subtitle: _where(book, n),
                amount: profitText(n.profit),
                amountColour: profitColour(context, n.profit),
                onTap: () => open('/stall/night/${nightKey(n.date)}'),
              ),
          ],
        ),
        item(
          Icons.insights,
          S.report,
          () => open('/stall/report'),
          note: S.reportHint,
        ),
        item(
          Icons.qr_code_2,
          S.qrPayments,
          () => open('/stall/qr'),
          note: toCheck > 0 ? S.paymentsToCheck(toCheck) : null,
        ),
        item(
          Icons.percent,
          S.tngTitle,
          () => open('/stall/tng'),
          note: tng.collected > 0
              ? S.tngThisMonth(rm(tng.collected), rm(tngFreeLimitSen))
              : S.tngHint,
        ),
        item(
          Icons.qr_code,
          S.myQr,
          () => open('/stall/myqr'),
          note: S.myQrHint,
        ),
        item(Icons.inventory_2_outlined, S.boughtStock, () {
          Navigator.of(context).pop();
          showStockSheet(outer);
        }, note: S.boughtStockHint),
        if (book.openStalls.isNotEmpty)
          item(Icons.add, S.anotherStall, () => open('/stall/start')),
      ],
    );
  }

  static String _where(StallBook b, NightResult n) {
    if (n.resting) return b.restLabel(n.date);
    return n.stalls
        .map((s) => b.placeName(s.entry.placeId))
        .where((p) => p.isNotEmpty)
        .join(' + ');
  }
}
