import 'package:flutter/material.dart';

import '../../app/strings.dart';
import '../../data/lock_repo.dart';

/// Big number keys for a PIN: no keyboard, works at any text size.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onDone,
    this.message,
  });
  final String title;

  /// Shown under the title until a key is pressed, e.g. why we're back here.
  final String? message;

  /// Returns a message to show (the PIN is cleared), or null when done.
  final Future<String?> Function(String pin) onDone;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  late String? _message = widget.message;
  bool _busy = false;

  void _key(String d) {
    if (_busy || _pin.length >= 6) return;
    setState(() {
      _pin += d;
      _message = null;
    });
  }

  void _back() {
    if (_busy || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _ok() async {
    if (_busy) return;
    if (!validPin(_pin)) {
      setState(() => _message = S.pinLength);
      return;
    }
    setState(() => _busy = true);
    final msg = await widget.onDone(_pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (msg != null) {
        _message = msg;
        _pin = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget key(Widget child, VoidCallback onTap, {String? label}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Semantics(
          label: label,
          button: true,
          excludeSemantics: label != null,
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
              textStyle: text.headlineSmall,
              padding: EdgeInsets.zero,
            ),
            onPressed: _busy ? null : onTap,
            child: child,
          ),
        ),
      ),
    );
    Widget digit(String d) => key(Text(d), () => _key(d));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.title, style: text.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          label: S.pinTyped(_pin.length),
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 6; i++)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Icon(
                    i < _pin.length ? Icons.circle : Icons.circle_outlined,
                    size: 18,
                    color: i < 4 || i < _pin.length
                        ? scheme.primary
                        : scheme.outlineVariant,
                  ),
                ),
            ],
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: 8),
          Text(
            _message!,
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: scheme.error),
          ),
        ],
        const SizedBox(height: 16),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final d in row) digit(d)]),
        Row(
          children: [
            key(const Icon(Icons.backspace_outlined), _back, label: S.delete),
            digit('0'),
            key(const Icon(Icons.check), _ok, label: S.ok),
          ],
        ),
      ],
    );
  }
}
