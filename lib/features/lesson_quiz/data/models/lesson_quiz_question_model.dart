import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LessonQuizQuestionModel extends LessonQuizQuestionEntity {
  const LessonQuizQuestionModel({
    required super.questionId,
    required super.lessonId,
    required super.questionText,
    required super.degree,
    required super.choices,
    super.correctChoiceIndex,
    super.imageUrl,
    super.createdAt,
  });

  factory LessonQuizQuestionModel.fromMap({
    required String documentId,
    required Map<String, dynamic> map,
  }) {
    return LessonQuizQuestionModel(
      questionId: documentId,
      lessonId: _readString(map[FirestoreFields.lessonId]),
      questionText: _readString(map[FirestoreFields.questionText]),
      degree: _readInt(map[FirestoreFields.questionScore]),
      choices: List<String>.unmodifiable([
        _readString(map[FirestoreFields.option1]),
        _readString(map[FirestoreFields.option2]),
        _readString(map[FirestoreFields.option3]),
        _readString(map[FirestoreFields.option4]),
      ]),
      correctChoiceIndex: _readNullableChoiceIndex(
        map[FirestoreFields.correctOption],
      ),
      imageUrl: _readNullableString(map[FirestoreFields.questionImageUrl]),
      createdAt: _readDateTime(map[FirestoreFields.createdAt]),
    );
  }

  bool get hasValidContent {
    return questionText.trim().isNotEmpty &&
        choices.any((choice) => choice.trim().isNotEmpty);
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

  static int _readInt(Object? value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value.trim()) ?? 0;
    }

    return 0;
  }

  static int? _readNullableChoiceIndex(Object? value) {
    final index = value is int
        ? value
        : value is num
        ? value.toInt()
        : value is String
        ? int.tryParse(value.trim())
        : null;

    if (index == null || index < 0 || index > 3) {
      return null;
    }

    return index;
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
