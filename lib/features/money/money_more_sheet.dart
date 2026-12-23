import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../common/fields.dart';

/// Everything about the month that isn't its one number: one tap away, so
/// Money stays calm.
Future<void> showMoneyMore(BuildContext outer) =>
    showFormSheet<void>(outer, (context) {
      Widget item(IconData icon, String title, String note, String path) =>
          ListTile(
            minTileHeight: 56,
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(note),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).pop();
              outer.push(path);
            },
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          item(
            Icons.pie_chart_outline,
            S.whereItWent,
            S.theNumbersHint,
            '/money/numbers',
          ),
          item(
            Icons.description_outlined,
            S.uploadTitle,
            S.chooseStatementHint,
            '/money/upload',
          ),
        ],
      );
    });
