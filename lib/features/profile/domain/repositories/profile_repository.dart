import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/profile_account_entity.dart';

abstract interface class ProfileRepository {
  Stream<Either<AppErrorModel, ProfileAccountEntity>> loadProfile();

  Future<Either<AppErrorModel, ProfileAccountEntity>> updateProfile({
    required String name,
    required String email,
    required String currentPassword,
  });

  Future<Either<AppErrorModel, Unit>> saveAvatar({required int avatarIndex});

  Future<Either<AppErrorModel, Unit>> signOut();

  Future<Either<AppErrorModel, Unit>> deleteAccount({
    required String currentPassword,
  });
}
