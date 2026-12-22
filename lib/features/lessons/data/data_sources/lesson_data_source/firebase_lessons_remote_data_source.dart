import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_collections.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_data_source/lessons_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/data/models/lesson_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseLessonsRemoteDataSource implements LessonsRemoteDataSource {
  const FirebaseLessonsRemoteDataSource({required FirebaseFirestore firestore})
    : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _lessonCollection =>
      _firestore.collection(FirestoreCollections.lessons);

  @override
  Stream<List<LessonModel>> streamLessons({required String courseId}) {
    final normalizedCourseId = courseId.trim();

    if (normalizedCourseId.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.invalidArgument,
      );
    }

    return _lessonCollection
        .where(FirestoreFields.courseId, isEqualTo: normalizedCourseId)
        .where(FirestoreFields.isPublished, isEqualTo: true)
        .snapshots()
        .map(_mapLessons);
  }

  List<LessonModel> _mapLessons(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final lessons = snapshot.docs
        .map(
          (document) => LessonModel.fromMap(
            documentId: document.id,
            map: document.data(),
          ),
        )
        .where((lesson) => lesson.isPublished && lesson.title.trim().isNotEmpty)
        .toList();

    lessons.sort((first, second) {
      final firstCreatedAt = first.createdAt;
      final secondCreatedAt = second.createdAt;

      if (firstCreatedAt == null && secondCreatedAt == null) {
        return first.title.compareTo(second.title);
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

      return first.title.compareTo(second.title);
    });

    return List<LessonModel>.unmodifiable(lessons);
  }

  @override
  Future<LessonModel> getLessonById({required String lessonId}) async {
    final normalizedLessonId = lessonId.trim();

    if (normalizedLessonId.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.invalidArgument,
      );
    }

    final snapshot = await _lessonCollection.doc(normalizedLessonId).get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.notFound,
      );
    }

    final lesson = LessonModel.fromMap(documentId: snapshot.id, map: data);

    if (!lesson.isPublished || lesson.title.trim().isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: FirebaseErrorCodes.notFound,
      );
    }

    return lesson;
  }
}
