import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../money/allocate.dart';
import '../../money/sen.dart';
import '../../money/split_bill.dart';
import '../common/fields.dart';
import 'bill_draft.dart';
import 'bill_people.dart';

/// "RM20.00 ÷ 3 people = RM6.66 to RM6.67 each".
String equalShareWorking(int totalSen, int people) {
  final parts = allocate(totalSen, List.filled(people, 1))..sort();
  final each = parts.first == parts.last
      ? rm(parts.first)
      : S.amountRange(rm(parts.first), rm(parts.last));
  return S.equalShare(rm(totalSen), people, each);
}

/// The working of one share, line by line, with the total under it.
class ShareLines extends StatelessWidget {
  const ShareLines(this.lines, {super.key});
  final List<WorkLine> lines;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final l in lines) LabelValue(workingLabel(l.label), rm(l.sen)),
        if (lines.length > 1) ...[
          const Divider(height: 12),
          LabelValue(
            S.total,
            rm(lines.fold(0, (a, l) => a + l.sen)),
            style: text.titleMedium,
          ),
        ],
      ],
    );
  }
}

/// Name chips to tick, with a chip to add a friend at the end.
class SharerChips extends StatelessWidget {
  const SharerChips({
    super.key,
    required this.draft,
    required this.ticked,
    required this.onToggle,
    required this.onAddFriend,
    this.suggestions = const [],
    this.onSuggestion,
  });

  final BillDraft draft;
  final Set<String> ticked;
  final ValueChanged<String> onToggle;
  final VoidCallback onAddFriend;

  /// Friends from earlier bills who are not on this one: one tap adds them.
  final List<String> suggestions;
  final ValueChanged<String>? onSuggestion;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final p in draft.people)
        FilterChip(
          avatar: CircleAvatar(backgroundColor: personColour(draft, p.id)),
          label: Text(p.shownName),
          selected: ticked.contains(p.id),
          onSelected: (_) => onToggle(p.id),
        ),
      for (final name in suggestions)
        FilterChip(
          label: Text(name),
          selected: false,
          onSelected: (_) => onSuggestion?.call(name),
        ),
      ActionChip(
        avatar: const Icon(Icons.person_add_alt),
        label: Text(S.addFriend),
        onPressed: onAddFriend,
      ),
    ],
  );
}

/// Pick who shared [item], all at once. Everyone starts ticked.
Future<void> showShareSheet(BuildContext context, DraftItem item) =>
    showFormSheet<void>(context, (_) => _ShareForm(item: item));

class _ShareForm extends ConsumerStatefulWidget {
  const _ShareForm({required this.item});
  final DraftItem item;

  @override
  ConsumerState<_ShareForm> createState() => _ShareFormState();
}

class _ShareFormState extends ConsumerState<_ShareForm> {
  late final Set<String> _ticked = {
    // Already shared: keep who was picked. Otherwise start with everyone.
    if (widget.item.shared && widget.item.taps.isNotEmpty)
      ...widget.item.taps
    else
      for (final p in ref.read(billDraftProvider).people) p.id,
  };

  Future<void> _addFriend() async {
    final name = await askFriendName(context, ref, ref.read(billDraftProvider));
    if (name == null || !mounted) return;
    ref
        .read(billDraftProvider.notifier)
        // Adding someone here must not change whose turn it is to tap.
        .update((d) => d.addPerson(name).copyWith(tapperId: d.tapperId));
    setState(() => _ticked.add(ref.read(billDraftProvider).people.last.id));
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(billDraftProvider);
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.whoShared(item.name),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        SharerChips(
          draft: d,
          ticked: _ticked,
          onToggle: (id) => setState(
            () => _ticked.contains(id) ? _ticked.remove(id) : _ticked.add(id),
          ),
          onAddFriend: _addFriend,
        ),
        const SizedBox(height: 16),
        Working(
          _ticked.isEmpty
              ? S.tickWhoShared
              : equalShareWorking(item.totalSen, _ticked.length),
        ),
        if (d.split.service + d.split.sst > 0) Working(S.chargesAfter),
        const SizedBox(height: 16),
        MainButton(
          label: S.done,
          onPressed: _ticked.isEmpty
              ? null
              : () {
                  ref
                      .read(billDraftProvider.notifier)
                      .update((d) => d.shareItem(item.id, _ticked));
                  Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}
