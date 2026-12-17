import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/database.dart';
import '../../data/lock_repo.dart';
import '../../data/stall_repo.dart';
import 'biometrics.dart';
import 'pin_pad.dart';

/// Away this long, and the PIN is asked again.
const relockAfter = Duration(minutes: 2);

/// Covers the app with the PIN screen while it's locked. The app underneath
/// keeps its place, so unlocking goes back to where you were.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  /// Unlocked, or there was no lock when the app opened.
  bool _open = false;
  DateTime? _left;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = ref.read(clockProvider)();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _left ??= now;
    } else if (state == AppLifecycleState.resumed) {
      final left = _left;
      _left = null;
      if (left != null && now.difference(left) >= relockAfter) {
        setState(() => _open = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(deviceSettingsProvider);
    final s = settings.value;
    // Not read yet: show nothing rather than the records.
    final loading = s == null && !settings.hasError;
    if (s != null && s.pinHash.isEmpty) _open = true;
    final locked = loading || (s != null && !_open);
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: locked,
          child: TickerMode(enabled: !locked, child: widget.child),
        ),
        if (loading) const ColoredBox(color: AppColors.purple),
        if (!loading && locked)
          LockScreen(settings: s!, onOpen: () => setState(() => _open = true)),
      ],
    );
  }
}

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key, required this.settings, required this.onOpen});
  final DeviceSettingsRow settings;
  final VoidCallback onOpen;

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.settings.fingerprint) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fingerprint());
    }
  }

  Future<void> _fingerprint() async {
    final ok = await ref.read(biometricsProvider).check(S.unlockReason);
    if (!ok || !mounted) return;
    await ref.read(lockRepoProvider).unlocked();
    widget.onOpen();
  }

  Future<String?> _pin(String pin) async {
    final r = await ref
        .read(lockRepoProvider)
        .check(pin, ref.read(clockProvider)());
    switch (r) {
      case PinOk():
        widget.onOpen();
        return null;
      case PinWrong(:final wait) when wait > Duration.zero:
        return '${S.wrongPin} ${S.waitToTry(wait.inSeconds)}';
      case PinWrong():
        return S.wrongPin;
      case PinWait(:final until):
        final left = until.difference(ref.read(clockProvider)());
        return S.waitToTry(left.inSeconds + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const Icon(Icons.lock_outline, size: 40),
                  const SizedBox(height: 8),
                  Text(
                    S.appName,
                    style: text.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  PinPad(title: S.enterPin, onDone: _pin),
                  if (widget.settings.fingerprint) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _fingerprint,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text(S.unlockFingerprint),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const ExpansionTile(
                    title: Text(S.forgotPinTitle),
                    childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [Text(S.forgotPin)],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
