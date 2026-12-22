import '../../app/saved_text.dart';
import '../../app/strings.dart';
import '../../data/bill_repo.dart';
import '../../data/database.dart';
import '../../money/sen.dart';
import '../common/fields.dart';

/// The WhatsApp message for one friend: what they had, with the working.
String personMessage(SavedBillView b, BillPersonRow p) {
  final lines = SavedBillView.workingOf(p);
  return [
    S.messageHello(p.name, b.bill.title, dayLabel(b.date, year: true)),
    for (final l in lines) '• ${workingLabel(l.label)} = ${rm(l.sen)}',
    S.messageTotal(rm(p.shareSen)),
    S.messagePay(_payerAsObject(b)),
    S.messageEnd,
  ].join('\n');
}

/// The message for the group chat: who pays back how much.
String groupMessage(SavedBillView b) => [
  '${b.bill.title} · ${dayLabel(b.date, year: true)} · ${rm(b.total)}',
  S.messagePayBack(_payerAsSubject(b)),
  for (final p in b.others)
    '• ${p.shownName}: ${rm(p.shareSen)}${p.paid ? ' (${S.messagePaid})' : ''}',
  '',
  S.messageEnd,
].join('\n');

/// You send these messages, so when you paid they say "me" and "I".
String _payerAsObject(SavedBillView b) =>
    b.payer == null ? '' : (b.payer!.isMe ? S.meAsPayee : b.payer!.name);
String _payerAsSubject(SavedBillView b) =>
    b.payer == null ? '' : (b.payer!.isMe ? S.meAsPayer : b.payer!.name);

/// Opens WhatsApp with the text ready; the seller picks the chat.
Uri whatsAppUri(String text) => Uri.https('wa.me', '/', {'text': text});
