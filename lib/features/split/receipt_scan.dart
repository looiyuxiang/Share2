import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/strings.dart';
import '../../import/receipt_parser.dart';
import 'bill_draft.dart';

/// Where the receipt photo comes from.
enum ReceiptSource { camera, gallery }

/// Takes or picks a photo and reads its text on the phone. Behind an
/// interface so tests never open the camera.
abstract class ReceiptReader {
  /// The text pieces on the photo, or null if the seller cancelled.
  Future<List<ReceiptPiece>?> read(ReceiptSource source);
}

/// The real one: the phone's camera or gallery, then Google ML Kit's
/// on-device Latin text reader. Free, works offline, the photo never
/// leaves the phone and is deleted after reading.
class PhoneReceiptReader implements ReceiptReader {
  @override
  Future<List<ReceiptPiece>?> read(ReceiptSource source) async {
    final photo = await ImagePicker().pickImage(
      source: source == ReceiptSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      // Big enough for small receipt print, small enough for a low-end phone.
      maxWidth: 2000,
      maxHeight: 3000,
      imageQuality: 90,
    );
    if (photo == null) return null;
    final reader = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final text = await reader.processImage(
        InputImage.fromFilePath(photo.path),
      );
      return [
        for (final b in text.blocks)
          for (final l in b.lines)
            ReceiptPiece(
              l.text,
              left: l.boundingBox.left,
              top: l.boundingBox.top,
              right: l.boundingBox.right,
              bottom: l.boundingBox.bottom,
            ),
      ];
    } finally {
      await reader.close();
      try {
        await File(photo.path).delete();
      } catch (e) {
        debugPrint('Could not delete the receipt photo: $e');
      }
    }
  }
}

final receiptReaderProvider = Provider<ReceiptReader>(
  (ref) => PhoneReceiptReader(),
);

/// Scans a receipt into the bill being split. Keeps the friends already
/// added. Says what happened in a snackbar. Returns true if items were
/// found.
Future<bool> scanReceiptInto(
  BuildContext context,
  WidgetRef ref,
  ReceiptSource source,
) async {
  final messenger = ScaffoldMessenger.of(context);
  List<ReceiptPiece>? pieces;
  try {
    pieces = await ref.read(receiptReaderProvider).read(source);
  } catch (e) {
    debugPrint('Receipt scan failed: $e');
    messenger.showSnackBar(const SnackBar(content: Text(S.scanFailed)));
    return false;
  }
  if (pieces == null) return false; // cancelled
  final read = parseReceipt(rowsOf(pieces));
  if (read.items.isEmpty) {
    messenger.showSnackBar(const SnackBar(content: Text(S.scanFailed)));
    return false;
  }
  final n = ref.read(billDraftProvider.notifier);
  n.set(withReceipt(ref.read(billDraftProvider), read));
  messenger.showSnackBar(
    SnackBar(content: Text(S.scanFound(read.items.length))),
  );
  return true;
}

/// "Scan receipt" with a camera or gallery choice.
Future<ReceiptSource?> pickReceiptSource(BuildContext context) =>
    showModalBottomSheet<ReceiptSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text(S.scanCamera),
              onTap: () => Navigator.pop(ctx, ReceiptSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(S.scanGallery),
              onTap: () => Navigator.pop(ctx, ReceiptSource.gallery),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(S.scanPrivacy),
            ),
          ],
        ),
      ),
    );
