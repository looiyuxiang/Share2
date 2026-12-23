import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../money/dates.dart';
import '../../money/sen.dart';

export '../../money/stall.dart' show profitText;

/// Sen as the seller would type it: 1250 → "12.50".
String senText(int sen) =>
    '${sen ~/ 100}.${(sen % 100).toString().padLeft(2, '0')}';

/// The amount in a money field, or 0 when empty.
int senOf(TextEditingController c) => parseSen(c.text) ?? 0;

int countOf(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

/// Once Save has shown a red error, check again on every key so it goes away
/// as soon as the value is right. Nothing turns red before the first Save.
const recheckAfterError = AutovalidateMode.onUserInteractionIfError;

class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.required = false,
    this.positive = false,
    this.autofocus = false,
    this.onChanged,
    this.check,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool required;

  /// One more rule: the message to show, or null when the amount is fine.
  final String? Function(int sen)? check;

  /// RM0.00 is not allowed (a spending, a stock buy). A float can be 0.
  final bool positive;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    autofocus: autofocus,
    onChanged: onChanged,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      prefixText: 'RM ',
      border: const OutlineInputBorder(),
    ),
    autovalidateMode: recheckAfterError,
    validator: (v) {
      if (v == null || v.trim().isEmpty) {
        return required ? S.enterAmount : check?.call(0);
      }
      final sen = parseSen(v);
      if (sen == null) return S.amountHint;
      if (positive && sen <= 0) return S.moreThanZero;
      return check?.call(sen);
    },
  );
}

class CountField extends StatelessWidget {
  const CountField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.required = false,
    this.min = 0,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool required;
  final int min;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    onChanged: onChanged,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: label,
      helperText: helper,
      helperMaxLines: 3,
      border: const OutlineInputBorder(),
    ),
    autovalidateMode: recheckAfterError,
    validator: (v) {
      if (v == null || v.trim().isEmpty) return required ? S.enterNumber : null;
      final n = int.tryParse(v.trim());
      return n == null || n < min || n > 100000 ? S.enterNumber : null;
    },
  );
}

/// The one-line working under a money result. Never hidden.
class Working extends StatelessWidget {
  const Working(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).extension<MoneyColors>()!.mute,
    ),
  );
}

/// Green for untung, red for rugi.
Color profitColour(BuildContext context, int sen) {
  final c = Theme.of(context).extension<MoneyColors>()!;
  return sen < 0 ? c.rugi : c.untung;
}

String untungRugi(int sen) => sen < 0 ? S.rugi : S.untung;

/// Dates and times in the language chosen. English is built into intl, so it
/// needs no locale.
DateFormat _fmt(String pattern) =>
    DateFormat(pattern, language == Language.english ? null : language.code);

String dayLabel(DateTime d, {bool year = false}) => _fmt(
  year ? S.dayYearPattern : S.dayPattern,
).format(DateTime(d.year, d.month, d.day));
String shortDay(DateTime d) =>
    _fmt(S.shortDayPattern).format(DateTime(d.year, d.month, d.day));
String monthLabel(int y, int m) => _fmt(S.monthPattern).format(DateTime(y, m));
String timeLabel(DateTime t) => _fmt(S.timePattern).format(t.toLocal());

/// ‹ December 2026 ›
class MonthRow extends StatelessWidget {
  const MonthRow({
    super.key,
    required this.month,
    required this.onShift,
    this.canGoForward = true,
  });
  final DateTime month;
  final ValueChanged<int> onShift;
  final bool canGoForward;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton(
        tooltip: S.prevMonth,
        icon: const Icon(Icons.chevron_left),
        onPressed: () => onShift(-1),
      ),
      Expanded(
        // Large text gets a little smaller instead of breaking a word.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            monthLabel(month.year, month.month),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
      IconButton(
        tooltip: S.nextMonth,
        icon: const Icon(Icons.chevron_right),
        onPressed: canGoForward ? () => onShift(1) : null,
      ),
    ],
  );
}

/// A bottom sheet with a scrollable form that moves above the keyboard.
Future<T?> showFormSheet<T>(
  BuildContext context,
  Widget Function(BuildContext) builder,
) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (ctx) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: builder(ctx),
    ),
  ),
);

/// A full-width gold button for the one main action.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.purple,
        minimumSize: const Size.fromHeight(56),
        textStyle: Theme.of(context).textTheme.titleMedium,
      ),
      onPressed: onPressed,
      icon: Icon(icon ?? Icons.check),
      label: Text(label, textAlign: TextAlign.center),
    ),
  );
}

/// A label with its amount on the right. A long label wraps next to it. At
/// large text sizes the amount goes under the label, still on the right.
class LabelValue extends StatelessWidget {
  const LabelValue(
    this.label,
    this.value, {
    super.key,
    this.style,
    this.colour,
    this.longValue = false,
  });
  final String label;
  final String value;

  /// The value takes half the line, so it goes under the label from 120% text.
  final bool longValue;
  final TextStyle? style;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = Text(
      label,
      style: style == null ? text.bodyLarge : text.titleMedium,
    );
    final amount = Text(
      value,
      textAlign: TextAlign.end,
      style: (style ?? text.bodyLarge)?.copyWith(color: colour),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child:
          isBigText(context) ||
              longValue && MediaQuery.textScalerOf(context).scale(16) > 19
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                name,
                // Smaller at very large text, so an amount is never cut in two.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: amount,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: name),
                const SizedBox(width: 12),
                amount,
              ],
            ),
    );
  }
}

/// The one number of a page, with its working right under it.
class BigAmount extends StatelessWidget {
  const BigAmount({
    super.key,
    required this.label,
    required this.amount,
    this.working,
    this.colour,
  });
  final String label;
  final String amount;
  final String? working;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.titleMedium),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            amount,
            style: text.displaySmall?.copyWith(
              fontFamily: 'PlusJakartaSans',
              fontWeight: FontWeight.w800,
              color: colour,
            ),
          ),
        ),
        if (working != null) Working(working!),
      ],
    );
  }
}

/// Text so large that things side by side have to stack.
bool isBigText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 22;

/// A remembered answer. The whole row is the button that changes it.
class ChangeRow extends StatelessWidget {
  const ChangeRow({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final change = Text(
      S.change,
      style: text.labelLarge?.copyWith(color: scheme.primary),
    );
    final big = isBigText(context);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: scheme.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: text.titleMedium),
                      Working(note),
                      if (big) change,
                    ],
                  ),
                ),
                if (!big) ...[const SizedBox(width: 12), change],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for one line of text, with [suggestions] to tap instead. Null when
/// the seller cancels.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  String initial = '',
  String? hint,
  TextCapitalization capitals = TextCapitalization.sentences,
  List<String> suggestions = const [],
}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: c,
              autofocus: true,
              textCapitalization: capitals,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              decoration: InputDecoration(labelText: label, hintText: hint),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            if (suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in suggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: () => Navigator.pop(ctx, s),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.cancel)),
        TextButton(
          onPressed: () => Navigator.pop(ctx, c.text),
          child: Text(S.save),
        ),
      ],
    ),
  );
}

/// Asks [question] before something is deleted. True only for "Delete".
Future<bool> askDelete(BuildContext context, String question) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.delete),
          ),
        ],
      ),
    ) ??
    false;

/// Pick a day up to [today], in the last 5 years. Null when cancelled.
Future<DateTime?> askDay(
  BuildContext context, {
  required DateTime now,
  required DateTime today,
}) async {
  final d = await showDatePicker(
    context: context,
    initialDate: DateTime(now.year, now.month, now.day),
    firstDate: DateTime(today.year - 5),
    lastDate: DateTime(today.year, today.month, today.day),
  );
  return d == null ? null : day(d.year, d.month, d.day);
}

/// Pick one of a few choices. Chips wrap onto a new line at large text
/// instead of squeezing like a SegmentedButton does.
class ChoiceWrap<T> extends StatelessWidget {
  const ChoiceWrap({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (value, label) in options)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
        ),
    ],
  );
}

/// A row with a title, a line under it and an amount. The amount sits on
/// the right while it fits and drops under the title at large text, so it
/// never squeezes the title the way ListTile.trailing does.
class AmountTile extends StatelessWidget {
  const AmountTile({
    super.key,
    required this.title,
    required this.amount,
    this.subtitle,
    this.leading,
    this.amountColour,
    this.onTap,
    this.faded = false,
  });
  final String title;
  final String amount;
  final String? subtitle;
  final Widget? leading;
  final Color? amountColour;
  final VoidCallback? onTap;
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    Text(title, style: text.bodyLarge),
                    Text(
                      amount,
                      style: text.titleMedium?.copyWith(color: amountColour),
                    ),
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).extension<MoneyColors>()!.mute,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Opacity(
      opacity: faded ? 0.55 : 1,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}

/// Shown instead of an endless spinner when saved records can't be read.
class LoadError extends StatelessWidget {
  const LoadError({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 12),
          Text(
            S.loadError,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    ),
  );
}

/// [LoadError] when [v] failed and has nothing to show; otherwise null.
Widget? loadProblem(AsyncValue<Object?> v) =>
    v.hasError && !v.hasValue ? const LoadError() : null;
