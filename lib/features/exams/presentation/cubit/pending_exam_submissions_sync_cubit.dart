import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/retry_pending_exam_submissions_use_case.dart';
import 'pending_exam_submissions_sync_state.dart';

class PendingExamSubmissionsSyncCubit
    extends Cubit<PendingExamSubmissionsSyncState> {
  PendingExamSubmissionsSyncCubit({
    required RetryPendingExamSubmissionsUseCase
    retryPendingExamSubmissionsUseCase,
  }) : _retryPendingExamSubmissions = retryPendingExamSubmissionsUseCase,
       super(const PendingExamSubmissionsSyncInitial());

  final RetryPendingExamSubmissionsUseCase _retryPendingExamSubmissions;

  static const _idleCheckDuration = Duration(seconds: 30);

  static const _failureRetryDurations = <Duration>[
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  Timer? _retryTimer;

  bool _isSyncing = false;
  bool _isClosing = false;
  bool _isAutomaticSyncPaused = false;
  int _consecutiveFailures = 0;

  bool get _canWork => !_isClosing && !isClosed;

  Future<void> initialize() => retryNow();

  void pauseAutomaticSync() {
    if (!_canWork || _isAutomaticSyncPaused) return;

    _isAutomaticSyncPaused = true;
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void resumeAutomaticSync() {
    if (!_canWork || !_isAutomaticSyncPaused) return;

    _isAutomaticSyncPaused = false;
    unawaited(retryNow());
  }

  Future<void> retryNow() async {
    if (!_canWork || _isAutomaticSyncPaused || _isSyncing) return;

    _retryTimer?.cancel();
    _retryTimer = null;
    _isSyncing = true;

    try {
      emit(const PendingExamSubmissionsSyncInProgress());

      final result = await _retryPendingExamSubmissions();

      if (!_canWork) return;

      result.fold<void>(_handleFailure, _handleSuccess);
    } finally {
      _isSyncing = false;
    }
  }

  void _handleSuccess(Unit _) {
    _consecutiveFailures = 0;
    emit(const PendingExamSubmissionsSyncSuccess());
    _scheduleRetry(_idleCheckDuration);
  }

  void _handleFailure(AppErrorModel error) {
    emit(PendingExamSubmissionsSyncFailure(error: error));

    final retryIndex = _consecutiveFailures
        .clamp(0, _failureRetryDurations.length - 1)
        .toInt();

    _consecutiveFailures++;
    _scheduleRetry(_failureRetryDurations[retryIndex]);
  }

  void _scheduleRetry(Duration duration) {
    if (!_canWork || _isAutomaticSyncPaused) return;

    _retryTimer?.cancel();
    _retryTimer = Timer(duration, () {
      unawaited(retryNow());
    });
  }

  @override
  Future<void> close() async {
    if (_isClosing || isClosed) return;

    _isClosing = true;
    _retryTimer?.cancel();
    _retryTimer = null;

    await super.close();
  }
}
