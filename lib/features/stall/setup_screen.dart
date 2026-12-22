import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/strings.dart';
import '../../app/usage.dart';
import '../../data/stall_repo.dart';
import '../common/fields.dart';

class _PlaceRow {
  _PlaceRow({this.id, String name = '', int fee = 0})
    : name = TextEditingController(text: name),
      fee = TextEditingController(text: fee == 0 ? '' : senText(fee));
  final int? id;
  final TextEditingController name;
  final TextEditingController fee;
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
      _places.add(_PlaceRow(id: p.id, name: p.name, fee: p.feeSen));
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
              PlaceDraft(id: p.id, name: p.name.text, feeSen: senOf(p.fee)),
          ],
        );
    if (!mounted) return;
    ref.read(usageProvider).count(UsageEvent.stallSetUp);
    context.pop();
  }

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
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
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
                      onPressed: () => setState(() => _places.add(_PlaceRow())),
                      icon: const Icon(Icons.add),
                      label: Text(S.addPlace),
                    ),
                  ),
                  const SizedBox(height: 20),
                  MainButton(label: S.save, onPressed: _saving ? null : _save),
                ],
              ),
            ),
    );
  }
}
