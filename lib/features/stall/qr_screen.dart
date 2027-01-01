import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../money/categories.dart';
import '../../money/dates.dart';
import '../../money/duplicates.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import 'stall_book.dart';

/// "+RM8.00" or "−RM8.00".
String qrAmount(QrPayment q) => '${q.moneyIn ? '+' : '−'}${rm(q.sen)}';

/// When it happened: "Tue 15 Dec, 9:01 PM", or just the day if only the
/// date is known.
String qrWhen(QrPayment q) => q.hasTime
    ? '${dayLabel(parseNightKey(q.night))}, ${timeLabel(q.at)}'
    : dayLabel(parseNightKey(q.night));

String qrLabel(QrPayment q) =>
    q.description.isEmpty ? S.qrPayments : savedText(q.description);

/// QR payments: the ones to check first, each with Business and Personal
/// buttons; the checked ones one tap away.
class QrScreen extends ConsumerWidget {
  const QrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(stallBookProvider);
    final problem = loadProblem(bookAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final book = bookAsync.value;
    final text = Theme.of(context).textTheme;
    final all = [...?book?.snap.qr]..sort((a, b) => b.at.compareTo(a.at));
    final toCheck = all.where(needsCheck).toList();
    final checked = all.where((q) => !needsCheck(q)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(S.qrPayments)),
      body: SafeArea(
        child: book == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Working(S.qrHow),
                  const SizedBox(height: 12),
                  if (all.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(S.noQr),
                      ),
                    )
                  else ...[
                    Text(
                      '${S.qrToCheck} (${toCheck.length})',
                      style: text.titleLarge,
                    ),
                    if (toCheck.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(S.allChecked),
                      ),
                    for (final q in toCheck) _ToCheck(q: q),
                    const SizedBox(height: 8),
                    if (checked.isNotEmpty)
                      Card(
                        child: ExpansionTile(
                          title: Text('${S.qrChecked} (${checked.length})'),
                          childrenPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          children: [
                            for (final q in checked)
                              AmountTile(
                                title: qrLabel(q),
                                subtitle: '${qrWhen(q)} · ${_state(q)}',
                                amount: qrAmount(q),
                                onTap: () => showQrSheet(context, q),
                              ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => showAddQrSheet(context),
                    icon: const Icon(Icons.add),
                    label: Text(S.addQr),
                  ),
                  if (ref.watch(canReadPhotosProvider))
                    const SizedBox(height: 8),
                  if (ref.watch(canReadPhotosProvider))
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () => context.push('/stall/screenshots'),
                      icon: const Icon(Icons.screenshot_outlined),
                      label: Text(S.addScreenshots),
                    ),
                ],
              ),
      ),
    );
  }
}

String _state(QrPayment q) => switch (q.decision) {
  'business' => S.business,
  'personal' => S.personal,
  _ => S.guessedBusiness,
};

class _ToCheck extends ConsumerWidget {
  const _ToCheck({required this.q});
  final QrPayment q;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(stallRepoProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountTile(
              title: qrLabel(q),
              subtitle: [
                qrWhen(q),
                if (q.source == 'statement') S.fromStatement,
                if (q.guessReason.isNotEmpty) savedText(q.guessReason),
              ].join(' · '),
              amount: qrAmount(q),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => repo.decideQr(q.id, 'business'),
                  child: Text(S.markBusiness),
                ),
                OutlinedButton(
                  onPressed: () => repo.decideQr(q.id, 'personal'),
                  child: Text(S.markPersonal),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Change a checked payment: business, personal, or delete one you added.
Future<void> showQrSheet(BuildContext context, QrPayment q) => showFormSheet(
  context,
  (ctx) => Consumer(
    builder: (ctx, ref, _) {
      final repo = ref.read(stallRepoProvider);
      Future<void> then(Future<void> f) async {
        await f;
        if (ctx.mounted) Navigator.of(ctx).pop();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(qrLabel(q), style: Theme.of(ctx).textTheme.titleLarge),
          Text('${qrWhen(q)} · ${qrAmount(q)}'),
          const SizedBox(height: 16),
          ChoiceWrap<String?>(
            options: [
              ('business', S.markBusiness),
              ('personal', S.markPersonal),
            ],
            selected: q.decision ?? (isBusiness(q) ? 'business' : null),
            onSelected: (d) => then(repo.decideQr(q.id, d)),
          ),
          // Statement payments go when their statement is removed.
          if (q.source != 'statement') ...[
            const SizedBox(height: 16),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).extension<MoneyColors>()!.rugi,
              ),
              onPressed: () async {
                if (await askDelete(ctx, S.deleteQrAsk)) {
                  await then(repo.deleteQr(q.id));
                }
              },
              child: Text(S.deleteQr),
            ),
          ],
        ],
      );
    },
  ),
);

/// Type in one QR payment. Warns when it may be one you already have.
Future<void> showAddQrSheet(BuildContext context) =>
    showFormSheet(context, (ctx) => const _AddQrSheet());

class _AddQrSheet extends ConsumerStatefulWidget {
  const _AddQrSheet();

  @override
  ConsumerState<_AddQrSheet> createState() => _AddQrSheetState();
}

class _AddQrSheetState extends ConsumerState<_AddQrSheet> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _desc = TextEditingController();
  Direction _dir = Direction.moneyIn;
  late DateTime _at = ref.read(clockProvider)();
  String _decision = 'business';

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final sen = senOf(_amount);
    final saved = ref.read(stallBookProvider).value?.snap.qr ?? const [];
    final same = possibleDuplicates(
      QrSeen(id: 'new', at: _at, sen: sen, dir: _dir, source: QrSource.hand),
      [
        for (final q in saved)
          QrSeen(
            id: '${q.id}',
            at: q.at,
            sen: q.sen,
            dir: q.moneyIn ? Direction.moneyIn : Direction.moneyOut,
            source: QrSource.hand,
            hasTime: q.hasTime,
          ),
      ],
    );
    if (same.isNotEmpty) {
      final q = saved.firstWhere((x) => '${x.id}' == same.first.id);
      final go = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(S.maybeSame('${qrAmount(q)}, ${qrWhen(q)}')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(S.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(S.addAnyway),
            ),
          ],
        ),
      );
      if (go != true) return;
    }
    if (!mounted) return;
    final night = nightDateFor(_at);
    final typed = ref.read(stallBookProvider).value?.qrIn(night);
    var newTotal = 0;
    if (typed != null &&
        typed.usesTotal &&
        _dir == Direction.moneyIn &&
        _decision == 'business') {
      final inside = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: Text(S.inTotalAsk(rm(typed.total!))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(S.inTotalNo),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(S.inTotalYes),
            ),
          ],
        ),
      );
      if (inside == null) return;
      if (!inside) newTotal = typed.total! + sen;
    }
    final desc = _desc.text.trim();
    final g = guessBusiness(desc, _dir, sen);
    final repo = ref.read(stallRepoProvider);
    await repo.addQr(
      at: _at,
      sen: sen,
      moneyIn: _dir == Direction.moneyIn,
      source: 'hand',
      description: desc,
      guess: g.guess.name,
      guessReason: g.reason,
      decision: _decision,
    );
    if (newTotal > 0) await repo.setQrTotal(nightKey(night), newTotal);
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.qrAdded);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(S.addQr, style: text.titleLarge),
          const SizedBox(height: 16),
          ChoiceWrap<Direction>(
            options: [
              (Direction.moneyIn, S.customerPaid),
              (Direction.moneyOut, S.iPaid),
            ],
            selected: _dir,
            onSelected: (d) => setState(() => _dir = d),
          ),
          const SizedBox(height: 16),
          MoneyField(
            controller: _amount,
            label: S.amount,
            required: true,
            positive: true,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _desc,
            decoration: InputDecoration(
              labelText: S.whatForOptional,
              border: const OutlineInputBorder(),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text(S.date),
            subtitle: Text(dayLabel(_at, year: true)),
            onTap: () async {
              final now = ref.read(clockProvider)();
              final d = await showDatePicker(
                context: context,
                initialDate: _at,
                firstDate: DateTime(now.year - 2),
                lastDate: now,
              );
              if (d != null) {
                setState(
                  () => _at = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    _at.hour,
                    _at.minute,
                  ),
                );
              }
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(S.time),
            subtitle: Text(timeLabel(_at)),
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_at),
              );
              if (t != null) {
                setState(
                  () => _at = DateTime(
                    _at.year,
                    _at.month,
                    _at.day,
                    t.hour,
                    t.minute,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 8),
          ChoiceWrap<String>(
            options: [
              ('business', S.markBusiness),
              ('personal', S.markPersonal),
            ],
            selected: _decision,
            onSelected: (d) => setState(() => _decision = d),
          ),
          const SizedBox(height: 16),
          MainButton(label: S.save, onPressed: _save),
        ],
      ),
    );
  }
}
