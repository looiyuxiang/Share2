import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/strings.dart';
import '../../import/ocr.dart';

/// ML Kit reads photos on a phone only, not in a browser.
final canReadPhotosProvider = Provider<bool>((ref) => !kIsWeb);

enum PhotoFrom { camera, gallery }

/// Takes or picks a photo; its file path, or null when the seller cancels.
/// Big photos are made smaller first, which is quicker to read on a
/// low-end phone. Swapped out in tests.
final photoPickerProvider = Provider<Future<String?> Function(PhotoFrom)>(
  (ref) => (from) async {
    final x = await ImagePicker().pickImage(
      source: from == PhotoFrom.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 90,
    );
    return x?.path;
  },
);

/// Picks several photos from the gallery (screenshots). Empty when the
/// seller cancels. Swapped out in tests.
final photosPickerProvider = Provider<Future<List<String>> Function()>(
  (ref) => () async {
    final xs = await ImagePicker().pickMultiImage(
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 90,
    );
    return [for (final x in xs) x.path];
  },
);

/// Reads the text in a photo, on the phone (ML Kit, Latin script: BM and
/// English). Nothing is sent anywhere. Swapped out in tests.
final textReaderProvider = Provider<Future<List<OcrLine>> Function(String)>(
  (ref) => (path) async {
    final reader = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await reader.processImage(InputImage.fromFilePath(path));
      return [
        for (final b in text.blocks)
          for (final l in b.lines)
            OcrLine(
              l.text,
              l.boundingBox.left,
              l.boundingBox.top,
              l.boundingBox.right,
              l.boundingBox.bottom,
            ),
      ];
    } finally {
      await reader.close();
    }
  },
);

/// Runs [job] with a "Reading the photo…" note on screen. Null when it
/// fails (then it says so).
Future<T?> whileReading<T>(
  BuildContext context,
  Future<T> Function() job,
) async {
  final messenger = ScaffoldMessenger.of(context);
  // showDialog uses the root navigator; inside a tab, Navigator.of would
  // be the tab's own and close the screen instead of the note.
  final navigator = Navigator.of(context, rootNavigator: true);
  // Closed in the finally below, once the text is read.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(S.readingPhoto)),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return await job();
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(S.photoFailed)));
    return null;
  } finally {
    navigator.pop();
  }
}

/// Takes or picks a photo and reads its text as printed rows, with a
/// "Reading the photo…" note while it works. Null when the seller cancels
/// or the photo can't be read (then it says so).
Future<List<String>?> readPhotoRows(
  BuildContext context,
  WidgetRef ref,
  PhotoFrom from,
) async {
  final messenger = ScaffoldMessenger.of(context);
  String? path;
  try {
    path = await ref.read(photoPickerProvider)(from);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(S.photoFailed)));
    return null;
  }
  if (path == null || !context.mounted) return null;
  final read = ref.read(textReaderProvider);
  return whileReading(context, () async => rowsOf(await read(path!)));
}
