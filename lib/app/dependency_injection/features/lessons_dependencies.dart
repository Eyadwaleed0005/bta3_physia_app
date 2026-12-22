import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/remote/firebase_lesson_pdf_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_data_source/firebase_lessons_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/cache/lesson_pdf_cache_local_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/remote/lesson_pdf_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_data_source/lessons_remote_data_source.dart';
import 'package:bta3_physia/features/lessons/data/data_sources/lesson_pdf_data_source/cache/secure_lesson_pdf_cache_local_data_source.dart';
import 'package:bta3_physia/features/lessons/data/repositories/lesson_pdf_repository_impl.dart';
import 'package:bta3_physia/features/lessons/data/repositories/lessons_repository_impl.dart';
import 'package:bta3_physia/features/lessons/domain/repositories/lesson_pdf_repository.dart';
import 'package:bta3_physia/features/lessons/domain/repositories/lessons_repository.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/get_lesson_by_id_use_case.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/get_lesson_pdf_use_case.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/stream_lessons_use_case.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_detail_cubit.dart';
import 'package:bta3_physia/features/lessons/presentation/cubit/lesson_pdf_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';

void registerLessonsDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<LessonsRemoteDataSource>(
    () =>
        FirebaseLessonsRemoteDataSource(firestore: FirebaseFirestore.instance),
  );

  getIt.registerLazySingleton<LessonPdfRemoteDataSource>(
    () => FirebaseLessonPdfRemoteDataSource(storage: FirebaseStorage.instance),
  );

  getIt.registerLazySingleton<LessonPdfCacheLocalDataSource>(
    () => const SecureLessonPdfCacheLocalDataSource(),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<LessonsRepository>(
    () => LessonsRepositoryImpl(
      remoteDataSource: getIt<LessonsRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<LessonPdfRepository>(
    () => LessonPdfRepositoryImpl(
      cacheLocalDataSource: getIt<LessonPdfCacheLocalDataSource>(),
      remoteDataSource: getIt<LessonPdfRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  getIt.registerLazySingleton<StreamLessonsUseCase>(
    () => StreamLessonsUseCase(repository: getIt<LessonsRepository>()),
  );

  getIt.registerLazySingleton<GetLessonByIdUseCase>(
    () => GetLessonByIdUseCase(repository: getIt<LessonsRepository>()),
  );

  getIt.registerLazySingleton<GetLessonPdfUseCase>(
    () => GetLessonPdfUseCase(repository: getIt<LessonPdfRepository>()),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<LessonDetailCubit>(
    () =>
        LessonDetailCubit(getLessonByIdUseCase: getIt<GetLessonByIdUseCase>()),
  );

  getIt.registerFactory<LessonPdfCubit>(
    () => LessonPdfCubit(getLessonPdfUseCase: getIt<GetLessonPdfUseCase>()),
  );
}
