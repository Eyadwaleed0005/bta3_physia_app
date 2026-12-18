import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../entities/live_session_entity.dart';

abstract interface class LiveRepository {
  Stream<Either<AppErrorModel, LiveSessionEntity?>> watchLiveSession({
    void Function(String gradeName)? onGradeChanged,
  });
}
