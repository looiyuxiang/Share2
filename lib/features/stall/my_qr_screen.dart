import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../data/qr_picture_repo.dart';
import '../../data/stall_repo.dart';
import '../common/fields.dart';

/// The picked file is not a picture.
class NotAPicture implements Exception {
  const NotAPicture();
}

/// Keeps a small picture as it is. A big one (a phone photo) is shrunk to
/// [maxSide] pixels on its longer side, as PNG, which keeps a QR sharp.
/// Throws [NotAPicture] when [bytes] can't be read as a picture.
Future<Uint8List> shrinkPicture(
  Uint8List bytes, {
  int maxSide = 800,
  int keepUnder = 300 * 1024,
}) async {
  final ui.ImmutableBuffer buffer;
  final ui.ImageDescriptor d;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  } catch (_) {
    throw const NotAPicture();
  }
  try {
    d = await ui.ImageDescriptor.encoded(buffer);
  } catch (_) {
    buffer.dispose();
    throw const NotAPicture();
  }
  try {
    final w = d.width, h = d.height;
    if (w <= 0 || h <= 0) throw const NotAPicture();
    if (bytes.length <= keepUnder && max(w, h) <= maxSide * 2) return bytes;
    final codec = await d.instantiateCodec(
      targetWidth: w >= h ? min(w, maxSide) : null,
      targetHeight: h > w ? min(h, maxSide) : null,
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    if (png == null) throw const NotAPicture();
    return png.buffer.asUint8List();
  } finally {
    d.dispose();
    buffer.dispose();
  }
}

/// Picks a picture and makes it ready to save. Null when the seller
/// cancels; throws [NotAPicture]. Swapped out in tests.
final qrPicturePickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(type: FileType.image);
    if (f == null) return null;
    return shrinkPicture(await f.xFile.readAsBytes());
  },
);

/// Stall → Show my QR, and Me → My QR: the seller's payment QR, big, for
/// customers to scan.
class MyQrScreen extends ConsumerStatefulWidget {
  const MyQrScreen({super.key});

  @override
  ConsumerState<MyQrScreen> createState() => _MyQrScreenState();
}

class _MyQrScreenState extends ConsumerState<MyQrScreen> {
  bool _busy = false;

  void _say(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pick() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picture = await ref.read(qrPicturePickerProvider)();
      if (picture == null) return;
      await ref.read(qrPictureRepoProvider).save(picture);
      _say(S.qrSaved);
    } on NotAPicture {
      _say(S.notAPicture);
    } catch (_) {
      _say(S.somethingWrong);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(S.removeQrAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(S.removeQrPicture),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await ref.read(qrPictureRepoProvider).remove();
    _say(S.qrRemoved);
  }

  @override
  Widget build(BuildContext context) {
    final pictureAsync = ref.watch(qrPictureProvider);
    final stallName =
        ref.watch(stallSnapshotProvider).value?.profile.stallName ?? '';
    final problem = loadProblem(pictureAsync);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(S.myQrTitle)),
      body: SafeArea(
        child:
            problem ??
            (!pictureAsync.hasValue
                ? const Center(child: CircularProgressIndicator())
                : pictureAsync.value == null
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(S.noQrYet, style: text.headlineSmall),
                              const SizedBox(height: 8),
                              Text(S.noQrHint, style: text.bodyLarge),
                              const SizedBox(height: 20),
                              MainButton(
                                label: S.addQrPicture,
                                icon: Icons.add_photo_alternate_outlined,
                                onPressed: _busy ? null : _pick,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (stallName.isNotEmpty)
                        Text(
                          stallName,
                          textAlign: TextAlign.center,
                          style: text.headlineSmall,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        S.scanToPay,
                        textAlign: TextAlign.center,
                        style: text.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 420),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            // White behind the QR in dark mode too, so it
                            // scans.
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Image.memory(
                            pictureAsync.requireValue!,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                            semanticLabel: S.myQrTitle,
                            errorBuilder: (context, error, stack) => Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                S.pictureBroken,
                                style: text.bodyLarge?.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        S.qrCheckNote,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: _busy ? null : _pick,
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text(S.changeQrPicture),
                          ),
                          TextButton.icon(
                            onPressed: _busy ? null : _remove,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text(S.removeQrPicture),
                          ),
                        ],
                      ),
                    ],
                  )),
      ),
    );
  }
}
