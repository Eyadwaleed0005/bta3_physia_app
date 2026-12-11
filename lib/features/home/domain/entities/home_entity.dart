import 'package:bta3_physia/features/grades/domain/entities/grade_entity.dart';

typedef OnHomeHeaderChanged = void Function({
  String? studentName,
  GradeEntity? grade,
});

class HomeEntity {
  const HomeEntity({
    required this.studentName,
    required this.grade,
    this.liveSession,
    this.latestCourse,
  });

  final String? studentName;
  final GradeEntity? grade;
  final HomeLiveSessionEntity? liveSession;
  final HomeCoursePreviewEntity? latestCourse;
}

class HomeLiveSessionEntity {
  const HomeLiveSessionEntity({required this.joinUrl, this.title});

  final Uri joinUrl;
  final String? title;
}

class HomeCoursePreviewEntity {
  const HomeCoursePreviewEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.isFree,
    this.coverPath,
  });

  final String id;
  final String title;
  final String description;
  final bool isFree;
  final String? coverPath;
}
