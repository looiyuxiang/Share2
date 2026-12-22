import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../data/stall_repo.dart';
import '../../import/ocr.dart';
import '../../import/tng_parser.dart';
import '../../money/categories.dart';
import '../../money/duplicates.dart';
import '../../money/sen.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import 'stall_book.dart';

class _Found {
  _Found(this.p, {required this.same, required this.guess}) : on = !same;
  final ScreenshotPayment p;

  /// Looks like a QR payment already saved: unticked at first.
  final bool same;
  final ({Guess guess, String reason}) guess;
  bool on;
}

/// + → Add TNG screenshots: pick screenshots of the e-wallet's transaction
/// history; the app reads them on the phone, shows what it found, and adds
/// the ticked ones as QR payments to check.
class ScreenshotsScreen extends ConsumerStatefulWidget {
  const ScreenshotsScreen({super.key});

  @override
  ConsumerState<ScreenshotsScreen> createState() => _ScreenshotsScreenState();
}

class _ScreenshotsScreenState extends ConsumerState<ScreenshotsScreen> {
  /// Each screenshot read so far, as payments.
  final _screens = <List<ScreenshotPayment>>[];
  List<_Found>? _found;
  int _skipped = 0;
  bool _busy = false;

  void _say(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pick() async {
    if (_busy) return;
    List<String> paths;
    try {
      paths = await ref.read(photosPickerProvider)();
    } catch (_) {
      _say(S.photoFailed);
      return;
    }
    if (paths.isEmpty || !mounted) return;
    final read = ref.read(textReaderProvider);
    final today = ref.read(clockProvider)();
    setState(() => _busy = true);
    final reads = await whileReading(context, () async {
      return [
        for (final path in paths)
          parseScreenshot(rowsOf(await read(path)), today: today),
      ];
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (reads == null) return;
    final found = reads.fold(0, (a, r) => a + r.payments.length);
    if (found == 0 && _found == null) {
      _say(S.noPaymentsFound);
      return;
    }
    setState(() {
      _screens.addAll([for (final r in reads) r.payments]);
      _skipped += reads.fold(0, (a, r) => a + r.skipped);
      _found = _check(mergeScreenshots(_screens));
    });
  }

  /// Ticks and guesses, keeping the seller's ticks on payments seen before.
  List<_Found> _check(List<ScreenshotPayment> payments) {
    final saved = [
      for (final q
          in ref.read(stallBookProvider).value?.snap.qr ?? const <QrPayment>[])
        if (!q.sample)
          QrSeen(
            id: '${q.id}',
            at: q.at,
            sen: q.sen,
            dir: q.moneyIn ? Direction.moneyIn : Direction.moneyOut,
            source: QrSource.hand,
            hasTime: q.hasTime,
          ),
    ];
    final incoming = [
      for (final (i, p) in payments.indexed)
        QrSeen(
          id: 'n$i',
          at: p.at,
          sen: p.sen,
          dir: p.moneyIn ? Direction.moneyIn : Direction.moneyOut,
          source: QrSource.screenshot,
          hasTime: p.hasTime,
        ),
    ];
    final pairs = pairDuplicates(incoming, saved);
    final before = {for (final f in _found ?? const <_Found>[]) f.p.key: f.on};
    return [
      for (final (i, p) in payments.indexed)
        _Found(
          p,
          same: pairs.containsKey('n$i'),
          guess: guessBusiness(
            p.description,
            p.moneyIn ? Direction.moneyIn : Direction.moneyOut,
            p.sen,
          ),
        )..on = before[p.key] ?? !pairs.containsKey('n$i'),
    ];
  }

  Future<void> _add() async {
    final on = [
      for (final f in _found!)
        if (f.on) f,
    ];
    if (on.isEmpty || _busy) return;
    setState(() => _busy = true);
    final repo = ref.read(stallRepoProvider);
    try {
      for (final f in on) {
        await repo.addQr(
          at: f.p.at,
          sen: f.p.sen,
          moneyIn: f.p.moneyIn,
          source: 'screenshot',
          description: f.p.description,
          guess: f.guess.guess.name,
          guessReason: f.guess.reason,
          hasTime: f.p.hasTime,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      _say(S.somethingWrong);
      return;
    }
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.qrAdded);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(S.addedQr(on.length))));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final found = _found;
    return Scaffold(
      appBar: AppBar(title: Text(S.screenshotsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: found == null
              ? [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(S.screenshotsWhy, style: text.bodyLarge),
                          const SizedBox(height: 20),
                          MainButton(
                            label: S.pickScreenshots,
                            icon: Icons.photo_library_outlined,
                            onPressed: _busy ? null : _pick,
                          ),
                        ],
                      ),
                    ),
                  ),
                ]
              : _review(context, found),
        ),
      ),
    );
  }

  List<Widget> _review(BuildContext context, List<_Found> found) {
    final text = Theme.of(context).textTheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final on = found.where((f) => f.on).length;
    final same = found.where((f) => f.same).length;
    return [
      Text(S.foundPayments(found.length), style: text.headlineSmall),
      const SizedBox(height: 4),
      if (same > 0) Working(S.alreadyHaveQr(same)),
      if (_skipped > 0) Working(S.leftOutPayments(_skipped)),
      Working(S.foundCheck),
      const SizedBox(height: 8),
      for (final f in found)
        MergeSemantics(
          child: AmountTile(
            leading: Checkbox(
              value: f.on,
              onChanged: (v) => setState(() => f.on = v ?? false),
            ),
            title: savedText(f.p.description),
            subtitle: [
              f.p.hasTime
                  ? '${dayLabel(f.p.at)}, ${timeLabel(f.p.at)}'
                  : dayLabel(f.p.at),
              switch (f.guess.guess) {
                Guess.business => S.looksBusiness,
                Guess.personal => S.looksPersonal,
                Guess.unsure => S.notSure,
              },
              if (f.same) S.sameQrTag,
            ].join(' · '),
            amount: '${f.p.moneyIn ? '+' : '−'}${rm(f.p.sen)}',
            amountColour: f.p.moneyIn ? colours.untung : null,
            onTap: () => setState(() => f.on = !f.on),
          ),
        ),
      const SizedBox(height: 12),
      MainButton(
        label: S.addPayments(on),
        onPressed: on == 0 || _busy ? null : _add,
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: _busy ? null : _pick,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(S.pickMoreScreenshots),
      ),
    ];
  }
}
