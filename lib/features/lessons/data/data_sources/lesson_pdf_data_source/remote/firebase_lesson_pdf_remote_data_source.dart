import 'dart:typed_data';

import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/remote/lesson_pdf_remote_data_source.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseLessonPdfRemoteDataSource implements LessonPdfRemoteDataSource {
  const FirebaseLessonPdfRemoteDataSource({required FirebaseStorage storage})
    : _storage = storage;

  final FirebaseStorage _storage;

  static const int maxPdfSizeInBytes = 25 * 1024 * 1024;

  @override
  Future<Uint8List> getPdfBytes({
    required String storagePath,
    required int fileSize,
  }) async {
    final normalizedStoragePath = storagePath.trim();

    if (normalizedStoragePath.isEmpty || fileSize <= 0) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'invalid-argument',
      );
    }

    if (fileSize > maxPdfSizeInBytes) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'file-too-large',
      );
    }

    final pdfBytes = await _storage
        .ref(normalizedStoragePath)
        .getData(maxPdfSizeInBytes);

    if (pdfBytes == null || pdfBytes.isEmpty) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'object-not-found',
      );
    }

    return pdfBytes;
  }
}
