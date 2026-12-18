import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/home_entity.dart';
import '../repositories/home_repository.dart';

class GetHomeDataUseCase {
  const GetHomeDataUseCase(this._repository);

  final HomeRepository _repository;

  Future<Either<AppErrorModel, HomeEntity>> call({
    OnHomeHeaderChanged? onHeaderChanged,
  }) {
    return _repository.getHomeData(onHeaderChanged: onHeaderChanged);
  }
}
