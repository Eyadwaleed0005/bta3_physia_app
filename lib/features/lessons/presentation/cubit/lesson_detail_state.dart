import 'package:bta3_physia/features/lessons/domain/entities/lesson_entity.dart';
import 'package:equatable/equatable.dart';

enum LessonDetailViewMode { loading, available, failure }

class LessonDetailState extends Equatable {
  const LessonDetailState({
    this.lessonIds = const <String>[],
    this.lessonIndex = 0,
    this.courseTitle = '',
    this.viewMode = LessonDetailViewMode.loading,
    this.lesson,
    this.errorMessage,
  });

  final List<String> lessonIds;
  final int lessonIndex;
  final String courseTitle;
  final LessonDetailViewMode viewMode;
  final LessonEntity? lesson;
  final String? errorMessage;

  bool get hasPrevious => lessonIndex > 0;

  bool get hasNext => lessonIndex < lessonIds.length - 1;

  int get lessonsCount => lessonIds.length;

  LessonDetailState copyWith({
    List<String>? lessonIds,
    int? lessonIndex,
    String? courseTitle,
    LessonDetailViewMode? viewMode,
    LessonEntity? lesson,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonDetailState(
      lessonIds: lessonIds ?? this.lessonIds,
      lessonIndex: lessonIndex ?? this.lessonIndex,
      courseTitle: courseTitle ?? this.courseTitle,
      viewMode: viewMode ?? this.viewMode,
      lesson: lesson ?? this.lesson,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    lessonIds,
    lessonIndex,
    courseTitle,
    viewMode,
    lesson,
    errorMessage,
  ];
}
