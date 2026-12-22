import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/bill_repo.dart';
import '../../data/database.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import 'bill_messages.dart';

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
    final payerName = b.payerName;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${dayLabel(b.date, year: true)} · ${rm(b.total)} · ${S.namePaid(payerName)}',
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
          '${b.settled ? S.allSettled : S.stillOwedTo(rm(b.owing), payerName)}',
        ),
        const SizedBox(height: 16),
        for (final p in b.people)
          if (p.isPayer)
            Card(
              child: ListTile(
                title: Text(p.shownName, style: text.titleMedium),
                subtitle: Text(
                  p.shareSen > 0
                      ? '${S.paidTheBill} · ${S.ownShare(rm(p.shareSen))}'
                      : S.paidTheBill,
                ),
              ),
            )
          else
            _PersonCard(b: b, p: p, onPaid: (v) => repo.setPaid(p.id, v)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => sendOnWhatsApp(context, groupMessage(b)),
              icon: const Icon(Icons.groups_outlined),
              label: Text(S.sendToGroup),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: groupMessage(b)));
                messenger.showSnackBar(SnackBar(content: Text(S.copied)));
              },
              icon: const Icon(Icons.copy),
              label: Text(S.copySummary),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Center(
          child: TextButton.icon(
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  content: Text(S.deleteBillAsk),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(S.cancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(S.delete),
                    ),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;
              await repo.delete(b.bill.id);
              if (context.mounted) context.pop();
            },
            icon: const Icon(Icons.delete_outline),
            label: Text(S.deleteBill),
          ),
        ),
      ],
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.b, required this.p, required this.onPaid});
  final SavedBillView b;
  final BillPersonRow p;
  final ValueChanged<bool> onPaid;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lines = SavedBillView.workingOf(p);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabelValue(p.shownName, rm(p.shareSen), style: text.titleMedium),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(S.whatTheyHad(p.shownName)),
              children: [
                for (final l in lines)
                  SizedBox(
                    width: double.infinity,
                    child: LabelValue(workingLabel(l.label), rm(l.sen)),
                  ),
              ],
            ),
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
