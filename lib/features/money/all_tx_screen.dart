import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../data/money_repo.dart';
import '../../money/categories.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/fields.dart';
import 'tx_widgets.dart';

enum TxFilter { all, moneyOut, moneyIn }

/// Rows matching a search (description, category or bank) and a filter,
/// newest first.
List<SavedTx> filterTxs(List<SavedTx> all, String query, TxFilter filter) {
  final q = query.trim().toLowerCase();
  return [
    for (final s in all.reversed)
      if ((filter == TxFilter.all ||
              (filter == TxFilter.moneyIn) ==
                  (s.tx.dir == Direction.moneyIn)) &&
          (q.isEmpty ||
              '${savedText(s.tx.description)} ${s.tx.category.label} ${bankName(s.bank)}'
                  .toLowerCase()
                  .contains(q)))
        s,
  ];
}

class AllTxScreen extends ConsumerStatefulWidget {
  const AllTxScreen({super.key});

  @override
  ConsumerState<AllTxScreen> createState() => _AllTxScreenState();
}

class _AllTxScreenState extends ConsumerState<AllTxScreen> {
  final _search = TextEditingController();
  TxFilter _filter = TxFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allAsync = ref.watch(txsProvider);
    final problem = loadProblem(allAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final all = allAsync.value ?? const [];
    final list = filterTxs(all, _search.text, _filter);
    final t = totals(list.map((s) => s.tx));
    final text = Theme.of(context).textTheme;

    // Month headings between rows. Built lazily, so every row is reachable
    // and a low-end phone only builds what is on screen.
    final items = <Object>[];
    (int, int)? last;
    for (final s in list) {
      final ym = (s.tx.date.year, s.tx.date.month);
      if (ym != last) {
        items.add(ym);
        last = ym;
      }
      items.add(s);
    }

    final header = <Widget>[
      TextField(
        controller: _search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: S.searchTx,
          border: const OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 8),
      ChoiceWrap<TxFilter>(
        options: [
          (TxFilter.all, S.filterAll),
          (TxFilter.moneyOut, S.moneyOut),
          (TxFilter.moneyIn, S.moneyIn),
        ],
        selected: _filter,
        onSelected: (f) => setState(() => _filter = f),
      ),
      const SizedBox(height: 8),
      Working(
        '${S.txCount(list.length, rm(t.moneyIn), rm(t.moneyOut))}. '
        '${S.tapTxHint}',
      ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(S.noMatches),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(S.allTransactions)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: header.length + items.length,
          itemBuilder: (context, i) {
            if (i < header.length) return header[i];
            final item = items[i - header.length];
            if (item is (int, int)) {
              return Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(
                  monthLabel(item.$1, item.$2),
                  style: text.titleMedium,
                ),
              );
            }
            final s = item as SavedTx;
            return TxTile(saved: s, onTap: () => showTxSheet(context, s));
          },
        ),
      ),
    );
  }
}
