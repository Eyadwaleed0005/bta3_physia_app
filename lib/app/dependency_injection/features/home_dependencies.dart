import 'package:bta3_physia/features/home/data/data_sources/firebase_home_remote_data_source.dart';
import 'package:bta3_physia/features/home/data/data_sources/home_remote_data_source.dart';
import 'package:bta3_physia/features/home/data/repositories/home_repository_impl.dart';
import 'package:bta3_physia/features/home/domain/repositories/home_repository.dart';
import 'package:bta3_physia/features/home/domain/use_cases/get_home_data_use_case.dart';
import 'package:bta3_physia/features/home/presentation/cubit/home_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

void registerHomeDependencies(GetIt getIt) {
  getIt.registerLazySingleton<HomeRemoteDataSource>(
    () => FirebaseHomeRemoteDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );

  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: getIt<HomeRemoteDataSource>()),
  );

  getIt.registerLazySingleton<GetHomeDataUseCase>(
    () => GetHomeDataUseCase(getIt<HomeRepository>()),
  );

  getIt.registerFactory<HomeCubit>(
    () =>
        HomeCubit(getHomeDataUseCase: getIt<GetHomeDataUseCase>())
          ..loadHomeData(),
  );
}
