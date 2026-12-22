import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/lock_repo.dart';

/// Everything the app may count, and nothing else. Each one says only that a
/// thing happened. There is no place for a value on purpose: RM amounts,
/// untung/rugi, names, places and photos can't be sent from here.
///
/// The owner's dashboard reads these names. Keep docs/data-safety.md and
/// docs/privacy-policy.md in step when one is added.
enum UsageEvent {
  appOpened('app_open'),
  stallSetUp('stall_setup_done'),
  nightStarted('night_started'),
  nightPackedUp('night_packed_up'),
  stockAdded('stock_added'),
  qrAdded('qr_added'),
  calendarOpened('calendar_opened'),
  billStarted('bill_started'),
  billSaved('bill_saved'),
  scanStarted('scan_started'),
  scanFinished('scan_finished'),
  uploadStarted('upload_started'),
  uploadFinished('upload_finished'),
  backupSaved('backup_saved');

  const UsageEvent(this.key);
  final String key;
}

/// Where the counts go.
///
/// PLACEHOLDER: Firebase Analytics needs the owner's Firebase project. Until
/// then [NoSender] is used: the seller is not asked and nothing is counted.
/// To switch it on, after steps 1 to 5 in crash_report.dart:
///  1. `flutter pub add firebase_analytics`.
///  2. So nothing is collected before the seller agrees, and never the
///     advertising ID: in AndroidManifest.xml, inside `application`,
///     add three `meta-data` tags with android:value="false":
///       firebase_analytics_collection_enabled
///       google_analytics_adid_collection_enabled
///       google_analytics_default_allow_ad_personalization_signals
///  3. Return a FirebaseSender from [usageSenderProvider]: `ready` true,
///     `setCollecting` calls setAnalyticsCollectionEnabled (and
///     resetAnalyticsData when off), `send` calls logEvent(name: event.key).
///  4. Add a line about the counts to dataFacts in all three languages.
///  5. Move the "once switched on" parts of docs/data-safety.md and
///     docs/privacy-policy.md into the live text.
abstract interface class UsageSender {
  /// False until there is somewhere to send to. While false the seller is
  /// not asked and the switch in Me is hidden.
  bool get ready;

  Future<void> setCollecting(bool on);
  Future<void> send(UsageEvent event);
}

class NoSender implements UsageSender {
  const NoSender();
  @override
  bool get ready => false;
  @override
  Future<void> setCollecting(bool on) async {}
  @override
  Future<void> send(UsageEvent event) async {}
}

/// Counts only after the seller said yes.
class UsageCounter {
  UsageCounter(this._sender, this._settings);
  final UsageSender _sender;
  final LockRepo _settings;

  /// Never slows down or breaks what the seller is doing.
  void count(UsageEvent event) => unawaited(_quietly(() => _count(event)));

  /// The app opened: puts the sender in step with the saved choice first.
  void opened() => unawaited(
    _quietly(() async {
      final on = usageChoiceOf(await _settings.load()) == UsageChoice.yes;
      await _sender.setCollecting(on);
      await _count(UsageEvent.appOpened);
    }),
  );

  /// The seller answered, or used the switch in Me.
  Future<void> choose(bool yes) async {
    // Off: stop first, so nothing slips out while the choice is saved.
    if (!yes) await _quietly(() => _sender.setCollecting(false));
    await _settings.setUsageChoice(yes ? UsageChoice.yes : UsageChoice.no);
    if (yes) opened();
  }

  Future<void> _count(UsageEvent event) async {
    if (usageChoiceOf(await _settings.load()) != UsageChoice.yes) return;
    await _sender.send(event);
  }

  Future<void> _quietly(Future<void> Function() job) async {
    if (!_sender.ready) return;
    try {
      await job();
    } catch (e) {
      debugPrint('Usage count failed: $e');
    }
  }
}

final usageSenderProvider = Provider<UsageSender>((ref) => const NoSender());

final usageProvider = Provider<UsageCounter>(
  (ref) =>
      UsageCounter(ref.watch(usageSenderProvider), ref.watch(lockRepoProvider)),
);
