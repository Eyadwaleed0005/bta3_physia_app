import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/profile_account_entity.dart';
import '../repositories/profile_repository.dart';

class LoadProfileUseCase {
  const LoadProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Stream<Either<AppErrorModel, ProfileAccountEntity>> call() {
    return _repository.loadProfile();
  }
}
