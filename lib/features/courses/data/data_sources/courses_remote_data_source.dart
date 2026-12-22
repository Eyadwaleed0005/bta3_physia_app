import 'package:bta3_physia/features/courses/data/models/course_model.dart';
import 'package:bta3_physia/features/courses/data/models/courses_model.dart';

abstract interface class CoursesRemoteDataSource {
  Stream<CoursesModel> streamCourses();

  Future<CourseModel> getCourseById({required String courseId});
}
