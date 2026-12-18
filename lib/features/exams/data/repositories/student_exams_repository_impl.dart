import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:bta3_physia/features/exams/data/data_source/remote/student_exams_remote_data_source.dart';
import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctionsException;
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../domain/entities/student_exam_attempt_entity.dart';
import '../../domain/entities/student_exam_entity.dart';
import '../../domain/entities/student_exam_list_item_entity.dart';
import '../../domain/entities/student_exam_result_entity.dart';
import '../../domain/entities/student_exam_session_entity.dart';
import '../../domain/entities/submit_student_exam_entity.dart';
import '../../domain/repositories/student_exams_repository.dart';

class StudentExamsRepositoryImpl implements StudentExamsRepository {
  const StudentExamsRepositoryImpl({
    required StudentExamsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final StudentExamsRemoteDataSource _remoteDataSource;

  @override
  Stream<Either<AppErrorModel, List<StudentExamListItemEntity>>>
  streamAvailableExams({required String gradeId}) {
    late final StreamController<
      Either<AppErrorModel, List<StudentExamListItemEntity>>
    >
    controller;

    StreamSubscription<List<StudentExamEntity>>? examsSubscription;
    StreamSubscription<List<StudentExamAttemptEntity>>? attemptsSubscription;

    List<StudentExamEntity>? latestExams;
    List<StudentExamAttemptEntity>? latestAttempts;

    var examsDone = false;
    var attemptsDone = false;
    Future<void>? pendingEmission;

    var revision = 0;
    var cancelled = false;

    Future<void> emitCurrentData() async {
      final exams = latestExams;
      final attempts = latestAttempts;
      if (cancelled ||
          controller.isClosed ||
          exams == null ||
          attempts == null) {
        return;
      }

      final currentRevision = ++revision;
      final examsById = {for (final exam in exams) exam.examId: exam};

      try {
        final missingExamIds = {
          for (final attempt in attempts)
            if (attempt.isInProgress && !examsById.containsKey(attempt.examId))
              attempt.examId,
        };

        final attemptExams = await Future.wait(
          missingExamIds.map(
            (examId) => _remoteDataSource.getExamForAttempt(examId: examId),
          ),
        );

        if (cancelled || controller.isClosed || currentRevision != revision) {
          return;
        }

        for (final exam in attemptExams.whereType<StudentExamEntity>()) {
          if (exam.gradeId.trim() == gradeId.trim()) {
            examsById.putIfAbsent(exam.examId, () => exam);
          }
        }

        final allExams = examsById.values.toList()
          ..sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );

        controller.add(
          Right(_buildAvailableExamItems(exams: allExams, attempts: attempts)),
        );
      } catch (error) {
        if (!cancelled && !controller.isClosed && currentRevision == revision) {
          controller.add(Left(_mapRemoteError(error)));
        }
      }
    }

    void emitError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.add(Left(_mapRemoteError(error)));
      }
    }

    void closeIfDone() {
      if (examsDone && attemptsDone && !controller.isClosed) {
        unawaited(
          (pendingEmission ?? Future<void>.value()).whenComplete(() {
            if (!controller.isClosed) unawaited(controller.close());
          }),
        );
      }
    }

    controller =
        StreamController<
          Either<AppErrorModel, List<StudentExamListItemEntity>>
        >(
          onListen: () {
            try {
              examsSubscription = _remoteDataSource
                  .streamGradeExams(gradeId: gradeId)
                  .listen(
                    (exams) {
                      latestExams = exams;
                      pendingEmission = emitCurrentData();
                    },
                    onError: emitError,
                    onDone: () {
                      examsDone = true;
                      closeIfDone();
                    },
                  );

              attemptsSubscription = _remoteDataSource
                  .streamStudentAttempts()
                  .listen(
                    (attempts) {
                      latestAttempts = attempts;
                      pendingEmission = emitCurrentData();
                    },
                    onError: emitError,
                    onDone: () {
                      attemptsDone = true;
                      closeIfDone();
                    },
                  );
            } catch (error, stackTrace) {
              emitError(error, stackTrace);
              unawaited(controller.close());
            }
          },
          onPause: () {
            examsSubscription?.pause();
            attemptsSubscription?.pause();
          },
          onResume: () {
            examsSubscription?.resume();
            attemptsSubscription?.resume();
          },
          onCancel: () async {
            cancelled = true;
            await Future.wait<void>([
              if (examsSubscription case final subscription?)
                subscription.cancel(),
              if (attemptsSubscription case final subscription?)
                subscription.cancel(),
            ]);
          },
        );

    return controller.stream;
  }

  @override
  Future<Either<AppErrorModel, StudentExamSessionEntity>> startExam({
    required String examId,
  }) {
    return _run(() => _remoteDataSource.startExam(examId: examId));
  }

  @override
  Future<Either<AppErrorModel, StudentExamSessionEntity>> resumeExam({
    required String examId,
    required String resultId,
  }) {
    return _run(
      () => _remoteDataSource.resumeExam(examId: examId, resultId: resultId),
    );
  }

  @override
  Future<Either<AppErrorModel, StudentExamResultEntity>> submitExam({
    required SubmitStudentExamEntity submission,
  }) {
    return _run(() => _remoteDataSource.submitExam(submission: submission));
  }

  Future<Either<AppErrorModel, T>> _run<T>(
    Future<T> Function() operation,
  ) async {
    try {
      return Right(await operation());
    } catch (error) {
      return Left(_mapRemoteError(error));
    }
  }

  AppErrorModel _mapRemoteError(Object error) {
    if (error is AppErrorModel) return error;

    if (error is FirebaseAuthException) {
      return FirebaseErrorHandler.handleAuth(error.code);
    }

    if (error is FirebaseException) {
      final details = error is FirebaseFunctionsException
          ? error.details
          : null;
      final detailsCode = details is Map
          ? details[FirebaseErrorCodes.functionDetailsCodeKey]
          : null;

      if (error.code == 'exam-deleted' || detailsCode == 'exam-deleted') {
        return const AppErrorModel(
          code: 'exam-deleted',
          message: 'الامتحان اتحذف ومبقاش متاح للتسليم.',
          type: AppErrorType.notFound,
          isRetryable: false,
        );
      }

      return FirebaseErrorHandler.handleFirestore(error.code);
    }

    return FirebaseErrorHandler.handleFirestore(
      FirebaseErrorCodes.unexpectedError,
    );
  }

  List<StudentExamListItemEntity> _buildAvailableExamItems({
    required List<StudentExamEntity> exams,
    required List<StudentExamAttemptEntity> attempts,
  }) {
    final attemptsByExamId = {
      for (final attempt in attempts) attempt.examId.trim(): attempt,
    };

    final items = <StudentExamListItemEntity>[];

    for (final exam in exams) {
      final attempt = attemptsByExamId[exam.examId.trim()];

      if (attempt?.isSubmitted == true) continue;

      final hasPendingEndedAttempt =
          exam.isEnded && attempt?.isInProgress == true;

      if (exam.isPublished || hasPendingEndedAttempt) {
        items.add(StudentExamListItemEntity(exam: exam, attempt: attempt));
      }
    }

    return List<StudentExamListItemEntity>.unmodifiable(items);
  }
}
