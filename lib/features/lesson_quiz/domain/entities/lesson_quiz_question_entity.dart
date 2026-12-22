import 'package:equatable/equatable.dart';

class LessonQuizQuestionEntity extends Equatable {
  const LessonQuizQuestionEntity({
    required this.questionId,
    required this.lessonId,
    required this.questionText,
    required this.degree,
    required this.choices,
    this.correctChoiceIndex,
    this.imageUrl,
    this.createdAt,
  });

  final String questionId;
  final String lessonId;
  final String questionText;
  final int degree;
  final List<String> choices;
  final int? correctChoiceIndex;
  final String? imageUrl;
  final DateTime? createdAt;

  bool get hasImage => imageUrl?.trim().isNotEmpty ?? false;

  bool get hasCorrectChoice {
    final index = correctChoiceIndex;

    if (index == null) {
      return false;
    }

    return index >= 0 && index < choices.length;
  }

  String? get correctChoice {
    if (!hasCorrectChoice) {
      return null;
    }

    return choices[correctChoiceIndex!];
  }

  @override
  List<Object?> get props => [
    questionId,
    lessonId,
    questionText,
    degree,
    choices,
    correctChoiceIndex,
    imageUrl,
    createdAt,
  ];
}
