import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../money/sen.dart';
import '../../money/tng_fee.dart';
import '../common/fields.dart';
import '../common/money_pad.dart';

/// What to fix when the TNG part is more than all the QR money, or null.
String? tngTooMuch(TngAnswer? answer, int qrIn) =>
    answer?.part == TngPart.part && answer!.sen > qrIn
    ? S.tngTooMuch(rm(answer.sen))
    : null;

/// "How much of it was TNG merchant QR?" None, all or part. It can be left
/// open: the night then shows as not marked in the TNG fee counter.
class TngChoice extends StatelessWidget {
  const TngChoice({super.key, required this.value, required this.onChanged});
  final TngAnswer? value;
  final ValueChanged<TngAnswer> onChanged;

  Future<void> _pick(BuildContext context, TngPart part) async {
    if (part != TngPart.part) return onChanged(TngAnswer(part));
    final now = value?.part == TngPart.part ? value!.sen : 0;
    final sen = await askMoney(
      context,
      title: S.tngPartAsk,
      help: S.tngPartHelp,
      typed: now == 0 ? '' : senText(now),
      nextLabel: S.save,
      positive: true,
    );
    if (sen != null) onChanged(TngAnswer(TngPart.part, sen));
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.tngAsk, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        ChoiceWrap<TngPart?>(
          options: [
            (TngPart.none, S.tngNone),
            (TngPart.all, S.tngAll),
            (
              TngPart.part,
              value?.part == TngPart.part
                  ? S.tngPartOf(rm(value!.sen))
                  : S.tngPart,
            ),
          ],
          selected: value?.part,
          onSelected: (p) => _pick(context, p!),
        ),
      ],
    ),
  );
}
