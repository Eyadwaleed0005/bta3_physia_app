import 'package:bta3_physia/features/exams/data/data_source/cache/exam_attempt_cache_data_source.dart';
import 'package:bta3_physia/features/exams/data/data_source/cache/shared_preferences_exam_attempt_cache_data_source.dart';
import 'package:bta3_physia/features/exams/data/data_source/remote/firebase_student_exams_remote_data_source.dart';
import 'package:bta3_physia/features/exams/data/data_source/remote/student_exams_remote_data_source.dart';
import 'package:bta3_physia/features/exams/data/repositories/exam_attempt_cache_repository_impl.dart';
import 'package:bta3_physia/features/exams/data/repositories/student_exams_repository_impl.dart';
import 'package:bta3_physia/features/exams/domain/repositories/exam_attempt_cache_repository.dart';
import 'package:bta3_physia/features/exams/domain/repositories/student_exams_repository.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/get_cached_exam_attempt_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/get_pending_exam_submissions_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/mark_expired_exam_attempts_pending_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/resume_student_exam_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/retry_pending_exam_submissions_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/save_exam_answer_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/start_student_exam_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/stream_available_exams_use_case.dart';
import 'package:bta3_physia/features/exams/domain/use_cases/submit_student_exam_use_case.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/exams_screen_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/pending_exam_submissions_sync_cubit.dart';
import 'package:bta3_physia/features/exams/presentation/cubit/start_exam_screen_cubit.dart';
import 'package:get_it/get_it.dart';

void registerExamsDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<ExamAttemptCacheDataSource>(
    () => SharedPreferencesExamAttemptCacheDataSource(),
  );

  getIt.registerLazySingleton<StudentExamsRemoteDataSource>(
    () => FirebaseStudentExamsRemoteDataSource(),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<ExamAttemptCacheRepository>(
    () => ExamAttemptCacheRepositoryImpl(
      cacheDataSource: getIt<ExamAttemptCacheDataSource>(),
    ),
  );

  getIt.registerLazySingleton<StudentExamsRepository>(
    () => StudentExamsRepositoryImpl(
      remoteDataSource: getIt<StudentExamsRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  getIt.registerLazySingleton<StreamAvailableExamsUseCase>(
    () => StreamAvailableExamsUseCase(
      repository: getIt<StudentExamsRepository>(),
    ),
  );

  getIt.registerLazySingleton<StartStudentExamUseCase>(
    () => StartStudentExamUseCase(
      studentExamsRepository: getIt<StudentExamsRepository>(),
      cacheRepository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<ResumeStudentExamUseCase>(
    () => ResumeStudentExamUseCase(
      studentExamsRepository: getIt<StudentExamsRepository>(),
      cacheRepository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetCachedExamAttemptUseCase>(
    () => GetCachedExamAttemptUseCase(
      repository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<SaveExamAnswerUseCase>(
    () =>
        SaveExamAnswerUseCase(repository: getIt<ExamAttemptCacheRepository>()),
  );

  getIt.registerLazySingleton<SubmitStudentExamUseCase>(
    () => SubmitStudentExamUseCase(
      studentExamsRepository: getIt<StudentExamsRepository>(),
      cacheRepository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetPendingExamSubmissionsUseCase>(
    () => GetPendingExamSubmissionsUseCase(
      repository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<MarkExpiredExamAttemptsPendingUseCase>(
    () => MarkExpiredExamAttemptsPendingUseCase(
      repository: getIt<ExamAttemptCacheRepository>(),
    ),
  );

  getIt.registerLazySingleton<RetryPendingExamSubmissionsUseCase>(
    () => RetryPendingExamSubmissionsUseCase(
      cacheRepository: getIt<ExamAttemptCacheRepository>(),
      markExpiredExamAttemptsPendingUseCase:
          getIt<MarkExpiredExamAttemptsPendingUseCase>(),
      submitStudentExamUseCase: getIt<SubmitStudentExamUseCase>(),
    ),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<ExamsScreenCubit>(
    () => ExamsScreenCubit(
      streamAvailableExamsUseCase: getIt<StreamAvailableExamsUseCase>(),
      startStudentExamUseCase: getIt<StartStudentExamUseCase>(),
      resumeStudentExamUseCase: getIt<ResumeStudentExamUseCase>(),
      getPendingExamSubmissionsUseCase:
          getIt<GetPendingExamSubmissionsUseCase>(),
    ),
  );

  getIt.registerFactory<StartExamScreenCubit>(
    () => StartExamScreenCubit(
      getCachedExamAttemptUseCase: getIt<GetCachedExamAttemptUseCase>(),
      saveExamAnswerUseCase: getIt<SaveExamAnswerUseCase>(),
      submitStudentExamUseCase: getIt<SubmitStudentExamUseCase>(),
    ),
  );

  getIt.registerFactory<PendingExamSubmissionsSyncCubit>(
    () => PendingExamSubmissionsSyncCubit(
      retryPendingExamSubmissionsUseCase:
          getIt<RetryPendingExamSubmissionsUseCase>(),
    ),
  );
}
