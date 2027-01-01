import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/strings.dart';
import '../../data/backup.dart';
import '../../data/database.dart';
import '../../online/online_saver.dart';
import '../online/sign_in_form.dart';
import '../../online/online_api.dart';

/// PLACEHOLDER: the public web page of docs/privacy-policy.md, once it is
/// online. While empty, the link is not shown.
const privacyPolicyUrl = '';

/// Me → Your data: where the records are, the privacy policy, and deleting
/// every record.
class YourDataScreen extends ConsumerStatefulWidget {
  const YourDataScreen({super.key});

  @override
  ConsumerState<YourDataScreen> createState() => _YourDataScreenState();
}

class _YourDataScreenState extends ConsumerState<YourDataScreen> {
  bool _busy = false;

  Future<void> _deleteAll() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          ref.read(canSaveOnlineProvider) ? S.deleteAllAskWeb : S.deleteAllAsk,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.deleteEverything),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      if (ref.read(canSaveOnlineProvider)) {
        // Online first: if that fails, nothing is deleted anywhere.
        await ref
            .read(onlineSaverProvider.notifier)
            .alone(
              (r) async => await r.account() == null
                  ? deleteAllRecords(r.db)
                  : r.deleteRecords(),
            );
      } else {
        await deleteAllRecords(ref.read(databaseProvider));
      }
      messenger.showSnackBar(SnackBar(content: Text(S.allDeleted)));
    } on OnlineException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(onlineProblemText(e.problem))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(S.somethingWrong)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final error = Theme.of(context).colorScheme.error;
    final web = ref.watch(canSaveOnlineProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.yourData)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final f in web ? S.dataFactsWeb : S.dataFacts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2, right: 12),
                              child: Icon(Icons.check_circle_outline),
                            ),
                            Expanded(child: Text(f, style: text.bodyLarge)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (privacyPolicyUrl.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.policy_outlined),
                  title: Text(S.privacyPolicy),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => launchUrl(
                    Uri.parse(privacyPolicyUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: Icon(Icons.delete_forever_outlined, color: error),
                title: Text(S.deleteAll),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    web ? S.deleteAllWhyWeb : S.deleteAllWhy,
                    style: text.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: error,
                      side: BorderSide(color: error),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _busy ? null : _deleteAll,
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(S.deleteAll),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
