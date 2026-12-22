import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:equatable/equatable.dart';

enum CourseDetailsStatus { loading, success, empty, failure }

class CourseDetailsState extends Equatable {
  const CourseDetailsState({
    this.courseStatus = CourseDetailsStatus.loading,
    this.lessonsStatus = CourseDetailsStatus.loading,
    this.course,
    this.lessons = const <LessonEntity>[],
    this.courseErrorMessage,
    this.lessonsErrorMessage,
  });

  final CourseDetailsStatus courseStatus;
  final CourseDetailsStatus lessonsStatus;
  final CourseEntity? course;
  final List<LessonEntity> lessons;
  final String? courseErrorMessage;
  final String? lessonsErrorMessage;

  bool get hasCourse => course != null;

  bool get hasLessons => lessons.isNotEmpty;

  int get lessonCount => lessons.length;

  CourseDetailsState copyWith({
    CourseDetailsStatus? courseStatus,
    CourseDetailsStatus? lessonsStatus,
    CourseEntity? course,
    List<LessonEntity>? lessons,
    String? courseErrorMessage,
    String? lessonsErrorMessage,
    bool clearCourseError = false,
    bool clearLessonsError = false,
  }) {
    return CourseDetailsState(
      courseStatus: courseStatus ?? this.courseStatus,
      lessonsStatus: lessonsStatus ?? this.lessonsStatus,
      course: course ?? this.course,
      lessons: lessons ?? this.lessons,
      courseErrorMessage: clearCourseError
          ? null
          : (courseErrorMessage ?? this.courseErrorMessage),
      lessonsErrorMessage: clearLessonsError
          ? null
          : (lessonsErrorMessage ?? this.lessonsErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    courseStatus,
    lessonsStatus,
    course,
    lessons,
    courseErrorMessage,
    lessonsErrorMessage,
  ];
}
