import 'package:bta3_physia/core/helper/arabic_numbers_helper.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_question_entity.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/entities/lesson_quiz_result_entity.dart';
import 'package:equatable/equatable.dart';

enum LessonQuizViewMode {
  starting,
  solving,
  grading,
  submitted,
  failure,
  empty,
}

class LessonQuizState extends Equatable {
  const LessonQuizState({
    this.examTitle = '',
    this.lessonId = '',
    this.viewMode = LessonQuizViewMode.starting,
    this.questions = const <LessonQuizQuestionEntity>[],
    this.selectedChoices = const <String, int>{},
    this.currentIndex = 0,
    this.result,
    this.errorMessage,
  });

  final String examTitle;
  final String lessonId;
  final LessonQuizViewMode viewMode;
  final List<LessonQuizQuestionEntity> questions;
  final Map<String, int> selectedChoices;
  final int currentIndex;
  final LessonQuizResultEntity? result;
  final String? errorMessage;

  int get totalQuestions => questions.length;

  LessonQuizQuestionEntity? get currentQuestion {
    if (currentIndex < 0 || currentIndex >= questions.length) {
      return null;
    }

    return questions[currentIndex];
  }

  int? get currentSelectedChoice {
    final question = currentQuestion;

    if (question == null) {
      return null;
    }

    return selectedChoices[question.questionId];
  }

  int get answeredCount {
    return questions
        .where((question) => selectedChoices.containsKey(question.questionId))
        .length;
  }

  int get unansweredCount => totalQuestions - answeredCount;

  int get correctCount {
    return questions.where(_isQuestionCorrect).length;
  }

  int get wrongCount => answeredCount - correctCount;

  int get totalDegrees {
    return questions.fold<int>(0, (total, question) => total + question.degree);
  }

  int get score {
    return questions
        .where(_isQuestionCorrect)
        .fold<int>(0, (total, question) => total + question.degree);
  }

  bool get isFirstQuestion => currentIndex <= 0;

  bool get isLastQuestion => currentIndex >= totalQuestions - 1;

  bool get isCurrentQuestionAnswered => currentSelectedChoice != null;

  String get questionCounterLabel {
    return 'السؤال ${toArabicNumbers(currentIndex + 1)} '
        'من ${toArabicNumbers(totalQuestions)}';
  }

  bool _isQuestionCorrect(LessonQuizQuestionEntity question) {
    final selectedChoice = selectedChoices[question.questionId];

    return selectedChoice != null &&
        question.correctChoiceIndex != null &&
        selectedChoice == question.correctChoiceIndex;
  }

  LessonQuizState copyWith({
    String? title,
    String? examTitle,
    String? lessonId,
    LessonQuizViewMode? viewMode,
    List<LessonQuizQuestionEntity>? questions,
    Map<String, int>? selectedChoices,
    int? currentIndex,
    LessonQuizResultEntity? result,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LessonQuizState(
      examTitle: examTitle ?? this.examTitle,
      lessonId: lessonId ?? this.lessonId,
      viewMode: viewMode ?? this.viewMode,
      questions: questions ?? this.questions,
      selectedChoices: selectedChoices ?? this.selectedChoices,
      currentIndex: currentIndex ?? this.currentIndex,
      result: result ?? this.result,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    examTitle,
    lessonId,
    viewMode,
    questions,
    selectedChoices,
    currentIndex,
    result,
    errorMessage,
  ];
}
