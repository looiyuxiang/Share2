import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/strings.dart';
import '../../import/ocr.dart';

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

/// Takes or picks a photo and reads its text as printed rows, with a
/// "Reading the photo…" note while it works. Null when the seller cancels
/// or the photo can't be read (then it says so).
Future<List<String>?> readPhotoRows(
  BuildContext context,
  WidgetRef ref,
  PhotoFrom from,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  String? path;
  try {
    path = await ref.read(photoPickerProvider)(from);
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text(S.photoFailed)));
    return null;
  }
  if (path == null || !context.mounted) return null;
  // Closed in the finally below, once the text is read.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(child: Text(S.readingPhoto)),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return rowsOf(await ref.read(textReaderProvider)(path));
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text(S.photoFailed)));
    return null;
  } finally {
    navigator.pop();
  }
}
