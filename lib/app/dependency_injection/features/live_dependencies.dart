import 'package:bta3_physia/features/live/data/data_sources/firebase_live_remote_data_source.dart';
import 'package:bta3_physia/features/live/data/data_sources/live_remote_data_source.dart';
import 'package:bta3_physia/features/live/data/repositories/live_repository_impl.dart';
import 'package:bta3_physia/features/live/domain/repositories/live_repository.dart';
import 'package:bta3_physia/features/live/domain/use_cases/watch_live_session_use_case.dart';
import 'package:bta3_physia/features/live/presentation/cubit/live_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

void registerLiveDependencies(GetIt getIt) {
  getIt.registerLazySingleton<LiveRemoteDataSource>(
    () => FirebaseLiveRemoteDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );

  getIt.registerLazySingleton<LiveRepository>(
    () => LiveRepositoryImpl(remoteDataSource: getIt<LiveRemoteDataSource>()),
  );

  getIt.registerLazySingleton<WatchLiveSessionUseCase>(
    () => WatchLiveSessionUseCase(getIt<LiveRepository>()),
  );

  getIt.registerFactory<LiveCubit>(
    () =>
        LiveCubit(watchLiveSessionUseCase: getIt<WatchLiveSessionUseCase>())
          ..refresh(),
  );
}
