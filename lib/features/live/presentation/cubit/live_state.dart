import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/live_session_entity.dart';

enum LiveViewMode { loading, success, failure }

class LiveState extends Equatable {
  const LiveState({
    this.viewMode = LiveViewMode.loading,
    this.session,
    this.error,
    this.gradeName,
    this.isOpening = false,
  });

  final LiveViewMode viewMode;
  final LiveSessionEntity? session;
  final AppErrorModel? error;
  final String? gradeName;
  final bool isOpening;

  LiveState copyWith({bool? isOpening, String? gradeName}) {
    return LiveState(
      viewMode: viewMode,
      session: session,
      error: error,
      gradeName: gradeName ?? this.gradeName,
      isOpening: isOpening ?? this.isOpening,
    );
  }

  @override
  List<Object?> get props => [viewMode, session, error, gradeName, isOpening];
}
