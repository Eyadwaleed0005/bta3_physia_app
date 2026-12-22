import 'package:equatable/equatable.dart';

import 'course_entity.dart';

class CoursesEntity extends Equatable {
  const CoursesEntity({
    required this.studentName,
    required this.studentEmail,
    required this.gradeName,
    required this.courses,
  });

  // for whatsapp message
  final String studentName;
  final String studentEmail;
  final String gradeName;
  //
  final List<CourseEntity> courses;

  @override
  List<Object?> get props => [studentName, studentEmail, gradeName, courses];
}
