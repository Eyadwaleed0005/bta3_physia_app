import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';

import '../../domain/entities/home_entity.dart';

sealed class HomeState {
  const HomeState({this.studentName, this.gradeName});

  final String? studentName;
  final String? gradeName;
}

final class HomeLoading extends HomeState {
  const HomeLoading({super.studentName, super.gradeName});
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({required this.data, super.studentName, super.gradeName});

  final HomeEntity data;
}

final class HomeFailure extends HomeState {
  const HomeFailure({required this.error, super.studentName, super.gradeName});

  final AppErrorModel error;
}
