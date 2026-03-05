import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

/// Handles uploading/deleting writing photos in Firebase Storage.
class StorageService {
  static final _storage = FirebaseStorage.instance;

  // ── UPLOAD WRITING PHOTO ───────────────────────────
  static Future<String> uploadWritingPhoto({
    required String childId,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final ref = _storage
        .ref()
        .child('writingPhotos')
        .child(childId)
        .child('${DateTime.now().millisecondsSinceEpoch}_$fileName');

    final uploadTask = await ref.putData(
      imageBytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await uploadTask.ref.getDownloadURL();
  }

  // ── DELETE WRITING PHOTO ───────────────────────────
  static Future<void> deleteWritingPhoto(String downloadUrl) async {
    final ref = _storage.refFromURL(downloadUrl);
    await ref.delete();
  }
}
