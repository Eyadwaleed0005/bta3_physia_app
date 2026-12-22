import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LessonModel extends LessonEntity {
  const LessonModel({
    required super.lessonId,
    required super.title,
    required super.description,
    required super.isPublished,
    super.courseId,
    super.youtubeUrl,
    super.pdfFileName,
    super.pdfFileSize,
    super.pdfStoragePath,
    super.createdAt,
    super.updatedAt,
  });

  factory LessonModel.fromMap({
    required String documentId,
    required Map<String, dynamic> map,
  }) {
    return LessonModel(
      lessonId: documentId,
      courseId: _readNullableString(map[FirestoreFields.courseId]),
      title: _readString(map[FirestoreFields.title]),
      description: _readString(map[FirestoreFields.description]),
      youtubeUrl: _readNullableString(map[FirestoreFields.youtubeUrl]) ?? '',
      pdfFileName: _readNullableString(map[FirestoreFields.pdfFileName]),
      pdfFileSize: _readNullablePositiveInt(map[FirestoreFields.pdfFileSize]),
      pdfStoragePath: _readNullableString(map[FirestoreFields.pdfStoragePath]),
      isPublished: _readBool(map[FirestoreFields.isPublished]),
      createdAt: _readDateTime(map[FirestoreFields.createdAt]),
      updatedAt: _readDateTime(map[FirestoreFields.updatedAt]),
    );
  }

  static String _readString(Object? value) {
    return value is String ? value.trim() : '';
  }

  static String? _readNullableString(Object? value) {
    if (value is! String) {
      return null;
    }

    final normalizedValue = value.trim();

    return normalizedValue.isEmpty ? null : normalizedValue;
  }

  static int? _readNullablePositiveInt(Object? value) {
    final intValue = value is int
        ? value
        : value is num
        ? value.toInt()
        : null;

    if (intValue == null || intValue <= 0) {
      return null;
    }

    return intValue;
  }

  static bool _readBool(Object? value) {
    return value is bool ? value : false;
  }

  static DateTime? _readDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
