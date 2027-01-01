import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../online/online_api.dart';
import '../../online/online_saver.dart';

/// What needs the seller about online saving, or null: no account yet, two
/// copies to choose from, or signed out. Being offline needs nothing.
String? onlineNote(WidgetRef ref) {
  if (!ref.watch(canSaveOnlineProvider)) return null;
  final account = ref.watch(onlineAccountProvider);
  if (!account.hasValue) return null; // Not read yet: don't flash up.
  final a = account.value;
  if (a == null) return S.onlineCard;
  if (a.token.isEmpty) return S.onlineSignInCard;
  return switch (ref.watch(onlineSaverProvider)) {
    SaveChoice() => S.onlineChooseCard,
    SaveFailed(:final problem)
        when problem == OnlineProblem.tooBig ||
            problem == OnlineProblem.tooNew ||
            problem == OnlineProblem.damaged =>
      switch (problem) {
        OnlineProblem.tooBig => S.onlineTooBig,
        OnlineProblem.tooNew => S.onlineTooNew,
        _ => S.onlineDamaged,
      },
    _ => null,
  };
}

/// On the Stall tab, only while something needs the seller.
class OnlineCard extends StatelessWidget {
  const OnlineCard({super.key, required this.note});
  final String note;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      minTileHeight: 56,
      leading: const Icon(Icons.cloud_upload_outlined),
      title: Text(note),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/stall/online'),
    ),
  );
}
