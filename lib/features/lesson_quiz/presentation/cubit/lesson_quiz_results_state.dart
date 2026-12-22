import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_result_entity.dart';
import 'package:equatable/equatable.dart';

class LessonQuizResultsState extends Equatable {
  const LessonQuizResultsState({this.result});

  final LessonQuizResultEntity? result;

  String get examTitle => result?.lessonTitle ?? '';

  String get scoreLabel {
    final value = result;

    if (value == null) {
      return '';
    }

    return '${toArabicNumbers(value.score)} '
        'من ${toArabicNumbers(value.totalDegrees)}';
  }

  LessonQuizResultsState copyWith({LessonQuizResultEntity? result}) {
    return LessonQuizResultsState(result: result ?? this.result);
  }

  @override
  List<Object?> get props => [result];
}
