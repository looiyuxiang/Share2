import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/bill_repo.dart';
import '../../data/database.dart';
import '../../money/sen.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';
import 'bill_messages.dart';
import 'share_sheet.dart';

/// Opens WhatsApp with [text]; if that fails, copies it instead.
Future<void> sendOnWhatsApp(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(
      whatsAppUri(text),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    opened = false;
  }
  if (!opened) {
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(S.noWhatsApp)));
  }
}

class BillScreen extends ConsumerWidget {
  const BillScreen({super.key, required this.billId});
  final int billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);
    final problem = loadProblem(billsAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final bills = billsAsync.value;
    SavedBillView? b;
    for (final x in bills ?? const <SavedBillView>[]) {
      if (x.bill.id == billId) b = x;
    }
    return Scaffold(
      appBar: AppBar(title: Text(b?.bill.title ?? S.splitTitle)),
      bottomNavigationBar: b == null || b.others.isEmpty
          ? null
          : PinnedBar(
              children: [
                MainButton(
                  label: S.sendToGroup,
                  icon: Icons.groups_outlined,
                  onPressed: () => sendOnWhatsApp(context, groupMessage(b!)),
                ),
              ],
            ),
      body: bills == null
          ? const Center(child: CircularProgressIndicator())
          : b == null
          ? Center(child: Text(S.noBillsMatch))
          : SafeArea(child: _Body(b: b)),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.b});
  final SavedBillView b;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final repo = ref.read(billRepoProvider);
    final n = b.others.length;
    final youPaid = b.payer != null && b.payer!.isMe;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${dayLabel(b.date, year: true)} · ${rm(b.total)} · ${whoPaidText(b)}',
          style: text.bodyLarge,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: n == 0 ? 1 : b.paidBack / n,
            minHeight: 8,
            color: AppColors.gold,
            backgroundColor: Theme.of(context).colorScheme.outline,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${S.paidBack(b.paidBack, n)} · '
          '${b.settled
              ? S.allSettled
              : youPaid
              ? S.stillOwedToYou(rm(b.owing))
              : S.stillOwedTo(rm(b.owing), b.payerName)}',
        ),
        const SizedBox(height: 16),
        for (final p in b.people)
          if (p.isPayer)
            _PayerCard(p: p)
          else
            _PersonCard(b: b, p: p, onPaid: (v) => repo.setPaid(p.id, v)),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: groupMessage(b)));
                messenger.showSnackBar(SnackBar(content: Text(S.copied)));
              },
              icon: const Icon(Icons.copy),
              label: Text(S.copySummary),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () async {
                if (!await askDelete(context, S.deleteBillAsk)) return;
                await repo.delete(b.bill.id);
                if (context.mounted) context.pop();
              },
              icon: const Icon(Icons.delete_outline),
              label: Text(S.deleteBill),
            ),
          ],
        ),
      ],
    );
  }
}

/// Who paid the bill, with their own share and its working.
class _PayerCard extends StatelessWidget {
  const _PayerCard({required this.p});
  final BillPersonRow p;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(p.shownName, style: Theme.of(context).textTheme.titleMedium),
          Text(p.isMe ? S.youPaidTheBill : S.paidTheBill),
          if (p.shareSen > 0) _HowMuch(S.ownShare(rm(p.shareSen)), p),
        ],
      ),
    ),
  );
}

/// The working of a share, one tap away.
class _HowMuch extends StatelessWidget {
  const _HowMuch(this.title, this.p);
  final String title;
  final BillPersonRow p;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: 8),
    title: Text(title),
    children: [ShareLines(SavedBillView.workingOf(p))],
  );
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.b, required this.p, required this.onPaid});
  final SavedBillView b;
  final BillPersonRow p;
  final ValueChanged<bool> onPaid;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelValue(p.shownName, rm(p.shareSen), style: text.titleMedium),
            _HowMuch(p.isMe ? S.whatYouHad : S.whatTheyHad(p.shownName), p),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!p.isMe)
                  OutlinedButton.icon(
                    onPressed: () =>
                        sendOnWhatsApp(context, personMessage(b, p)),
                    icon: const Icon(Icons.send_outlined),
                    label: Text(S.sendTo(p.name)),
                  ),
                FilterChip(
                  label: Text(p.paid ? S.paid : S.markPaid),
                  selected: p.paid,
                  onSelected: onPaid,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
