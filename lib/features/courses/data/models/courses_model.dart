import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/courses/domain/entities/courses_entity.dart';

import 'course_model.dart';

class CoursesModel {
  const CoursesModel({
    required this.studentName,
    required this.studentEmail,
    required this.gradeName,
    required this.courses,
  });

  final String studentName;
  final String studentEmail;
  final String gradeName;
  final List<CourseModel> courses;

  CoursesEntity toEntity() {
    return CoursesEntity(
      studentName: studentName,
      studentEmail: studentEmail,
      gradeName: gradeName,
      courses: List<CourseEntity>.unmodifiable(courses),
    );
  }
}
