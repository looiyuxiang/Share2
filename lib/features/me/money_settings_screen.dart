import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/money_repo.dart';
import '../../money/sen.dart';
import '../../money/spending.dart';
import '../common/fields.dart';
import '../money/money_book.dart';

/// Daily spending limit (empty = worked out from income) and the income
/// that makes a green salary day.
class MoneySettingsScreen extends ConsumerStatefulWidget {
  const MoneySettingsScreen({super.key});

  @override
  ConsumerState<MoneySettingsScreen> createState() =>
      _MoneySettingsScreenState();
}

class _MoneySettingsScreenState extends ConsumerState<MoneySettingsScreen> {
  final _form = GlobalKey<FormState>();
  final _limit = TextEditingController();
  final _salary = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _limit.dispose();
    _salary.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final own = senOf(_limit);
    final salary = senOf(_salary);
    await ref
        .read(moneyRepoProvider)
        .saveSettings(
          MoneySettings(
            ownLimitSen: own > 0 ? own : null,
            salaryThresholdSen: salary > 0 ? salary : defaultSalaryThreshold,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(moneySettingsProvider).value;
    final book = ref.watch(moneyBookProvider).value;
    if (settings != null && !_filled) {
      _filled = true;
      final own = settings.ownLimitSen;
      _limit.text = own == null ? '' : senText(own);
      _salary.text = senText(settings.salaryThresholdSen);
    }
    // What the limit would be on auto, for the hint.
    final auto = book == null
        ? null
        : dailyLimit(
            book.txs,
            salaryThreshold: book.settings.salaryThresholdSen,
          );
    return Scaffold(
      appBar: AppBar(title: const Text(S.moneySettings)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              MoneyField(
                controller: _limit,
                label: S.ownLimit,
                helper: book == null
                    ? null
                    : S.ownLimitHint(rm(book.limit.sen), book.limit.working),
              ),
              if (auto != null) ...[
                const SizedBox(height: 4),
                Working('Auto: ${rm(auto.sen)} = ${auto.working}.'),
              ],
              const SizedBox(height: 16),
              MoneyField(
                controller: _salary,
                label: S.salaryThreshold,
                required: true,
              ),
              const SizedBox(height: 24),
              MainButton(label: S.save, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
