import 'package:bta3_physia/features/lessons/data/models/lesson_model.dart';

abstract interface class LessonsRemoteDataSource {
  Stream<List<LessonModel>> streamLessons({required String courseId});

  Future<LessonModel> getLessonById({required String lessonId});
}
