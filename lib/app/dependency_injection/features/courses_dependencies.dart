import 'package:bta3_physia/features/courses/data/data_sources/courses_remote_data_source.dart';
import 'package:bta3_physia/features/courses/data/data_sources/firebase_courses_remote_data_source.dart';
import 'package:bta3_physia/features/courses/data/repositories/courses_repository_impl.dart';
import 'package:bta3_physia/features/courses/domain/repositories/courses_repository.dart';
import 'package:bta3_physia/features/courses/domain/use_cases/get_course_by_id_use_case.dart';
import 'package:bta3_physia/features/courses/domain/use_cases/stream_courses_use_case.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_cubit.dart';
import 'package:bta3_physia/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:bta3_physia/features/lessons/domain/use_cases/stream_lessons_use_case.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

void registerCoursesDependencies(GetIt getIt) {
  _registerDataSources(getIt);
  _registerRepositories(getIt);
  _registerUseCases(getIt);
  _registerCubits(getIt);
}

void _registerDataSources(GetIt getIt) {
  getIt.registerLazySingleton<CoursesRemoteDataSource>(
    () => FirebaseCoursesRemoteDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );
}

void _registerRepositories(GetIt getIt) {
  getIt.registerLazySingleton<CoursesRepository>(
    () => CoursesRepositoryImpl(
      remoteDataSource: getIt<CoursesRemoteDataSource>(),
    ),
  );
}

void _registerUseCases(GetIt getIt) {
  getIt.registerLazySingleton<StreamCoursesUseCase>(
    () => StreamCoursesUseCase(repository: getIt<CoursesRepository>()),
  );

  getIt.registerLazySingleton<GetCourseByIdUseCase>(
    () => GetCourseByIdUseCase(repository: getIt<CoursesRepository>()),
  );
}

void _registerCubits(GetIt getIt) {
  getIt.registerFactory<CourseCubit>(
    () => CourseCubit(streamCoursesUseCase: getIt<StreamCoursesUseCase>()),
  );

  getIt.registerFactory<CourseDetailsCubit>(
    () => CourseDetailsCubit(
      getCourseByIdUseCase: getIt<GetCourseByIdUseCase>(),
      streamLessonsUseCase: getIt<StreamLessonsUseCase>(),
    ),
  );
}
