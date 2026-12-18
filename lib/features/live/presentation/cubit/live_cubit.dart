import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/helper/launch_url.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/live_session_entity.dart';
import '../../domain/use_cases/watch_live_session_use_case.dart';
import 'live_state.dart';

class LiveCubit extends Cubit<LiveState> {
  LiveCubit({required WatchLiveSessionUseCase watchLiveSessionUseCase})
    : _watchLiveSessionUseCase = watchLiveSessionUseCase,
      super(const LiveState());

  static const Duration openingHandoffDuration = Duration(seconds: 4);
  static const Duration _cancelTimeout = Duration(seconds: 1);
  static const Duration _firstResultTimeout = Duration(seconds: 10);

  final WatchLiveSessionUseCase _watchLiveSessionUseCase;

  StreamSubscription<Either<AppErrorModel, LiveSessionEntity?>>?
  _liveSubscription;

  Timer? _firstResultTimer;
  Timer? _openingTimer;
  bool _isRefreshing = false;
  bool _isClosing = false;
  int _watchGeneration = 0;

  Future<void> refresh() async {
    if (isClosed || _isClosing || _isRefreshing) return;

    _isRefreshing = true;
    final generation = ++_watchGeneration;

    _firstResultTimer?.cancel();
    _cancelOpeningTimer();
    emit(LiveState(gradeName: state.gradeName));

    try {
      await _cancelLiveSubscription();

      if (isClosed || _isClosing) return;

      _firstResultTimer = Timer(_firstResultTimeout, _onNoFirstResult);

      _liveSubscription =
          _watchLiveSessionUseCase(
            onGradeChanged: (gradeName) {
              if (isClosed || _isClosing || generation != _watchGeneration) {
                return;
              }

              emit(state.copyWith(gradeName: gradeName));
            },
          ).listen(
            _onLiveResult,
            onError: (Object error, StackTrace stackTrace) =>
                _showWatchFailure(),
            onDone: _onNoFirstResult,
          );
    } catch (_) {
      _showWatchFailure();
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _cancelLiveSubscription() async {
    final subscription = _liveSubscription;
    _liveSubscription = null;

    if (subscription == null) return;

    await subscription.cancel().timeout(_cancelTimeout, onTimeout: () {});
  }

  void _onNoFirstResult() {
    if (state.viewMode == LiveViewMode.loading) {
      _showWatchFailure();
    }
  }

  void _showWatchFailure() {
    if (isClosed || _isClosing) return;

    _firstResultTimer?.cancel();
    _cancelOpeningTimer();

    emit(LiveState(viewMode: LiveViewMode.failure, gradeName: state.gradeName));
  }

  void _onLiveResult(Either<AppErrorModel, LiveSessionEntity?> result) {
    if (isClosed || _isClosing) return;

    _firstResultTimer?.cancel();
    _cancelOpeningTimer();

    emit(
      result.fold<LiveState>(
        (error) => LiveState(
          viewMode: LiveViewMode.failure,
          error: error,
          gradeName: state.gradeName,
        ),
        (session) => LiveState(
          viewMode: LiveViewMode.success,
          session: session,
          gradeName: state.gradeName,
        ),
      ),
    );
  }

  void joinLive() {
    final session = state.session;

    if (isClosed ||
        _isClosing ||
        state.viewMode != LiveViewMode.success ||
        state.isOpening ||
        session == null) {
      return;
    }

    emit(state.copyWith(isOpening: true));
    _openingTimer = Timer(openingHandoffDuration, returnToStream);

    unawaited(
      UrlLauncherHelper.launchSessionUrl(session.meetingUrl.toString()),
    );
  }

  void returnToStream() {
    _cancelOpeningTimer();

    if (isClosed || _isClosing || !state.isOpening) return;

    emit(state.copyWith(isOpening: false));
  }

  void _cancelOpeningTimer() {
    _openingTimer?.cancel();
    _openingTimer = null;
  }

  @override
  Future<void> close() async {
    _isClosing = true;
    _firstResultTimer?.cancel();
    _cancelOpeningTimer();

    try {
      await _cancelLiveSubscription();
    } finally {
      await super.close();
    }
  }
}
