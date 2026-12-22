import 'package:bta3_physia/features/lesson_quiz/data/data_sources/firebase_lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia/features/lesson_quiz/data/data_sources/lesson_quiz_remote_data_source.dart';
import 'package:bta3_physia/features/lesson_quiz/data/repositories/lesson_quiz_repository_impl.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/repositories/lesson_quiz_repository.dart';
import 'package:bta3_physia/features/lesson_quiz/domain/use_cases/get_lesson_quiz_use_case.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_cubit.dart';
import 'package:bta3_physia/features/lesson_quiz/presentation/cubit/lesson_quiz_results_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

void registerLessonQuizDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<LessonQuizRemoteDataSource>(
    () => FirebaseLessonQuizRemoteDataSource(
      firestore: FirebaseFirestore.instance,
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<LessonQuizRepository>(
    () => LessonQuizRepositoryImpl(
      remoteDataSource: getIt<LessonQuizRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  getIt.registerLazySingleton<GetLessonQuizUseCase>(
    () => GetLessonQuizUseCase(repository: getIt<LessonQuizRepository>()),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<LessonQuizCubit>(
    () => LessonQuizCubit(getLessonQuizUseCase: getIt<GetLessonQuizUseCase>()),
  );

  getIt.registerFactory<LessonQuizResultsCubit>(() => LessonQuizResultsCubit());
}
