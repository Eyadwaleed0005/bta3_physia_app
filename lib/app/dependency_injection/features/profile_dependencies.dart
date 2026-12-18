import 'package:bta3_physia/core/firebase/functions/app_firebase_functions.dart';
import 'package:bta3_physia/features/profile/data/data_sources/cache/profile_cache.dart';
import 'package:bta3_physia/features/profile/data/data_sources/cache/shared_preferences_profile_cache.dart';
import 'package:bta3_physia/features/profile/data/data_sources/remote/firebase_profile_remote_data_source.dart';
import 'package:bta3_physia/features/profile/data/data_sources/remote/profile_remote_data_source.dart';
import 'package:bta3_physia/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:bta3_physia/features/profile/domain/repositories/profile_repository.dart';
import 'package:bta3_physia/features/profile/domain/use_cases/delete_account_use_case.dart';
import 'package:bta3_physia/features/profile/domain/use_cases/load_profile_use_case.dart';
import 'package:bta3_physia/features/profile/domain/use_cases/save_profile_avatar_use_case.dart';
import 'package:bta3_physia/features/profile/domain/use_cases/sign_out_use_case.dart';
import 'package:bta3_physia/features/profile/domain/use_cases/update_profile_use_case.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

void registerProfileDependencies(GetIt getIt) {
  getIt.registerLazySingleton<ProfileCache>(
    () => const SharedPreferencesProfileCache(),
  );

  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => FirebaseProfileRemoteDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      functions: AppFirebaseFunctions.instance,
    ),
  );

  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: getIt<ProfileRemoteDataSource>(),
      cache: getIt<ProfileCache>(),
    ),
  );

  getIt.registerLazySingleton<LoadProfileUseCase>(
    () => LoadProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<SaveProfileAvatarUseCase>(
    () => SaveProfileAvatarUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<DeleteAccountUseCase>(
    () => DeleteAccountUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt<ProfileRepository>()),
  );

  getIt.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(
      loadProfileUseCase: getIt<LoadProfileUseCase>(),
      saveProfileAvatarUseCase: getIt<SaveProfileAvatarUseCase>(),
      signOutUseCase: getIt<SignOutUseCase>(),
      deleteAccountUseCase: getIt<DeleteAccountUseCase>(),
      updateProfileUseCase: getIt<UpdateProfileUseCase>(),
    )..refresh(),
    dispose: (cubit) => cubit.close(),
  );
}
