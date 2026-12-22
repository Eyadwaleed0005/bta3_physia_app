import 'package:bta3_physia/features/courses/domain/entities/course_entity.dart';
import 'package:equatable/equatable.dart';

enum CourseViewMode { loading, success, empty, failure }

enum CourseFilter { free, paid }

class CourseState extends Equatable {
  const CourseState({
    this.studentName = '',
    this.studentEmail = '',
    this.gradeName = '',
    this.viewMode = CourseViewMode.loading,
    this.filter = CourseFilter.free,
    this.query = '',
    this.courses = const <CourseEntity>[],
    this.errorMessage,
  });

  final String studentName;
  final String studentEmail;
  final String gradeName;
  final CourseViewMode viewMode;
  final CourseFilter filter;
  final String query;
  final List<CourseEntity> courses;
  final String? errorMessage;

  String get title => 'الكورسات';

  bool get hasCourses => courses.isNotEmpty;

  List<CourseEntity> get visibleCourses {
    final showFree = filter == CourseFilter.free;

    return courses
        .where((course) => course.isFree == showFree)
        .where((course) => course.matchesQuery(query))
        .toList(growable: false);
  }

  CourseState copyWith({
    String? studentName,
    String? studentEmail,
    String? gradeName,
    CourseViewMode? viewMode,
    CourseFilter? filter,
    String? query,
    List<CourseEntity>? courses,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CourseState(
      studentName: studentName ?? this.studentName,
      studentEmail: studentEmail ?? this.studentEmail,
      gradeName: gradeName ?? this.gradeName,
      viewMode: viewMode ?? this.viewMode,
      filter: filter ?? this.filter,
      query: query ?? this.query,
      courses: courses ?? this.courses,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    studentName,
    studentEmail,
    gradeName,
    viewMode,
    filter,
    query,
    courses,
    errorMessage,
  ];
}
