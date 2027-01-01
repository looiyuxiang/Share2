import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../money/dates.dart';

import '../features/add/add_sheet.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/lock/lock_settings_screen.dart';
import '../features/me/me_screen.dart';
import '../features/me/money_settings_screen.dart';
import '../features/me/your_data_screen.dart';
import '../features/money/add_spending_screen.dart';
import '../features/money/all_tx_screen.dart';
import '../features/money/money_screen.dart';
import '../features/money/numbers_screen.dart';
import '../features/money/upload_screen.dart';
import '../features/online/online_screen.dart';
import '../features/split/bill_editor_screen.dart';
import '../features/split/bill_screen.dart';
import '../features/split/quick_split_screen.dart';
import '../features/split/split_home_screen.dart';
import '../features/stall/my_qr_screen.dart';
import '../features/stall/night_screen.dart';
import '../features/stall/pack_up_screen.dart';
import '../features/stall/qr_screen.dart';
import '../features/stall/report_screen.dart';
import '../features/stall/screenshots_screen.dart';
import '../features/stall/setup_screen.dart';
import '../features/stall/stall_screen.dart';
import '../features/stall/start_screen.dart';
import '../features/stall/tng_screen.dart';
import '../online/online_saver.dart';
import 'strings.dart';
import 'usage.dart';

/// Tabs: Stall, Money, +, Calendar, Me. The + is not a screen: it opens the
/// add sheet. The four real tabs keep their own state and history.
GoRouter buildRouter() => GoRouter(
  initialLocation: '/stall',
  routes: [
    // Split bill opens full screen, above the tabs.
    GoRoute(
      path: '/split',
      builder: (context, state) => const SplitHomeScreen(),
      routes: [
        GoRoute(
          path: 'new',
          builder: (context, state) => const BillEditorScreen(),
        ),
        GoRoute(
          path: 'quick',
          builder: (context, state) => const QuickSplitScreen(),
        ),
        GoRoute(
          path: 'bill/:id',
          builder: (context, state) =>
              BillScreen(billId: int.parse(state.pathParameters['id']!)),
        ),
      ],
    ),
    // Add spending and pack up too: nothing to tap by mistake under the
    // number keys.
    GoRoute(
      path: '/spend',
      builder: (context, state) => const AddSpendingScreen(),
    ),
    GoRoute(
      path: '/packup/:id',
      builder: (context, state) =>
          PackUpScreen(stallId: int.parse(state.pathParameters['id']!)),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/stall',
              builder: (context, state) => const StallScreen(),
              routes: [
                GoRoute(
                  path: 'setup',
                  builder: (context, state) => const SetupScreen(),
                ),
                GoRoute(
                  path: 'start',
                  // ?night=YYYY-MM-DD adds a night you forgot to start.
                  builder: (context, state) => StartScreen(
                    night: switch (state.uri.queryParameters['night']) {
                      final k? => parseNightKey(k),
                      null => null,
                    },
                  ),
                ),
                GoRoute(
                  path: 'report',
                  builder: (context, state) => const ReportScreen(),
                ),
                GoRoute(
                  path: 'tng',
                  builder: (context, state) => const TngScreen(),
                ),
                GoRoute(
                  path: 'qr',
                  builder: (context, state) => const QrScreen(),
                ),
                GoRoute(
                  path: 'screenshots',
                  builder: (context, state) => const ScreenshotsScreen(),
                ),
                GoRoute(
                  path: 'backup',
                  builder: (context, state) => const BackupScreen(),
                ),
                _onlineRoute,
                _myQrRoute,
                _nightRoute,
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/money',
              builder: (context, state) => const MoneyScreen(),
              routes: [
                GoRoute(
                  path: 'all',
                  builder: (context, state) => const AllTxScreen(),
                ),
                GoRoute(
                  path: 'upload',
                  builder: (context, state) => const UploadScreen(),
                ),
                GoRoute(
                  path: 'numbers',
                  builder: (context, state) => const NumbersScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/calendar',
              builder: (context, state) => const CalendarScreen(),
              routes: [_nightRoute],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/me',
              builder: (context, state) => const MeScreen(),
              routes: [
                GoRoute(
                  path: 'stall',
                  builder: (context, state) => const SetupScreen(),
                ),
                GoRoute(
                  path: 'money',
                  builder: (context, state) => const MoneySettingsScreen(),
                ),
                GoRoute(
                  path: 'backup',
                  builder: (context, state) => const BackupScreen(),
                ),
                GoRoute(
                  path: 'lock',
                  builder: (context, state) => const LockSettingsScreen(),
                ),
                GoRoute(
                  path: 'data',
                  builder: (context, state) => const YourDataScreen(),
                ),
                _onlineRoute,
                _myQrRoute,
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

final _onlineRoute = GoRoute(
  path: 'online',
  // The Android app saves on the phone only.
  redirect: (context, state) =>
      ProviderScope.containerOf(context).read(canSaveOnlineProvider)
      ? null
      : '/me',
  builder: (context, state) => const OnlineScreen(),
);

final _myQrRoute = GoRoute(
  path: 'myqr',
  builder: (context, state) => const MyQrScreen(),
);

final _nightRoute = GoRoute(
  path: 'night/:key',
  builder: (context, state) =>
      NightScreen(nightKeyText: state.pathParameters['key']!),
);

/// Bottom bar slot 2 is +; branches 0-1 sit before it and 2-3 after it.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _addSlot = 2;
  static const _calendarBranch = 2;

  int get _selectedSlot => shell.currentIndex < _addSlot
      ? shell.currentIndex
      : shell.currentIndex + 1;

  void _onTap(BuildContext context, WidgetRef ref, int slot) {
    if (slot == _addSlot) {
      showAddSheet(context);
      return;
    }
    final branch = slot < _addSlot ? slot : slot - 1;
    if (branch == _calendarBranch && branch != shell.currentIndex) {
      ref.read(usageProvider).count(UsageEvent.calendarOpened);
    }
    shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      // Back on another tab goes to Stall first. Only there it leaves the app.
      body: PopScope(
        canPop: shell.currentIndex == 0,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) shell.goBranch(0);
        },
        child: shell,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedSlot,
        onDestinationSelected: (slot) => _onTap(context, ref, slot),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: S.tabStall,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: S.tabMoney,
          ),
          NavigationDestination(
            icon: CircleAvatar(
              backgroundColor: scheme.secondary,
              foregroundColor: scheme.onSecondary,
              child: const Icon(Icons.add),
            ),
            label: S.tabAdd,
            tooltip: S.addTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: S.tabCalendar,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: S.tabMe,
          ),
        ],
      ),
    );
  }
}
