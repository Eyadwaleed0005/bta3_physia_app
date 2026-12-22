import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CourseModel extends CourseEntity {
  const CourseModel({
    required super.courseId,
    required super.lessonsId,
    required super.studentsId,
    required super.name,
    required super.description,
    required super.gradeId,
    required super.isFree,
    required super.isPublished,
    required super.isDeleting,
    required super.isEnrolled,
    super.imageUrl,
    this.createdAt,
    this.updatedAt,
  });

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory CourseModel.fromMap({
    required String documentId,
    required Map<String, dynamic> map,
    required bool isEnrolled,
  }) {
    return CourseModel(
      courseId: documentId,
      lessonsId: _readListOfString(map[FirestoreFields.lessonId]),
      studentsId: _readListOfString(map[FirestoreFields.studentId]),
      name: _readString(map[FirestoreFields.name]),
      description: _readString(map[FirestoreFields.description]),
      gradeId: _readString(map[FirestoreFields.courseGrade]),
      imageUrl: _readNullableString(map[FirestoreFields.courseImageUrl]),
      isFree: _readBool(map[FirestoreFields.courseIsFree]),
      isPublished: _readBool(map[FirestoreFields.isPublished]),
      isDeleting: _readBool(map[FirestoreFields.isDeleting]),
      isEnrolled: isEnrolled,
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

  static List<String> _readListOfString(Object? value) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .whereType<String>()
        .map((String item) => item.trim())
        .where((String item) => item.isNotEmpty)
        .toList(growable: false);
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
