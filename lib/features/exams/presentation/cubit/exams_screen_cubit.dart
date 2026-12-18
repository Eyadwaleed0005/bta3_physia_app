import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/student_exam_list_item_entity.dart';
import '../../domain/entities/student_exam_session_entity.dart';
import '../../domain/use_cases/get_pending_exam_submissions_use_case.dart';
import '../../domain/use_cases/resume_student_exam_use_case.dart';
import '../../domain/use_cases/start_student_exam_use_case.dart';
import '../../domain/use_cases/stream_available_exams_use_case.dart';

part 'exams_screen_state.dart';

class ExamsScreenCubit extends Cubit<ExamsScreenState> {
  ExamsScreenCubit({
    required StreamAvailableExamsUseCase streamAvailableExamsUseCase,
    required StartStudentExamUseCase startStudentExamUseCase,
    required ResumeStudentExamUseCase resumeStudentExamUseCase,
    required GetPendingExamSubmissionsUseCase getPendingExamSubmissionsUseCase,
  }) : _streamAvailableExams = streamAvailableExamsUseCase,
       _startStudentExam = startStudentExamUseCase,
       _resumeStudentExam = resumeStudentExamUseCase,
       _getPendingExamSubmissions = getPendingExamSubmissionsUseCase,
       super(const ExamsScreenInitial());

  final StreamAvailableExamsUseCase _streamAvailableExams;
  final StartStudentExamUseCase _startStudentExam;
  final ResumeStudentExamUseCase _resumeStudentExam;
  final GetPendingExamSubmissionsUseCase _getPendingExamSubmissions;

  StreamSubscription<Either<AppErrorModel, List<StudentExamListItemEntity>>>?
  _examsSubscription;

  String? _gradeId;
  int _loadVersion = 0;
  bool _isOpeningExam = false;

  List<StudentExamListItemEntity> _latestExams = const [];
  Set<String> _hiddenExamIds = {};

  Future<void> loadExams({required String gradeId}) async {
    final normalizedGradeId = gradeId.trim();

    if (isClosed || normalizedGradeId.isEmpty) return;

    final loadVersion = ++_loadVersion;
    _gradeId = normalizedGradeId;

    final previousSubscription = _examsSubscription;
    _examsSubscription = null;
    await previousSubscription?.cancel();

    if (isClosed || loadVersion != _loadVersion) return;

    emit(const ExamsScreenLoading());

    final pendingResult = await _getPendingExamSubmissions();

    if (isClosed || loadVersion != _loadVersion) return;

    final pendingAttemptsLoaded = pendingResult.fold<bool>(
      (error) {
        emit(ExamsScreenFailure(error: error));
        return false;
      },
      (attempts) {
        _hiddenExamIds = attempts
            .map((attempt) => attempt.examId.trim())
            .where((id) => id.isNotEmpty)
            .toSet();

        return true;
      },
    );

    if (!pendingAttemptsLoaded) return;

    _examsSubscription = _streamAvailableExams(gradeId: normalizedGradeId)
        .listen((result) {
          if (isClosed || loadVersion != _loadVersion) return;
          _handleExamsResult(result);
        });
  }

  Future<void> retryLoading() async {
    final gradeId = _gradeId;

    if (gradeId == null) return;

    await loadExams(gradeId: gradeId);
  }

  Future<void> openExam({required StudentExamListItemEntity examItem}) async {
    if (isClosed || _isOpeningExam || examItem.shouldBeHidden) return;

    final attempt = examItem.attempt;

    if (attempt == null && !examItem.canStart) return;

    _isOpeningExam = true;

    try {
      final examId = examItem.exam.examId;

      emit(ExamsScreenOpeningExam(exams: _latestExams, examId: examId));

      final result = attempt == null
          ? await _startStudentExam(examId: examId)
          : await _resumeStudentExam(
              examId: examId,
              resultId: attempt.resultId,
            );

      if (isClosed) return;

      result.fold<void>(
        (error) {
          emit(ExamsScreenActionFailure(exams: _latestExams, error: error));
        },
        (session) {
          emit(ExamsScreenSessionReady(exams: _latestExams, session: session));
        },
      );
    } finally {
      _isOpeningExam = false;
    }
  }

  void hideExam({required String examId}) {
    final normalizedExamId = examId.trim();

    if (isClosed || normalizedExamId.isEmpty) return;

    _hiddenExamIds.add(normalizedExamId);

    _latestExams = List<StudentExamListItemEntity>.unmodifiable(
      _latestExams.where((item) => item.exam.examId.trim() != normalizedExamId),
    );

    _emitCurrentExams();
  }

  void restoreExamsState() {
    if (isClosed || _isOpeningExam) return;

    _emitCurrentExams();
  }

  void _handleExamsResult(
    Either<AppErrorModel, List<StudentExamListItemEntity>> result,
  ) {
    result.fold<void>(
      (error) {
        if (!_isOpeningExam) {
          emit(ExamsScreenFailure(error: error));
        }
      },
      (exams) {
        _latestExams = List<StudentExamListItemEntity>.unmodifiable(
          exams.where(
            (item) =>
                !item.shouldBeHidden &&
                !_hiddenExamIds.contains(item.exam.examId.trim()),
          ),
        );

        if (!_isOpeningExam) {
          _emitCurrentExams();
        }
      },
    );
  }

  void _emitCurrentExams() {
    if (_latestExams.isEmpty) {
      emit(const ExamsScreenEmpty());
      return;
    }

    emit(ExamsScreenSuccess(exams: _latestExams));
  }

  @override
  Future<void> close() async {
    ++_loadVersion;
    await _examsSubscription?.cancel();
    _examsSubscription = null;

    return super.close();
  }
}
