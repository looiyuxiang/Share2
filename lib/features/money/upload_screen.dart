import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../app/usage.dart';
import '../../data/money_repo.dart';
import '../../data/statement_import.dart';
import '../../data/stall_repo.dart';
import '../../import/pdf_lines.dart';
import '../../import/read_statement.dart';
import '../../import/statement_parser.dart';
import '../../money/categories.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import 'tx_widgets.dart';

const banks = [
  'Maybank',
  'CIMB',
  'Public Bank',
  'RHB',
  'Hong Leong Bank',
  'AmBank',
  'Bank Islam',
  'BSN',
  'Bank Rakyat',
  'UOB',
  'OCBC',
  'HSBC',
  'Standard Chartered',
  'Alliance Bank',
  'Affin Bank',
  'GXBank',
  'AEON Bank',
  'Boost Bank',
  'TNG eWallet',
  'GrabPay',
  'ShopeePay',
  'Other',
];

typedef PickedFile = ({String name, Uint8List bytes});

/// Opens the phone's file picker. Swapped out in tests.
final statementPickerProvider = Provider<Future<PickedFile?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'csv', 'txt'],
    );
    if (f == null) return null;
    return (name: f.name, bytes: await f.xFile.readAsBytes());
  },
);

final pdfReaderProvider = Provider<PdfLineReader>((ref) => readPdfLines);

class _Staged {
  _Staged(this.tx, {required this.dup, this.qr = QrTag.none}) : on = !dup;
  final NewTx tx;
  final bool dup;
  final QrTag qr;
  bool on;
}

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  String _bank = banks.first;
  String _status = '';
  bool _busy = false;
  PickedFile? _locked;
  final _password = TextEditingController();
  List<_Staged>? _staged;
  TxSource _source = TxSource.csv;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final f = await ref.read(statementPickerProvider)();
    if (f == null || !mounted) return;
    ref.read(usageProvider).count(UsageEvent.uploadStarted);
    await _read(f);
  }

  Future<void> _read(PickedFile f, {String? password}) async {
    setState(() {
      _busy = true;
      _status = S.reading(f.name);
      _staged = null;
    });
    try {
      final now = ref.read(clockProvider)();
      final rows = await readStatement(
        f.name,
        f.bytes,
        readPdf: ref.read(pdfReaderProvider),
        fallbackYear: now.year,
        password: password,
      );
      _locked = null;
      _password.clear();
      await _stage(
        rows,
        f.name.toLowerCase().endsWith('.pdf') ? TxSource.pdf : TxSource.csv,
      );
    } on PdfLockedException {
      _status = password == null ? '' : S.pdfWrongPassword;
      _locked = f;
    } on StatementProblem catch (e) {
      _status = switch (e.kind) {
        StatementProblemKind.wrongType => S.wrongFileType,
        StatementProblemKind.scanned => S.pdfScanned,
        StatementProblemKind.nothingFound => S.noRowsFound,
      };
    } catch (_) {
      _status = S.couldNotRead;
    }
    if (mounted) setState(() => _busy = false);
  }

  /// A photo of a paper statement, or a screenshot of one, read on the
  /// phone into the same review list.
  Future<void> _photo() async {
    final from = await showDialog<PhotoFrom>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(S.statementPhoto),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, PhotoFrom.camera),
            child: Text(S.takePhoto),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, PhotoFrom.gallery),
            child: Text(S.fromGallery),
          ),
        ],
      ),
    );
    if (from == null || !mounted) return;
    ref.read(usageProvider).count(UsageEvent.uploadStarted);
    setState(() {
      _status = '';
      _staged = null;
      _locked = null;
    });
    final lines = await readPhotoRows(context, ref, from);
    if (lines == null || !mounted) return;
    final rows = parseStatementLines(
      lines,
      fallbackYear: ref.read(clockProvider)().year,
    );
    if (rows.isEmpty) {
      setState(() => _status = S.noRowsInPhoto);
      return;
    }
    setState(() => _busy = true);
    try {
      await _stage(rows, TxSource.photo);
    } catch (_) {
      _status = S.couldNotRead;
    }
    if (mounted) setState(() => _busy = false);
  }

  /// Rows ready to review: already added ones unticked, stall QR tagged.
  Future<void> _stage(List<ParsedTx> rows, TxSource source) async {
    final have = {
      for (final s in await ref.read(moneyRepoProvider).load()) s.key,
    };
    _source = source;
    final txs = [
      for (final r in rows)
        NewTx(
          date: r.date,
          description: r.description,
          sen: r.sen,
          dir: r.dir,
          bank: _bank,
        ),
    ];
    final tags = await ref.read(statementImporterProvider).tags(txs);
    _staged = [
      for (var i = 0; i < txs.length; i++)
        _Staged(txs[i], dup: have.contains(txs[i].key), qr: tags[i]),
    ];
    _status = '';
  }

  Future<void> _add() async {
    final rows = [
      for (final s in _staged!)
        if (s.on) s.tx,
    ];
    final now = ref.read(clockProvider)();
    final result = await ref
        .read(statementImporterProvider)
        .add(rows, source: _source, now: now);
    if (rows.isNotEmpty) {
      // Files can be newest-first or oldest-first: show the newest month.
      final newest = rows
          .map((r) => r.date)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      ref.read(moneyMonthProvider.notifier).set(newest);
    }
    if (!mounted) return;
    if (rows.isNotEmpty) {
      ref.read(usageProvider).count(UsageEvent.uploadFinished);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          S.addedRows(result.added) +
              (result.qrNew + result.qrMatched > 0
                  ? S.qrFromStatement(result.qrNew, result.qrMatched)
                  : ''),
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final staged = _staged;
    return Scaffold(
      appBar: AppBar(title: Text(S.uploadTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (staged == null) ...[
              DropdownButtonFormField<String>(
                initialValue: _bank,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: S.whichBank,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final b in banks)
                    DropdownMenuItem(value: b, child: Text(bankName(b))),
                ],
                onChanged: (b) => setState(() => _bank = b ?? _bank),
              ),
              const SizedBox(height: 16),
              MainButton(
                label: S.chooseStatement,
                icon: Icons.upload_file,
                onPressed: _busy ? null : _choose,
              ),
              const SizedBox(height: 8),
              Working(S.chooseStatementHint),
              if (ref.watch(canReadPhotosProvider))
                TextButton.icon(
                  onPressed: _busy ? null : _photo,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(S.statementPhoto),
                ),
              if (_locked != null) ...[
                const SizedBox(height: 16),
                Text(S.pdfLocked),
                const SizedBox(height: 8),
                TextField(
                  controller: _password,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    labelText: S.password,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () => _read(_locked!, password: _password.text),
                  child: Text(S.unlock),
                ),
                const SizedBox(height: 4),
                Working(S.passwordNotSaved),
              ],
              if (_status.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(_status, style: text.bodyLarge),
              ],
              const SizedBox(height: 24),
              const _YourStatements(),
              const SizedBox(height: 12),
              Working(S.statementPrivate),
            ] else
              ..._review(context, staged),
          ],
        ),
      ),
    );
  }

  List<Widget> _review(BuildContext context, List<_Staged> staged) {
    final text = Theme.of(context).textTheme;
    final colours = Theme.of(context).extension<MoneyColors>()!;
    final on = [
      for (final s in staged)
        if (s.on) s.tx,
    ];
    final t = totals([
      for (final x in on)
        Tx(
          date: x.date,
          description: x.description,
          sen: x.sen,
          dir: x.dir,
          category: x.category,
        ),
    ]);
    final dups = staged.where((s) => s.dup).length;
    return [
      Text(S.foundRows(staged.length), style: text.headlineSmall),
      const SizedBox(height: 4),
      Working(
        [
          bankName(_bank),
          S.inAmount(rm(t.moneyIn)),
          S.outAmount(rm(t.moneyOut)),
          if (dups > 0) S.alreadyAdded(dups),
        ].join(' · '),
      ),
      Working(S.untickWrong),
      const SizedBox(height: 8),
      for (final s in staged)
        MergeSemantics(
          child: AmountTile(
            leading: Checkbox(
              value: s.on,
              onChanged: (v) => setState(() => s.on = v ?? false),
            ),
            title: s.tx.description,
            subtitle: [
              shortDay(s.tx.date),
              s.tx.category.label,
              if (s.dup) S.already,
              if (s.qr == QrTag.newPayment) S.stallQrTag,
              if (s.qr == QrTag.sameAsSaved) S.sameQrTag,
            ].join(' · '),
            amount: signedAmount(s.tx.sen, s.tx.dir),
            amountColour: s.tx.dir == Direction.moneyIn ? colours.untung : null,
            onTap: () => setState(() => s.on = !s.on),
          ),
        ),
      const SizedBox(height: 12),
      MainButton(
        label: S.addRows(on.length),
        onPressed: on.isEmpty ? null : _add,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: () => setState(() => _staged = null),
        child: Text(S.cancel),
      ),
    ];
  }
}

/// Uploaded rows per bank, each with a Remove button.
class _YourStatements extends ConsumerWidget {
  const _YourStatements();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(txsProvider).value ?? const [];
    final per = <String, List<SavedTx>>{};
    for (final s in all) {
      if (const {
        TxSource.csv,
        TxSource.pdf,
        TxSource.photo,
      }.contains(s.source)) {
        (per[s.bank] ??= []).add(s);
      }
    }
    if (per.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.yourStatements, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final e in per.entries)
          Card(
            child: ListTile(
              title: Text(bankName(e.key)),
              subtitle: Text(
                S.bankRange(
                  e.value.length,
                  shortDay(e.value.first.tx.date),
                  dayLabel(e.value.last.tx.date, year: true),
                ),
              ),
              trailing: TextButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      content: Text(S.removeBankAsk(bankName(e.key))),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: Text(S.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: Text(S.remove),
                        ),
                      ],
                    ),
                  );
                  if (yes == true) {
                    await ref.read(moneyRepoProvider).deleteBank(e.key);
                  }
                },
                child: Text(S.remove),
              ),
            ),
          ),
      ],
    );
  }
}
