import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/crash_report.dart';
import 'app/reminders.dart';
import 'app/router.dart';
import 'app/strings.dart';
import 'app/theme.dart';
import 'data/lock_repo.dart';
import 'features/lock/lock_gate.dart';
import 'features/usage/usage_gate.dart';
import 'online/online_saver.dart';

void main() {
  // PLACEHOLDER until the Firebase project exists: see crash_report.dart.
  catchCrashes(const PrintReporter());
  runApp(const ProviderScope(child: Share2App()));
}

class Share2App extends ConsumerStatefulWidget {
  const Share2App({super.key});

  @override
  ConsumerState<Share2App> createState() => _Share2AppState();
}

class _Share2AppState extends ConsumerState<Share2App> {
  late final GoRouter _router = buildRouter();

  @override
  void initState() {
    super.initState();
    keepRemindersInStep(ref);
    // Saves online by itself in the web version; does nothing on a phone.
    ref.listenManual(onlineSaverProvider, (_, _) {});
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  /// Screens read their words from [S], which doesn't tell them when it
  /// changes. So on a new language every widget is drawn again, each keeping
  /// its place: the open tab, scrolling and anything half typed.
  void _redrawAll() {
    void redraw(Element e) {
      e.markNeedsBuild();
      e.visitChildren(redraw);
    }

    if (mounted) (context as Element).visitChildren(redraw);
  }

  @override
  Widget build(BuildContext context) {
    // Watched first, so S is in the chosen language before anything is built.
    final lang = ref.watch(languageProvider);
    ref.listen(languageProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _redrawAll());
    });
    final settings = ref.watch(deviceSettingsProvider).value;
    return MaterialApp.router(
      title: S.appName,
      debugShowCheckedModeBanner: false,
      locale: Locale(lang.code),
      supportedLocales: [for (final l in Language.values) Locale(l.code)],
      // The words Flutter itself shows: date and time pickers, copy and paste.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (settings == null
          ? AppTheme.system
          : themeOf(settings)) {
        AppTheme.system => ThemeMode.system,
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
      },
      routerConfig: _router,
      builder: (context, child) => LockGate(child: UsageGate(child: child!)),
    );
  }
}
