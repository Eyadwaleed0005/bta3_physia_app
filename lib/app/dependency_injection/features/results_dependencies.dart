import 'package:bta3_physia/features/results/data/data_sources/firebase_student_exam_results_remote_data_source.dart';
import 'package:bta3_physia/features/results/data/data_sources/student_exam_results_remote_data_source.dart';
import 'package:bta3_physia/features/results/data/repositories/results_repository_impl.dart';
import 'package:bta3_physia/features/results/domain/repository/results_repository.dart';
import 'package:bta3_physia/features/results/domain/use_cases/get_my_results_use_case.dart';
import 'package:bta3_physia/features/results/presentation/cubit/results_cubit.dart';
import 'package:get_it/get_it.dart';

void registerResultsDependencies(GetIt getIt) {
  getIt.registerLazySingleton<StudentExamResultsRemoteDataSource>(
    () => const FirebaseStudentExamResultsRemoteDataSource(),
  );

  getIt.registerLazySingleton<ResultsRepository>(
    () => ResultsRepositoryImpl(
      remoteDataSource: getIt<StudentExamResultsRemoteDataSource>(),
    ),
  );

  getIt.registerLazySingleton<GetMyResultsUseCase>(
    () => GetMyResultsUseCase(getIt<ResultsRepository>()),
  );

  getIt.registerFactory<ResultsCubit>(
    () => ResultsCubit(getMyResults: getIt<GetMyResultsUseCase>()),
  );
}
