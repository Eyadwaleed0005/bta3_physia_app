import 'package:bta3_physia/features/grades/domain/entities/grade_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/get_home_data_use_case.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required GetHomeDataUseCase getHomeDataUseCase})
    : _getHomeDataUseCase = getHomeDataUseCase,
      super(const HomeLoading());

  final GetHomeDataUseCase _getHomeDataUseCase;

  bool _isLoading = false;
  String? _studentName;
  String? _gradeName;

  Future<void> loadHomeData() async {
    if (isClosed || _isLoading) return;

    _isLoading = true;

    try {
      _emitLoading();

      final result = await _getHomeDataUseCase(onHeaderChanged: _updateHeader);

      if (isClosed) return;

      emit(
        result.fold<HomeState>(
          (error) => HomeFailure(
            error: error,
            studentName: _studentName,
            gradeName: _gradeName,
          ),
          (data) => HomeLoaded(
            data: data,
            studentName: _studentName,
            gradeName: _gradeName,
          ),
        ),
      );
    } finally {
      _isLoading = false;
    }
  }

  void _updateHeader({String? studentName, GradeEntity? grade}) {
    if (isClosed) return;

    final nextStudentName = studentName ?? _studentName;
    final nextGradeName = grade?.name ?? _gradeName;

    if (nextStudentName == _studentName && nextGradeName == _gradeName) return;

    _studentName = nextStudentName;
    _gradeName = nextGradeName;
    _emitLoading();
  }

  void _emitLoading() {
    emit(HomeLoading(studentName: _studentName, gradeName: _gradeName));
  }

  Future<void> refresh() => loadHomeData();
}
