import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../common/fields.dart';
import '../../data/lock_repo.dart';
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
    final settings = ref.watch(deviceSettingsProvider).value;
    final canCount = ref.watch(usageSenderProvider).ready;
    final theme = settings == null ? AppTheme.system : themeOf(settings);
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
                leading: const Icon(Icons.qr_code),
                title: const Text(S.myQrTitle),
                subtitle: const Text(S.myQrHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/myqr'),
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
            Card(
              child: ListTile(
                leading: const Icon(Icons.contrast),
                title: const Text(S.themeTitle),
                subtitle: Text(themeLabel(theme)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTheme(context, ref, theme),
              ),
            ),
            if (canCount && settings != null)
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.insights_outlined),
                  title: const Text(S.usageSwitch),
                  subtitle: const Text(S.usageSwitchHint),
                  value: usageChoiceOf(settings) == UsageChoice.yes,
                  onChanged: ref.read(usageProvider).choose,
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text(S.yourData),
                subtitle: const Text(S.yourDataHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/data'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickTheme(
    BuildContext context,
    WidgetRef ref,
    AppTheme current,
  ) async {
    final picked = await showDialog<AppTheme>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text(S.themeTitle),
        children: [
          for (final t in AppTheme.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, t),
              child: Row(
                children: [
                  Icon(
                    t == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Text(themeLabel(t))),
                ],
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) {
      await ref.read(lockRepoProvider).setTheme(picked);
    }
  }
}

String themeLabel(AppTheme t) => switch (t) {
  AppTheme.system => S.themeSystem,
  AppTheme.light => S.themeLight,
  AppTheme.dark => S.themeDark,
};
