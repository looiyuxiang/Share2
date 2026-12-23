import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../money/sen.dart';
import '../../money/stall.dart';
import '../common/fields.dart';

/// "Profit tonight, RM129.90": the answer, as big as it gets.
class NightHero extends StatelessWidget {
  const NightHero({super.key, required this.night, this.onTap});
  final NightResult night;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colour = profitColour(context, night.profit);
    final style = TextStyle(
      color: colour,
      fontFamily: 'PlusJakartaSans',
      fontWeight: FontWeight.w800,
    );
    return Semantics(
      button: onTap != null,
      child: Material(
        color: colour.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.tonightIs(night.profit < 0),
                  style: text.titleLarge?.merge(style),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    rm(night.profit.abs()),
                    style: text.displaySmall?.merge(style),
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(height: 4),
                  Working(night.working),
                  const SizedBox(height: 4),
                  Text(S.tapForWorking, style: text.labelMedium),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How a night's profit is worked out, one line for each amount. Costs of
/// RM0.00 are left out.
class NightLines extends StatelessWidget {
  const NightLines({super.key, required this.night});
  final NightResult night;

  @override
  Widget build(BuildContext context) {
    final n = night;
    final text = Theme.of(context).textTheme;
    final line = Theme.of(context).colorScheme.outline;
    Widget row(String label, int sen, {bool bold = false}) => Container(
      width: double.infinity,
      decoration: bold
          ? BoxDecoration(
              border: Border(top: BorderSide(color: line)),
            )
          : null,
      child: LabelValue(label, rm(sen), style: bold ? text.titleMedium : null),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(S.cashSalesLabel, n.cashSales),
        row(S.qrSalesLabel, n.qrIn),
        row(S.salesLabel, n.sales, bold: true),
        const SizedBox(height: 8),
        if (n.fees != 0) row(S.stallFees, n.fees),
        if (n.goodsCost != 0) row(S.goodsCost, n.goodsCost),
        if (n.cashForSupplies != 0) row(S.suppliesCash, n.cashForSupplies),
        if (n.qrOut != 0) row(S.qrOut, n.qrOut),
        for (final c in n.stock) row('${S.stockUsed}: ${c.working}', c.sen),
        row(S.costsLabel, n.costs, bold: true),
        const SizedBox(height: 8),
        row(S.resultIs(untungRugi(n.profit)), n.profit, bold: true),
      ],
    );
  }
}
