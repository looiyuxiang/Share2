import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../common/fields.dart';
import '../common/photo_text.dart';
import '../common/tiles.dart';
import '../stall/qr_screen.dart';
import '../stall/stall_book.dart';
import '../stall/stock_sheet.dart';

/// The one + button: four things to add, and one line for reading them from
/// a file. Start and Pack up are not here: they are the gold button on Stall.
Future<void> showAddSheet(BuildContext context) =>
    showFormSheet<void>(context, (_) => _AddSheet(outer: context));

class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet({required this.outer});

  /// The page under the sheet, which opens what is picked.
  final BuildContext outer;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  /// Reading from a file was picked: which one?
  bool _read = false;

  @override
  Widget build(BuildContext context) {
    final outer = widget.outer;
    final book = ref.watch(stallBookProvider).value;
    final setUp = book?.snap.profile.stallSetUp ?? false;

    void open(String path) {
      Navigator.of(context).pop();
      outer.push(path);
    }

    /// For the stall only: it has to be set up first.
    VoidCallback stall(void Function() next) => () {
      if (setUp) {
        next();
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        outer,
      ).showSnackBar(SnackBar(content: Text(S.setUpFirst)));
    };

    VoidCallback sheet(Future<void> Function(BuildContext) next) => stall(() {
      Navigator.of(context).pop();
      next(outer);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _read ? S.addRead : S.addTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TileGrid(
          tiles: _read
              ? [
                  BigTile(
                    icon: Icons.description_outlined,
                    label: S.addStatement,
                    onTap: () => open('/money/upload'),
                  ),
                  if (ref.watch(canReadPhotosProvider))
                    BigTile(
                      icon: Icons.screenshot_outlined,
                      label: S.addScreenshots,
                      onTap: stall(() => open('/stall/screenshots')),
                    ),
                ]
              : [
                  BigTile(
                    icon: Icons.shopping_bag_outlined,
                    label: S.addSpending,
                    onTap: () => open('/spend'),
                  ),
                  BigTile(
                    icon: Icons.call_split,
                    label: S.addSplitBill,
                    onTap: () => open('/split/new'),
                  ),
                  BigTile(
                    icon: Icons.qr_code_2,
                    label: S.addQrPayment,
                    onTap: sheet(showAddQrSheet),
                  ),
                  BigTile(
                    icon: Icons.inventory_2_outlined,
                    label: S.addBoughtStock,
                    onTap: sheet(showStockSheet),
                  ),
                ],
        ),
        if (!_read)
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _read = true),
            child: Text(S.addRead, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}
