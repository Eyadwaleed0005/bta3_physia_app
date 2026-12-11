import 'package:bta3_physia/features/grades/data/models/grade_model.dart';

import '../../domain/entities/home_entity.dart';

class HomeModel {
  const HomeModel({
    required this.studentName,
    required this.grade,
    this.liveSession,
    this.latestCourse,
  });

  final String? studentName;
  final GradeModel? grade;
  final HomeLiveSessionModel? liveSession;
  final HomeCoursePreviewModel? latestCourse;

  HomeEntity toEntity() {
    return HomeEntity(
      studentName: studentName,
      grade: grade,
      liveSession: liveSession?.toEntity(),
      latestCourse: latestCourse?.toEntity(),
    );
  }
}

class HomeLiveSessionModel {
  const HomeLiveSessionModel({required this.joinUrl, this.title});

  final Uri joinUrl;
  final String? title;

  HomeLiveSessionEntity toEntity() {
    return HomeLiveSessionEntity(joinUrl: joinUrl, title: title);
  }
}

class HomeCoursePreviewModel {
  const HomeCoursePreviewModel({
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

  HomeCoursePreviewEntity toEntity() {
    return HomeCoursePreviewEntity(
      id: id,
      title: title,
      description: description,
      isFree: isFree,
      coverPath: coverPath,
    );
  }
}
