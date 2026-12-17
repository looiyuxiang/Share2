import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/lock_repo.dart';
import '../../data/stall_repo.dart';
import '../common/fields.dart';
import 'biometrics.dart';
import 'pin_pad.dart';

final biometricsAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(biometricsProvider).available(),
);

/// Me → App lock: an optional PIN, and fingerprint as well.
class LockSettingsScreen extends ConsumerWidget {
  const LockSettingsScreen({super.key});

  void _say(BuildContext context, String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _newPin(BuildContext context, WidgetRef ref) async {
    final pin = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const _NewPinPage()));
    if (pin == null) return;
    await ref.read(lockRepoProvider).setPin(pin);
    if (context.mounted) _say(context, S.pinSaved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(deviceSettingsProvider);
    final problem = loadProblem(async);
    if (problem != null) return Scaffold(appBar: AppBar(), body: problem);
    final s = async.value!;
    final on = s.pinHash.isNotEmpty;
    final canFinger = ref.watch(biometricsAvailableProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: const Text(S.appLock)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Working(S.lockWhy),
            const SizedBox(height: 16),
            if (!on)
              MainButton(
                label: S.setPin,
                icon: Icons.lock_outline,
                onPressed: () => _newPin(context, ref),
              )
            else ...[
              Text(S.lockOn, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: SwitchListTile(
                  title: const Text(S.useFingerprint),
                  subtitle: Text(
                    canFinger ? S.fingerprintHint : S.noFingerprint,
                  ),
                  value: s.fingerprint && canFinger,
                  onChanged: !canFinger
                      ? null
                      : (v) async {
                          // Turning it on: check it works first.
                          if (v &&
                              !await ref
                                  .read(biometricsProvider)
                                  .check(S.unlockReason)) {
                            return;
                          }
                          await ref.read(lockRepoProvider).setFingerprint(v);
                        },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: const Text(S.changePin),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    if (!await _askPin(context) || !context.mounted) return;
                    await _newPin(context, ref);
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_open_outlined),
                  title: const Text(S.turnOffLock),
                  onTap: () async {
                    if (!await _askPin(context)) return;
                    await ref.read(lockRepoProvider).removePin();
                    if (context.mounted) _say(context, S.lockOff);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The current PIN, before changing or removing it.
Future<bool> _askPin(BuildContext context) async =>
    await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const _CheckPinPage())) ??
    false;

class _CheckPinPage extends ConsumerWidget {
  const _CheckPinPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _PinPage(
    child: PinPad(
      title: S.enterOldPin,
      onDone: (pin) async {
        final r = await ref
            .read(lockRepoProvider)
            .check(pin, ref.read(clockProvider)());
        switch (r) {
          case PinOk():
            if (context.mounted) Navigator.of(context).pop(true);
            return null;
          case PinWrong(:final wait) when wait > Duration.zero:
            return '${S.wrongPin} ${S.waitToTry(wait.inSeconds)}';
          case PinWrong():
            return S.wrongPin;
          case PinWait(:final until):
            final left = until.difference(ref.read(clockProvider)());
            return S.waitToTry(left.inSeconds + 1);
        }
      },
    ),
  );
}

/// Choose a PIN, then type it again.
class _NewPinPage extends StatefulWidget {
  const _NewPinPage();

  @override
  State<_NewPinPage> createState() => _NewPinPageState();
}

class _NewPinPageState extends State<_NewPinPage> {
  String? _first;
  String? _message;

  @override
  Widget build(BuildContext context) => _PinPage(
    child: PinPad(
      key: ValueKey(_first == null ? 'choose $_message' : 'repeat'),
      title: _first == null ? S.choosePin : S.repeatPin,
      message: _message,
      onDone: (pin) async {
        if (_first == null) {
          setState(() {
            _first = pin;
            _message = null;
          });
        } else if (pin == _first) {
          Navigator.of(context).pop(pin);
        } else {
          setState(() {
            _first = null;
            _message = S.pinsDiffer;
          });
        }
        return null;
      },
    ),
  );
}

class _PinPage extends StatelessWidget {
  const _PinPage({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text(S.appLock)),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: child,
          ),
        ),
      ),
    ),
  );
}
