import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../money/tx_widgets.dart';
import '../stall/qr_screen.dart';
import '../stall/stall_book.dart';
import '../stall/stall_sheets.dart';
import '../stall/stock_sheet.dart';

/// The one + button opens this sheet. Choices not built yet say so.
Future<void> showAddSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _AddSheet(outer: context),
  );
}

class _AddSheet extends ConsumerWidget {
  const _AddSheet({required this.outer});

  /// The page under the sheet, which opens the next sheet.
  final BuildContext outer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(stallBookProvider).value;
    final setUp = book?.snap.profile.stallSetUp ?? false;
    final open = book?.openStalls ?? const [];
    final messenger = ScaffoldMessenger.of(outer);

    void then(Future<void> Function(BuildContext) next) {
      Navigator.of(context).pop();
      next(outer);
    }

    void say(String msg) {
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }

    Widget item(IconData icon, String label, VoidCallback onTap) =>
        ListTile(leading: Icon(icon), title: Text(label), onTap: onTap);

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                S.addTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            // One "Done for tonight" per open stall, so you pick which one.
            if (open.length == 1)
              item(
                Icons.nightlight_round,
                S.addDoneTonight,
                () => then((c) => showPackUpSheet(c, open.single)),
              )
            else if (open.length > 1)
              for (final st in open)
                ListTile(
                  leading: const Icon(Icons.nightlight_round),
                  title: const Text(S.addDoneTonight),
                  subtitle: Text(
                    [
                      book!.placeName(st.placeId?.toString()),
                      if (st.runBy.isNotEmpty) st.runBy,
                    ].where((x) => x.isNotEmpty).join(' · '),
                  ),
                  onTap: () => then((c) => showPackUpSheet(c, st)),
                )
            else
              item(
                Icons.storefront,
                S.addStartSelling,
                () => setUp ? then(showStartSheet) : say(S.setUpFirst),
              ),
            // TNG screenshots join this once they can be read on the phone.
            item(
              Icons.qr_code_2,
              S.addQrPayment,
              () => setUp ? then(showAddQrSheet) : say(S.setUpFirst),
            ),
            item(
              Icons.inventory_2_outlined,
              S.addBoughtStock,
              () => setUp ? then(showStockSheet) : say(S.setUpFirst),
            ),
            item(
              Icons.shopping_bag_outlined,
              S.addSpending,
              () => then(showAddTxSheet),
            ),
            item(
              Icons.description_outlined,
              S.addStatement,
              () => then((c) async => c.push('/money/upload')),
            ),
            item(
              Icons.document_scanner_outlined,
              S.addScanSplit,
              () => then((c) async => c.push('/split/new?scan=1')),
            ),
            item(
              Icons.call_split,
              S.addSplitBill,
              () => then((c) async => c.push('/split/new')),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
