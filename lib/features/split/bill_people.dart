import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/bill_repo.dart';
import '../common/fields.dart';
import 'bill_draft.dart';

/// Colours for people's dots. Each dot also has the person's name for
/// screen readers, so colour is never the only signal.
const _dotColours = [
  Color(0xFF6B3FA0),
  Color(0xFFD4AF37),
  Color(0xFF178A55),
  Color(0xFFC62F45),
  Color(0xFF1F6FB2),
  Color(0xFFE08A1E),
  Color(0xFF0F8C8C),
  Color(0xFF8C5A2B),
];

Color personColour(BillDraft d, String id) {
  final i = d.people.indexWhere((p) => p.id == id);
  return _dotColours[(i < 0 ? 0 : i) % _dotColours.length];
}

/// Who is tapping: each person, everyone at once, and a chip to add a friend.
class PeopleChips extends ConsumerWidget {
  const PeopleChips({super.key, required this.draft});
  final BillDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.read(billDraftProvider.notifier);
    void pick(String id) => n.update((d) => d.copyWith(tapperId: id));
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final p in draft.people)
          // One node for screen readers: the name, tap to choose, hold to
          // rename or remove.
          MergeSemantics(
            child: Semantics(
              onLongPressHint: S.renameOrRemove,
              child: GestureDetector(
                onLongPress: () => _personMenu(context, ref, p),
                child: ChoiceChip(
                  avatar: CircleAvatar(
                    backgroundColor: personColour(draft, p.id),
                  ),
                  label: Text(p.shownName),
                  selected: draft.tapperId == p.id,
                  onSelected: (_) => pick(p.id),
                ),
              ),
            ),
          ),
        if (draft.people.length > 1)
          ChoiceChip(
            avatar: const Icon(Icons.group_outlined),
            label: Text(S.everyone),
            selected: draft.tapperId == everyoneId,
            onSelected: (_) => pick(everyoneId),
          ),
        ActionChip(
          avatar: const Icon(Icons.person_add_alt),
          label: Text(S.addFriend),
          onPressed: () => _addFriend(context, ref),
        ),
      ],
    );
  }

  Future<void> _addFriend(BuildContext context, WidgetRef ref) async {
    final name = await askFriendName(context, ref, draft);
    if (name != null) {
      ref.read(billDraftProvider.notifier).update((d) => d.addPerson(name));
    }
  }

  Future<void> _personMenu(
    BuildContext context,
    WidgetRef ref,
    DraftPerson p,
  ) async {
    final n = ref.read(billDraftProvider.notifier);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(S.rename),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            if (!p.isMe)
              ListTile(
                leading: const Icon(Icons.person_remove_outlined),
                title: Text(S.remove),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == 'remove') n.update((d) => d.removePerson(p.id));
    if (choice == 'rename') {
      final name = await askText(
        context,
        title: S.rename,
        label: S.friendName,
        initial: p.shownName,
        capitals: TextCapitalization.words,
      );
      if (name != null && name.trim().isNotEmpty) {
        n.update((d) => d.renamePerson(p.id, name));
      }
    }
  }
}

/// Asks for a new friend's name, offering friends from earlier bills who are
/// not on [draft] yet. Null when nothing was typed.
Future<String?> askFriendName(
  BuildContext context,
  WidgetRef ref,
  BillDraft draft,
) async {
  final onBill = draft.people.map((p) => p.name.toLowerCase()).toSet();
  final name = await askText(
    context,
    title: S.addFriend,
    label: S.friendName,
    capitals: TextCapitalization.words,
    suggestions: ref
        .read(knownFriendsProvider)
        .where((n) => !onBill.contains(n.toLowerCase()))
        .take(8)
        .toList(),
  );
  return name == null || name.trim().isEmpty ? null : name.trim();
}

/// Who paid the whole bill: one tap on a name.
class PayerChoice extends StatelessWidget {
  const PayerChoice({super.key, required this.draft, required this.onPicked});
  final BillDraft draft;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(S.whoPaid, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      ChoiceWrap<String>(
        options: [for (final p in draft.people) (p.id, p.shownName)],
        selected: draft.payerId,
        onSelected: onPicked,
      ),
    ],
  );
}
