import 'package:equatable/equatable.dart';

class LessonEntity extends Equatable {
  const LessonEntity({
    required this.lessonId,
    required this.title,
    required this.description,
    required this.isPublished,
    this.courseId,
    this.youtubeUrl = '',
    this.pdfFileName,
    this.pdfFileSize,
    this.pdfStoragePath,
    this.createdAt,
    this.updatedAt,
  });

  final String lessonId;
  final String? courseId;
  final String title;
  final String description;
  final String youtubeUrl;
  final String? pdfFileName;
  final int? pdfFileSize;
  final String? pdfStoragePath;
  final bool isPublished;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasVideo => youtubeUrl.trim().isNotEmpty;

  bool get hasPdf => pdfStoragePath?.trim().isNotEmpty ?? false;

  bool get hasCourse => courseId?.trim().isNotEmpty ?? false;

  @override
  List<Object?> get props => [
    lessonId,
    courseId,
    title,
    description,
    youtubeUrl,
    pdfFileName,
    pdfFileSize,
    pdfStoragePath,
    isPublished,
    createdAt,
    updatedAt,
  ];
}
