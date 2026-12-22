import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/lock_repo.dart';

/// Asks once, before anything else, if the app may count how it is used.
/// Also counts each time the app is opened or comes back.
class UsageGate extends ConsumerStatefulWidget {
  const UsageGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<UsageGate> createState() => _UsageGateState();
}

class _UsageGateState extends ConsumerState<UsageGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(usageProvider).opened();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.read(usageProvider).opened();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(deviceSettingsProvider).value;
    final ask =
        ref.watch(usageSenderProvider).ready &&
        s != null &&
        usageChoiceOf(s) == UsageChoice.notAsked;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: ask,
          child: TickerMode(enabled: !ask, child: widget.child),
        ),
        if (ask) const _AskScreen(),
      ],
    );
  }
}

class _AskScreen extends ConsumerWidget {
  const _AskScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final usage = ref.read(usageProvider);
    final lang = ref.watch(languageProvider);
    // Both answers look the same size: no pushing towards "Yes".
    const size = Size.fromHeight(52);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // This comes before Me, so the language is picked here
                  // too: nobody should agree to words they can't read.
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final l in Language.values)
                        ChoiceChip(
                          label: Text(l.ownName),
                          selected: l == lang,
                          onSelected: (_) =>
                              ref.read(lockRepoProvider).setLanguage(l),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(S.usageAsk, style: text.headlineSmall),
                  const SizedBox(height: 12),
                  Text(S.usageWhat, style: text.bodyLarge),
                  const SizedBox(height: 12),
                  Text(S.usageNever, style: text.bodyLarge),
                  const SizedBox(height: 24),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: size),
                    onPressed: () => usage.choose(true),
                    child: Text(S.usageYes),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: size),
                    onPressed: () => usage.choose(false),
                    child: Text(S.usageNo),
                  ),
                  const SizedBox(height: 12),
                  Text(S.usageLater, style: text.bodyMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
