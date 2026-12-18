import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/profile_account_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUseCase {
  const UpdateProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<AppErrorModel, ProfileAccountEntity>> call({
    required String name,
    required String email,
    required String currentPassword,
  }) {
    return _repository.updateProfile(
      name: name,
      email: email,
      currentPassword: currentPassword,
    );
  }
}
