import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/lesson_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia/features/lesson_quiz/data/models/lesson_quiz_question_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseLessonQuizRemoteDataSource implements LessonQuizRemoteDataSource {
  const FirebaseLessonQuizRemoteDataSource({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _lessonQuestions =>
      _firestore.collection(FirestoreCollections.lessonQuestions);

  @override
  Future<List<LessonQuizQuestionModel>> getLessonQuiz({
    required String lessonId,
  }) async {
    final normalizedLessonId = lessonId.trim();

    if (normalizedLessonId.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.invalidArgument,
      );
    }

    final snapshot = await _lessonQuestions
        .where(FirestoreFields.lessonId, isEqualTo: normalizedLessonId)
        .get();

    final questions = snapshot.docs
        .map(
          (document) => LessonQuizQuestionModel.fromMap(
            documentId: document.id,
            map: document.data(),
          ),
        )
        .where((question) => question.hasValidContent)
        .toList();

    questions.sort((first, second) {
      final firstCreatedAt = first.createdAt;
      final secondCreatedAt = second.createdAt;

      if (firstCreatedAt == null && secondCreatedAt == null) {
        return first.questionId.compareTo(second.questionId);
      }

      if (firstCreatedAt == null) {
        return 1;
      }

      if (secondCreatedAt == null) {
        return -1;
      }

      final dateComparison = firstCreatedAt.compareTo(secondCreatedAt);

      if (dateComparison != 0) {
        return dateComparison;
      }

      return first.questionId.compareTo(second.questionId);
    });

    return List<LessonQuizQuestionModel>.unmodifiable(questions);
  }
}
