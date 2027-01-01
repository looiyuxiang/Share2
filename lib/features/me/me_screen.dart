import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../online/online_saver.dart';
import '../common/fields.dart';
import '../online/online_card.dart';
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
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.meTitle)),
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
            // High up and with every language's own name for itself, so
            // someone who can't read the current one still finds it.
            Card(
              child: ListTile(
                leading: const Icon(Icons.translate),
                title: Text(S.languageTitle),
                subtitle: Text(
                  [for (final l in Language.values) l.ownName].join(' · '),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickLanguage(context, ref, lang),
              ),
            ),
            if (ref.watch(canSaveOnlineProvider))
              Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: Text(S.onlineTitle),
                  subtitle: Text(onlineNote(ref) ?? S.savesByItself),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/me/online'),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text(S.editStall),
                subtitle: Text(S.editStallHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/stall'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.qr_code),
                title: Text(S.myQrTitle),
                subtitle: Text(S.myQrHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/myqr'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(S.moneySettings),
                subtitle: Text(S.moneySettingsHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/money'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.save_alt),
                title: Text(S.backupTitle),
                subtitle: Text(S.backupHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/backup'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(S.appLock),
                subtitle: Text(S.appLockHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/lock'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.contrast),
                title: Text(S.themeTitle),
                subtitle: Text(themeLabel(theme)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _pickTheme(context, ref, theme),
              ),
            ),
            if (canCount && settings != null)
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.insights_outlined),
                  title: Text(S.usageSwitch),
                  subtitle: Text(S.usageSwitchHint),
                  value: usageChoiceOf(settings) == UsageChoice.yes,
                  onChanged: ref.read(usageProvider).choose,
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(S.yourData),
                subtitle: Text(S.yourDataHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/me/data'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    Language current,
  ) async {
    final picked = await _pick(context, S.languageTitle, current, [
      for (final l in Language.values) (l, l.ownName),
    ]);
    if (picked != null && picked != current) {
      await ref.read(lockRepoProvider).setLanguage(picked);
    }
  }

  static Future<void> _pickTheme(
    BuildContext context,
    WidgetRef ref,
    AppTheme current,
  ) async {
    final picked = await _pick(context, S.themeTitle, current, [
      for (final t in AppTheme.values) (t, themeLabel(t)),
    ]);
    if (picked != null && picked != current) {
      await ref.read(lockRepoProvider).setTheme(picked);
    }
  }

  /// One choice from a short list, in a dialog. Null when closed.
  static Future<T?> _pick<T>(
    BuildContext context,
    String title,
    T current,
    List<(T, String)> options,
  ) => showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        for (final (value, label) in options)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, value),
            child: Row(
              children: [
                Icon(
                  value == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(label)),
              ],
            ),
          ),
      ],
    ),
  );
}

String themeLabel(AppTheme t) => switch (t) {
  AppTheme.system => S.themeSystem,
  AppTheme.light => S.themeLight,
  AppTheme.dark => S.themeDark,
};
