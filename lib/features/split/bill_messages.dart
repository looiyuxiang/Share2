import '../../data/bill_repo.dart';
import '../../data/database.dart';
import '../../money/sen.dart';
import '../common/fields.dart';

/// The WhatsApp message for one friend: what they had, with the working.
String personMessage(SavedBillView b, BillPersonRow p) {
  final lines = SavedBillView.workingOf(p);
  return [
    'Hi ${p.name}! Your share for ${b.bill.title} (${dayLabel(b.date, year: true)}):',
    for (final l in lines) '• ${l.label} = ${rm(l.sen)}',
    'Total: ${rm(p.shareSen)}',
    'Please pay ${_payerAsObject(b)}. Thanks!',
    '— split with Share2 Money',
  ].join('\n');
}

/// The message for the group chat: who pays back how much.
String groupMessage(SavedBillView b) => [
  '${b.bill.title} · ${dayLabel(b.date, year: true)} · ${rm(b.total)}',
  '${_payerAsSubject(b)} paid. Please pay back:',
  for (final p in b.others)
    '• ${p.name}: ${rm(p.shareSen)}${p.paid ? ' (paid)' : ''}',
  '',
  '— split with Share2 Money',
].join('\n');

/// You send these messages, so when you paid they say "me" and "I".
String _payerAsObject(SavedBillView b) =>
    b.payer == null ? '' : (b.payer!.isMe ? 'me' : b.payer!.name);
String _payerAsSubject(SavedBillView b) =>
    b.payer == null ? '' : (b.payer!.isMe ? 'I' : b.payer!.name);

/// Opens WhatsApp with the text ready; the seller picks the chat.
Uri whatsAppUri(String text) => Uri.https('wa.me', '/', {'text': text});
