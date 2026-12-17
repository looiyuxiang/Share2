import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../common/fields.dart';
import '../../data/stall_repo.dart';

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapAsync = ref.watch(stallSnapshotProvider);
    final problem = loadProblem(snapAsync);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final snap = snapAsync.value;
    final p = snap?.profile;
    final places = snap?.activePlaces ?? const [];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(S.meTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p != null && p.stallName.isNotEmpty
                          ? p.stallName
                          : S.appName,
                      style: text.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p != null && p.stallSetUp
                          ? [
                              p.product,
                              ...places.map((x) => x.name),
                            ].where((s) => s.isNotEmpty).join(' · ')
                          : S.meEmptyHint,
                      style: text.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: const Text(S.editStall),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/stall'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: const Text(S.moneySettings),
                subtitle: const Text(S.moneySettingsHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/money'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.save_alt),
                title: const Text(S.backupTitle),
                subtitle: const Text(S.backupHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/backup'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text(S.appLock),
                subtitle: const Text(S.appLockHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/lock'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
