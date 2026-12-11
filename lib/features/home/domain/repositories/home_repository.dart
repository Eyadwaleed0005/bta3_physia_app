import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/home_entity.dart';

abstract interface class HomeRepository {
  Future<Either<AppErrorModel, HomeEntity>> getHomeData({
    OnHomeHeaderChanged? onHeaderChanged,
  });
}
