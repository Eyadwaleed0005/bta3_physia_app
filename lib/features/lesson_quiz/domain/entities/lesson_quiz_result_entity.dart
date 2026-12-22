import 'package:equatable/equatable.dart';

import 'lesson_quiz_question_entity.dart';

class LessonQuizResultEntity extends Equatable {
  const LessonQuizResultEntity({
    required this.lessonId,
    required this.lessonTitle,
    required this.questions,
    required this.selectedChoices,
    required this.submittedAt,
    required this.courseTitle,
  });

  final String lessonId;
  final String lessonTitle;
  final String courseTitle;
  final List<LessonQuizQuestionEntity> questions;
  final Map<String, int> selectedChoices;
  final DateTime submittedAt;

  int? selectedIndexFor(LessonQuizQuestionEntity question) {
    return selectedChoices[question.questionId];
  }

  bool isAnswered(LessonQuizQuestionEntity question) {
    return selectedChoices.containsKey(question.questionId);
  }

  bool isCorrect(LessonQuizQuestionEntity question) {
    final selectedIndex = selectedChoices[question.questionId];

    return selectedIndex != null &&
        question.correctChoiceIndex != null &&
        selectedIndex == question.correctChoiceIndex;
  }

  int get answeredCount {
    return questions.where(isAnswered).length;
  }

  int get unansweredCount => questions.length - answeredCount;

  int get correctCount => questions.where(isCorrect).length;

  int get wrongCount => answeredCount - correctCount;

  int get totalDegrees {
    return questions.fold<int>(0, (total, question) => total + question.degree);
  }

  int get score {
    return questions
        .where(isCorrect)
        .fold<int>(0, (total, question) => total + question.degree);
  }

  double get percentage {
    if (totalDegrees == 0) {
      return 0;
    }

    return score / totalDegrees;
  }

  @override
  List<Object?> get props => [
    lessonId,
    lessonTitle,
    courseTitle,
    questions,
    selectedChoices,
    submittedAt,
  ];
}
