import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {
  const CourseEntity({
    required this.courseId,
    required this.lessonsId,
    required this.studentsId,
    required this.name,
    required this.description,
    required this.gradeId,
    required this.isFree,
    required this.isPublished,
    required this.isDeleting,
    required this.isEnrolled,
    this.imageUrl,
  });

  final String courseId;
  final List<String> lessonsId;
  final List<String> studentsId;
  final String name;
  final String description;
  final String gradeId;
  final String? imageUrl;
  final bool isFree;
  final bool isPublished;
  final bool isDeleting;
  final bool isEnrolled;

  bool get canOpen => isFree || isEnrolled;

  bool get isPaid => !isFree;

  bool get hasLessons => lessonsId.isNotEmpty;

  int get lessonCount => lessonsId.length;

  bool isEnrolledBy(String studentId) {
    final normalizedStudentId = studentId.trim();

    if (normalizedStudentId.isEmpty) {
      return isEnrolled;
    }

    return isEnrolled || studentsId.contains(normalizedStudentId);
  }

  bool matchesQuery(String query) {
    final normalizedQuery = query.trim();

    if (normalizedQuery.isEmpty) {
      return true;
    }

    return name.contains(normalizedQuery) ||
        description.contains(normalizedQuery);
  }

  @override
  List<Object?> get props => [
    courseId,
    lessonsId,
    studentsId,
    name,
    description,
    gradeId,
    imageUrl,
    isFree,
    isPublished,
    isDeleting,
    isEnrolled,
  ];
}
