import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/reminders.dart';
import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/lock_repo.dart';
import '../../data/stall_repo.dart';
import '../../money/jadual.dart';
import '../common/bottom_action.dart';
import '../common/fields.dart';

class _PlaceRow {
  _PlaceRow({
    this.id,
    String name = '',
    int fee = 0,
    this.days = 0,
    this.closesAt,
  }) : name = TextEditingController(text: name),
       fee = TextEditingController(text: fee == 0 ? '' : senText(fee));
  final int? id;
  final TextEditingController name;
  final TextEditingController fee;
  int days;
  int? closesAt;
  void dispose() {
    name.dispose();
    fee.dispose();
  }
}

/// Stall name, product, and places with their stall fees.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _product = TextEditingController();
  final _places = <_PlaceRow>[];
  bool _loaded = false;
  bool _saving = false;

  /// The seller set a closing time this visit while the reminder was off
  /// and they had not touched its switch: turn it on (asking Android) once
  /// that place also has a day. Without this, the switch at the bottom was
  /// easy to miss, so no reminder was ever set.
  bool _remindWhenReady = false;
  bool _switchTouched = false;

  @override
  void dispose() {
    _name.dispose();
    _product.dispose();
    for (final p in _places) {
      p.dispose();
    }
    super.dispose();
  }

  void _fill(StallSnapshot s) {
    _loaded = true;
    _name.text = s.profile.stallName;
    _product.text = s.profile.product;
    for (final p in s.activePlaces) {
      _places.add(
        _PlaceRow(
          id: p.id,
          name: p.name,
          fee: p.feeSen,
          days: p.days,
          closesAt: p.closesAt,
        ),
      );
    }
    if (_places.isEmpty) _places.add(_PlaceRow());
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    await ref
        .read(stallRepoProvider)
        .saveSetup(
          stallName: _name.text,
          product: _product.text,
          places: [
            for (final p in _places)
              PlaceDraft(
                id: p.id,
                name: p.name.text,
                feeSen: senOf(p.fee),
                days: p.days,
                closesAt: p.closesAt,
              ),
          ],
        );
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.stallSetUp);
    context.pop();
  }

  Future<void> _pickClosing(_PlaceRow p) async {
    // Otherwise the keyboard comes back on the last box after the picker.
    FocusScope.of(context).unfocus();
    final now = p.closesAt ?? 23 * 60;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60 % 24, minute: now % 60),
      helpText: S.closesAt,
    );
    if (t == null || !mounted) return;
    setState(() => p.closesAt = t.hour * 60 + t.minute);
    if (!_switchTouched && !_reminderOn) _remindWhenReady = true;
    await _remindIfReady();
  }

  void _toggleDay(_PlaceRow p, int weekday) {
    setState(() => p.days = toggleWeekday(p.days, weekday));
    _remindIfReady();
  }

  Future<void> _remindIfReady() async {
    if (!_remindWhenReady || !_hasJadual) return;
    _remindWhenReady = false;
    await _setReminder(true);
  }

  bool get _reminderOn =>
      ref.read(deviceSettingsProvider).value?.closingReminder ?? false;

  bool get _hasJadual => _places.any((p) => p.days != 0 && p.closesAt != null);

  void _onSwitch(bool on) {
    _switchTouched = true;
    _remindWhenReady = false;
    _setReminder(on);
  }

  Future<void> _setReminder(bool on) async {
    if (kIsWeb) return; // Nothing to ring when the page is closed.
    final messenger = ScaffoldMessenger.of(context);
    final settings = ref.read(lockRepoProvider);
    final reminders = ref.read(reminderSchedulerProvider);
    if (on) {
      if (!_hasJadual) {
        messenger.showSnackBar(
          SnackBar(content: Text(S.closingReminderNeedsJadual)),
        );
        return;
      }
      final allowed = await reminders.askPermission();
      if (!allowed) {
        messenger.showSnackBar(SnackBar(content: Text(S.reminderOff)));
        return;
      }
      // The reminder works either way; this only makes it ring on time. Asked
      // before it is set, so it is set with the answer.
      if (!await reminders.ringsOnTime() &&
          mounted &&
          await _askOnTime(context)) {
        await reminders.openAlarmPage();
      }
    }
    await settings.setClosingReminder(on);
  }

  /// Says why, before Android's own page opens.
  Future<bool> _askOnTime(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(S.onTimeAsk),
          content: Text(S.onTimeWhy),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.notNow),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.openSettings),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final snap = ref.watch(stallSnapshotProvider);
    if (!_loaded && snap.hasValue) _fill(snap.requireValue);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(S.setupTitle)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              // Not a lazy list: every field stays built, so Save checks the
              // stall name even when it is scrolled out of sight.
              child: BottomActionPage(
                action: MainButton(
                  label: S.save,
                  onPressed: _saving ? null : _save,
                ),
                groups: [
                  [
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: S.stallNameLabel,
                        border: const OutlineInputBorder(),
                      ),
                      autovalidateMode: recheckAfterError,
                      validator: (v) =>
                          (v ?? '').trim().isEmpty ? S.needStallName : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _product,
                      decoration: InputDecoration(
                        labelText: S.productLabel,
                        hintText: S.productHint,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(S.placesTitle, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(S.placesHint, style: text.bodyMedium),
                    const SizedBox(height: 12),
                    for (final (i, p) in _places.indexed) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    TextFormField(
                                      controller: p.name,
                                      textCapitalization:
                                          TextCapitalization.words,
                                      decoration: InputDecoration(
                                        labelText: S.placeName,
                                        border: const OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    MoneyField(
                                      controller: p.fee,
                                      label: S.stallFee,
                                    ),
                                    const SizedBox(height: 12),
                                    _JadualFields(
                                      days: p.days,
                                      closesAt: p.closesAt,
                                      onDay: (w) => _toggleDay(p, w),
                                      onPickClosing: () => _pickClosing(p),
                                      onClearClosing: () =>
                                          setState(() => p.closesAt = null),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: S.removePlace,
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() {
                                  _places.removeAt(i).dispose();
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () =>
                            setState(() => _places.add(_PlaceRow())),
                        icon: const Icon(Icons.add),
                        label: Text(S.addPlace),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!kIsWeb)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(S.closingReminder),
                        subtitle: Text(S.closingReminderHelp),
                        value:
                            ref
                                .watch(deviceSettingsProvider)
                                .value
                                ?.closingReminder ??
                            false,
                        onChanged: _onSwitch,
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Jadual days and closing time for one place.
class _JadualFields extends StatelessWidget {
  const _JadualFields({
    required this.days,
    required this.closesAt,
    required this.onDay,
    required this.onPickClosing,
    required this.onClearClosing,
  });
  final int days;
  final int? closesAt;
  final void Function(int weekday) onDay;
  final VoidCallback onPickClosing;
  final VoidCallback onClearClosing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.jadualDays, style: text.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var w = DateTime.monday; w <= DateTime.sunday; w++)
              FilterChip(
                label: Text(S.weekdayShort[w - 1]),
                tooltip: S.weekdayLong[w - 1],
                selected: sellsOn(days, w),
                showCheckmark: false,
                onSelected: (_) => onDay(w),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: onPickClosing,
              icon: const Icon(Icons.schedule),
              label: Text(
                closesAt == null
                    ? S.setClosing
                    : '${S.closesAt} ${clockText(closesAt!)}',
              ),
            ),
            if (closesAt != null)
              TextButton(
                onPressed: onClearClosing,
                child: Text(S.clearClosing),
              ),
          ],
        ),
      ],
    );
  }
}
