import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../repositories/profile_repository.dart';

class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<AppErrorModel, Unit>> call() {
    return _repository.signOut();
  }
}
