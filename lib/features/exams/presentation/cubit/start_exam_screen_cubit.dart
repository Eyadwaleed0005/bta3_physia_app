import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/features/exams/domain/entities/cached_exam_attempt_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_answer_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_question_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_result_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/student_exam_session_entity.dart';
import 'package:bta3_physia/features/exams/domain/entities/submit_student_exam_entity.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/get_cached_exam_attempt_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/save_exam_answer_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/submit_student_exam_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'start_exam_screen_state.dart';

class StartExamScreenCubit extends Cubit<StartExamScreenState> {
  StartExamScreenCubit({
    required GetCachedExamAttemptUseCase getCachedExamAttemptUseCase,
    required SaveExamAnswerUseCase saveExamAnswerUseCase,
    required SubmitStudentExamUseCase submitStudentExamUseCase,
  }) : _getCachedExamAttemptUseCase = getCachedExamAttemptUseCase,
       _saveExamAnswerUseCase = saveExamAnswerUseCase,
       _submitStudentExamUseCase = submitStudentExamUseCase,
       super(const StartExamScreenInitial());

  final GetCachedExamAttemptUseCase _getCachedExamAttemptUseCase;
  final SaveExamAnswerUseCase _saveExamAnswerUseCase;
  final SubmitStudentExamUseCase _submitStudentExamUseCase;

  Timer? _timer;
  Future<void> _answerWrites = Future<void>.value();

  StudentExamSessionEntity? _session;
  CachedExamAttemptEntity? _cachedAttempt;

  int _currentQuestionIndex = 0;

  bool _isClosing = false;
  bool _isInitializing = false;
  bool _isSubmitting = false;
  bool _hasHandledExpiration = false;

  Duration _remainingDuration = Duration.zero;

  bool get _isSubmissionStopped {
    return _cachedAttempt?.isSubmissionStopped == true;
  }

  Future<void> initialize({required StudentExamSessionEntity session}) async {
    if (_isInitializing || _isSubmitting || isClosed) {
      return;
    }

    _isInitializing = true;
    _cancelTimer();

    _session = session;
    _cachedAttempt = null;
    _currentQuestionIndex = 0;
    _hasHandledExpiration = false;
    _remainingDuration = Duration.zero;

    emit(const StartExamScreenLoading());

    try {
      final Either<AppErrorModel, CachedExamAttemptEntity> cacheResult =
          await _getCachedExamAttemptUseCase(
            resultId: session.attempt.resultId,
          );

      if (isClosed) {
        return;
      }

      cacheResult.fold(
        (AppErrorModel error) {
          emit(StartExamScreenFailure(error: error));
        },
        (CachedExamAttemptEntity cachedAttempt) {
          _cachedAttempt = cachedAttempt;
          _remainingDuration = _calculateRemainingDuration();

          _emitReadyState();

          if (cachedAttempt.isSubmissionStopped) {
            return;
          }

          if (cachedAttempt.isPendingSubmission) {
            unawaited(submitExam(isAutomatic: cachedAttempt.isTimeExpired));
            return;
          }

          if (_remainingDuration == Duration.zero) {
            unawaited(_handleTimeExpired());
            return;
          }

          _startTimer();
        },
      );
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> retryLoading() async {
    final StudentExamSessionEntity? session = _session;

    if (session == null || isClosed) {
      return;
    }

    await initialize(session: session);
  }

  void changeQuestion(int index) {
    final StudentExamSessionEntity? session = _session;

    if (session == null ||
        index < 0 ||
        index >= session.questions.length ||
        index == _currentQuestionIndex ||
        _isSubmitting ||
        _isSubmissionStopped ||
        isClosed) {
      return;
    }

    _currentQuestionIndex = index;
    _emitReadyState();
  }

  Future<void> saveAnswer({
    required String questionId,
    required int? selectedChoiceIndex,
  }) {
    final session = _session;
    if (session == null ||
        _isClosing ||
        _isInitializing ||
        _isSubmitting ||
        isClosed) {
      return Future<void>.value();
    }

    if (_calculateRemainingDuration() == Duration.zero) {
      unawaited(_handleTimeExpired());
      return Future<void>.value();
    }

    final write = _answerWrites.then((_) async {
      if (!identical(session, _session) || isClosed) return;
      await _saveAnswer(questionId, selectedChoiceIndex);
    });
    _answerWrites = write.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return write;
  }

  Future<void> _saveAnswer(String questionId, int? selectedChoiceIndex) async {
    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (cachedAttempt == null ||
        cachedAttempt.isPendingSubmission ||
        cachedAttempt.isSubmissionStopped ||
        isClosed) {
      return;
    }

    if (selectedChoiceIndex != null &&
        (selectedChoiceIndex < 0 || selectedChoiceIndex > 3)) {
      return;
    }

    final String normalizedQuestionId = questionId.trim();

    if (normalizedQuestionId.isEmpty ||
        !cachedAttempt.questionIds.contains(normalizedQuestionId)) {
      return;
    }

    final int? previousChoiceIndex = cachedAttempt.selectedChoiceFor(
      normalizedQuestionId,
    );

    if (previousChoiceIndex == selectedChoiceIndex) {
      return;
    }

    final Map<String, int> updatedAnswers = Map<String, int>.from(
      cachedAttempt.selectedChoiceIndexes,
    );

    if (selectedChoiceIndex == null) {
      updatedAnswers.remove(normalizedQuestionId);
    } else {
      updatedAnswers[normalizedQuestionId] = selectedChoiceIndex;
    }

    _cachedAttempt = cachedAttempt.copyWith(
      selectedChoiceIndexes: Map<String, int>.unmodifiable(updatedAnswers),
      updatedAt: DateTime.now().toUtc(),
    );

    _emitReadyState();

    final Either<AppErrorModel, Unit> saveResult = await _saveExamAnswerUseCase(
      resultId: cachedAttempt.resultId,
      questionId: normalizedQuestionId,
      selectedChoiceIndex: selectedChoiceIndex,
    );

    if (isClosed ||
        _isSubmissionStopped ||
        _cachedAttempt?.resultId != cachedAttempt.resultId) {
      return;
    }

    saveResult.fold((AppErrorModel error) {
      _rollbackAnswerIfUnchanged(
        questionId: normalizedQuestionId,
        failedChoiceIndex: selectedChoiceIndex,
        previousChoiceIndex: previousChoiceIndex,
      );

      _emitActionFailure(error: error, isSubmissionFailure: false);
    }, (Unit _) {});
  }

  Future<void> submitExam({required bool isAutomatic}) async {
    final StudentExamSessionEntity? session = _session;
    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (session == null ||
        cachedAttempt == null ||
        cachedAttempt.isSubmissionStopped ||
        _isSubmitting ||
        isClosed) {
      return;
    }

    _isSubmitting = true;
    _cancelTimer();

    try {
      await _answerWrites;
      final currentAttempt = _cachedAttempt;
      if (isClosed ||
          currentAttempt == null ||
          currentAttempt.isSubmissionStopped) {
        return;
      }

      _remainingDuration = _calculateRemainingDuration();
      final shouldSubmitAutomatically =
          isAutomatic ||
          currentAttempt.isTimeExpired ||
          _remainingDuration == Duration.zero;

      emit(
        StartExamScreenSubmitting(
          session: session,
          cachedAttempt: currentAttempt,
          currentQuestionIndex: _currentQuestionIndex,
          remainingDuration: _remainingDuration,
          isAutomatic: shouldSubmitAutomatically,
        ),
      );

      final SubmitStudentExamEntity submission = _createSubmission(
        session: session,
        cachedAttempt: currentAttempt,
        isAutomatic: shouldSubmitAutomatically,
      );

      final Either<AppErrorModel, StudentExamResultEntity> submissionResult =
          await _submitStudentExamUseCase(submission: submission);

      if (isClosed) {
        return;
      }

      await submissionResult.fold<Future<void>>(
        (AppErrorModel error) async {
          await _refreshCachedAttempt();

          if (isClosed) {
            return;
          }

          _remainingDuration = _calculateRemainingDuration();

          _emitActionFailure(error: error, isSubmissionFailure: true);

          final CachedExamAttemptEntity? currentAttempt = _cachedAttempt;

          if (currentAttempt != null &&
              !currentAttempt.isPendingSubmission &&
              !currentAttempt.isSubmissionStopped &&
              _remainingDuration > Duration.zero) {
            _startTimer();
          }
        },
        (StudentExamResultEntity result) async {
          _cachedAttempt = null;
          emit(StartExamScreenResultReady(result: result));
        },
      );
    } finally {
      _isSubmitting = false;
    }
  }

  void restoreExamState() {
    if (_isSubmitting || isClosed) {
      return;
    }

    _emitReadyState();
  }

  void _startTimer() {
    _cancelTimer();

    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (isClosed ||
        cachedAttempt == null ||
        cachedAttempt.isSubmissionStopped ||
        cachedAttempt.isPendingSubmission) {
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), _handleTimerTick);
  }

  void _handleTimerTick(Timer timer) {
    if (isClosed || _isSubmissionStopped) {
      _cancelTimer();
      return;
    }

    if (_isSubmitting) {
      return;
    }

    final Duration updatedDuration = _calculateRemainingDuration();

    if (updatedDuration == _remainingDuration) {
      return;
    }

    _remainingDuration = updatedDuration;
    _emitReadyState();

    if (_remainingDuration == Duration.zero) {
      unawaited(_handleTimeExpired());
    }
  }

  Future<void> _handleTimeExpired() async {
    if (_hasHandledExpiration ||
        _isSubmitting ||
        _isSubmissionStopped ||
        isClosed) {
      return;
    }

    _hasHandledExpiration = true;
    _remainingDuration = Duration.zero;
    _cancelTimer();

    _emitReadyState();

    await submitExam(isAutomatic: true);
  }

  Duration _calculateRemainingDuration() {
    final StudentExamSessionEntity? session = _session;

    if (session == null) {
      return Duration.zero;
    }

    final int remainingMilliseconds = session.attempt.expiresAt
        .toUtc()
        .difference(DateTime.now().toUtc())
        .inMilliseconds;

    if (remainingMilliseconds <= 0) {
      return Duration.zero;
    }

    final int remainingSeconds = (remainingMilliseconds / 1000).ceil();

    return Duration(seconds: remainingSeconds);
  }

  SubmitStudentExamEntity _createSubmission({
    required StudentExamSessionEntity session,
    required CachedExamAttemptEntity cachedAttempt,
    required bool isAutomatic,
  }) {
    final List<StudentExamAnswerEntity> answers = <StudentExamAnswerEntity>[];

    for (final StudentExamQuestionEntity question in session.questions) {
      final int? selectedChoiceIndex = cachedAttempt.selectedChoiceFor(
        question.questionId,
      );

      if (selectedChoiceIndex == null) {
        continue;
      }

      answers.add(
        StudentExamAnswerEntity(
          questionId: question.questionId,
          selectedChoiceIndex: selectedChoiceIndex,
        ),
      );
    }

    return SubmitStudentExamEntity(
      examId: session.exam.examId,
      resultId: session.attempt.resultId,
      answers: List<StudentExamAnswerEntity>.unmodifiable(answers),
      isAutomatic: isAutomatic,
    );
  }

  Future<void> _refreshCachedAttempt() async {
    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (cachedAttempt == null || isClosed) {
      return;
    }

    final Either<AppErrorModel, CachedExamAttemptEntity> cacheResult =
        await _getCachedExamAttemptUseCase(resultId: cachedAttempt.resultId);

    if (isClosed) {
      return;
    }

    cacheResult.fold((AppErrorModel _) {}, (
      CachedExamAttemptEntity refreshedAttempt,
    ) {
      _cachedAttempt = refreshedAttempt;
    });
  }

  void _rollbackAnswerIfUnchanged({
    required String questionId,
    required int? failedChoiceIndex,
    required int? previousChoiceIndex,
  }) {
    final CachedExamAttemptEntity? currentAttempt = _cachedAttempt;

    if (currentAttempt == null ||
        currentAttempt.isSubmissionStopped ||
        currentAttempt.selectedChoiceFor(questionId) != failedChoiceIndex) {
      return;
    }

    final Map<String, int> restoredAnswers = Map<String, int>.from(
      currentAttempt.selectedChoiceIndexes,
    );

    if (previousChoiceIndex == null) {
      restoredAnswers.remove(questionId);
    } else {
      restoredAnswers[questionId] = previousChoiceIndex;
    }

    _cachedAttempt = currentAttempt.copyWith(
      selectedChoiceIndexes: Map<String, int>.unmodifiable(restoredAnswers),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  void _emitReadyState() {
    final StudentExamSessionEntity? session = _session;
    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (session == null || cachedAttempt == null || isClosed) {
      return;
    }

    emit(
      StartExamScreenReady(
        session: session,
        cachedAttempt: cachedAttempt,
        currentQuestionIndex: _currentQuestionIndex,
        remainingDuration: _remainingDuration,
      ),
    );
  }

  void _emitActionFailure({
    required AppErrorModel error,
    required bool isSubmissionFailure,
  }) {
    final StudentExamSessionEntity? session = _session;
    final CachedExamAttemptEntity? cachedAttempt = _cachedAttempt;

    if (session == null || cachedAttempt == null || isClosed) {
      return;
    }

    emit(
      StartExamScreenActionFailure(
        session: session,
        cachedAttempt: cachedAttempt,
        currentQuestionIndex: _currentQuestionIndex,
        remainingDuration: _remainingDuration,
        error: error,
        isSubmissionFailure: isSubmissionFailure,
      ),
    );
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _cancelTimer();
    await _answerWrites;
    return super.close();
  }
}
