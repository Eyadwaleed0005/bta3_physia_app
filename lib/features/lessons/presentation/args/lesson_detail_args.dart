class LessonDetailArgs {
  const LessonDetailArgs({
    required this.lessonIds,
    required this.lessonIndex,
    required this.courseTitle,
  });

  final List<String> lessonIds;
  final int lessonIndex;
  final String courseTitle;
}
