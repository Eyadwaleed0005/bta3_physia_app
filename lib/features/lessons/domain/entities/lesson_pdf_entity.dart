import 'dart:typed_data';

enum LessonPdfSource { cache, staleCache, firebaseStorage }

class LessonPdfEntity {
  const LessonPdfEntity({required this.bytes, required this.source});

  final Uint8List bytes;
  final LessonPdfSource source;
}
