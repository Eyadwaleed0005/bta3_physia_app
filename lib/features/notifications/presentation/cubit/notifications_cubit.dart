import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_notification_entity.dart';
import '../../domain/entities/notification_inbox_item_entity.dart';
import '../../domain/use_cases/get_initial_notification_use_case.dart';
import '../../domain/use_cases/initialize_notifications_use_case.dart';
import '../../domain/use_cases/mark_all_notifications_as_read_use_case.dart';
import '../../domain/use_cases/mark_notification_as_read_use_case.dart';
import '../../domain/use_cases/show_local_notification_use_case.dart';
import '../../domain/use_cases/stream_foreground_notifications_use_case.dart';
import '../../domain/use_cases/stream_opened_notifications_use_case.dart';
import '../../domain/use_cases/sync_notification_grade_topic_use_case.dart';
import '../../domain/use_cases/unsubscribe_notification_grade_topic_use_case.dart';
import '../../domain/use_cases/watch_my_notifications_use_case.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required InitializeNotificationsUseCase initializeNotificationsUseCase,
    required SyncNotificationGradeTopicUseCase
    syncNotificationGradeTopicUseCase,
    required UnsubscribeNotificationGradeTopicUseCase
    unsubscribeNotificationGradeTopicUseCase,
    required StreamForegroundNotificationsUseCase
    streamForegroundNotificationsUseCase,
    required StreamOpenedNotificationsUseCase streamOpenedNotificationsUseCase,
    required GetInitialNotificationUseCase getInitialNotificationUseCase,
    required ShowLocalNotificationUseCase showLocalNotificationUseCase,
    required WatchMyNotificationsUseCase watchMyNotificationsUseCase,
    required MarkNotificationAsReadUseCase markNotificationAsReadUseCase,
    required MarkAllNotificationsAsReadUseCase
    markAllNotificationsAsReadUseCase,
  }) : _initializeNotifications = initializeNotificationsUseCase,
       _syncGradeTopic = syncNotificationGradeTopicUseCase,
       _unsubscribeFromGradeTopic = unsubscribeNotificationGradeTopicUseCase,
       _streamForegroundNotifications = streamForegroundNotificationsUseCase,
       _streamOpenedNotifications = streamOpenedNotificationsUseCase,
       _getInitialNotification = getInitialNotificationUseCase,
       _showLocalNotification = showLocalNotificationUseCase,
       _watchMyNotifications = watchMyNotificationsUseCase,
       _markNotificationAsRead = markNotificationAsReadUseCase,
       _markAllNotificationsAsRead = markAllNotificationsAsReadUseCase,
       super(const NotificationsState());

  final InitializeNotificationsUseCase _initializeNotifications;
  final SyncNotificationGradeTopicUseCase _syncGradeTopic;
  final UnsubscribeNotificationGradeTopicUseCase _unsubscribeFromGradeTopic;
  final StreamForegroundNotificationsUseCase _streamForegroundNotifications;
  final StreamOpenedNotificationsUseCase _streamOpenedNotifications;
  final GetInitialNotificationUseCase _getInitialNotification;
  final ShowLocalNotificationUseCase _showLocalNotification;
  final WatchMyNotificationsUseCase _watchMyNotifications;
  final MarkNotificationAsReadUseCase _markNotificationAsRead;
  final MarkAllNotificationsAsReadUseCase _markAllNotificationsAsRead;

  StreamSubscription<Either<AppErrorModel, AppNotificationEntity>>?
  _foregroundSubscription;
  StreamSubscription<Either<AppErrorModel, AppNotificationEntity>>?
  _openedSubscription;
  StreamSubscription<Either<AppErrorModel, List<NotificationInboxItemEntity>>>?
  _inboxSubscription;

  bool _isInitializing = false;
  bool _isInitialized = false;
  bool _isListening = false;
  bool _isUnsubscribing = false;
  bool _isClosing = false;
  int _inboxVersion = 0;

  bool get _canEmit => !_isClosing && !isClosed;

  Future<void> initialize() async {
    if (!_canEmit || _isInitializing || _isInitialized) return;

    _isInitializing = true;

    try {
      _listenForPushNotifications();

      final result = await _initializeNotifications();
      if (!_canEmit) return;

      await result.fold<Future<void>>(
        (error) async => _reportServiceError(error),
        (_) async {
          emit(state.copyWith(clearServiceError: true));

          _isInitialized = true;

          final initialResult = await _getInitialNotification();
          if (!_canEmit) return;

          initialResult.fold<void>(_reportServiceError, (notification) {
            if (notification != null && state.pendingNavigation == null) {
              _requestNavigation(notification);
            }
          });
        },
      );
    } finally {
      _isInitializing = false;
    }
  }

  void _listenForPushNotifications() {
    if (_isListening) return;

    _isListening = true;

    _foregroundSubscription = _streamForegroundNotifications().listen(
      _handleForegroundResult,
    );

    _openedSubscription = _streamOpenedNotifications().listen(
      (result) => result.fold<void>(_reportServiceError, _requestNavigation),
    );
  }

  Future<void> syncGradeTopic({required String gradeId}) async {
    if (!_canEmit || _isUnsubscribing) return;

    final result = await _syncGradeTopic(gradeId: gradeId);
    if (!_canEmit || _isUnsubscribing) return;

    result.fold<void>(
      _reportServiceError,
      (_) => emit(state.copyWith(clearServiceError: true)),
    );
  }

  Future<bool> unsubscribeFromCurrentGradeTopic() async {
    if (!_canEmit || _isUnsubscribing) return false;

    _isUnsubscribing = true;

    try {
      await clearInbox();

      final result = await _unsubscribeFromGradeTopic();
      if (!_canEmit) return false;

      return result.fold<bool>((error) {
        _reportServiceError(error);
        return false;
      }, (_) => true);
    } finally {
      _isUnsubscribing = false;
    }
  }

  Future<void> refresh() async {
    if (!_canEmit || _isUnsubscribing) return;

    final version = ++_inboxVersion;
    final previousSubscription = _inboxSubscription;
    _inboxSubscription = null;

    emit(
      state.copyWith(
        viewMode: NotificationsViewMode.loading,
        items: const [],
        clearError: true,
        clearActionError: true,
      ),
    );

    await previousSubscription?.cancel();
    if (!_canEmit || version != _inboxVersion) return;

    _inboxSubscription = _watchMyNotifications().listen((result) {
      if (!_canEmit || version != _inboxVersion) return;

      result.fold<void>(
        (error) => emit(
          state.copyWith(
            viewMode: NotificationsViewMode.failure,
            items: const [],
            error: error,
          ),
        ),
        (items) => emit(
          state.copyWith(
            viewMode: items.isEmpty
                ? NotificationsViewMode.empty
                : NotificationsViewMode.list,
            items: List<NotificationInboxItemEntity>.unmodifiable(items),
            clearError: true,
          ),
        ),
      );
    });
  }

  Future<void> clearInbox() async {
    _inboxVersion++;

    final subscription = _inboxSubscription;
    _inboxSubscription = null;

    if (_canEmit) {
      emit(
        state.copyWith(
          viewMode: NotificationsViewMode.loading,
          filter: NotificationFilter.all,
          items: const [],
          clearError: true,
          clearActionError: true,
          clearPendingNavigation: true,
        ),
      );
    }

    await subscription?.cancel();
  }

  void setFilter(NotificationFilter filter) {
    if (_canEmit) emit(state.copyWith(filter: filter));
  }

  void setViewMode(NotificationsViewMode mode) {
    if (!_canEmit) return;

    if (mode == NotificationsViewMode.list) {
      unawaited(refresh());
      return;
    }

    emit(state.copyWith(viewMode: mode));
  }

  Future<void> markItemAsRead(String eventId) async {
    if (!_canEmit || _isUnsubscribing) return;

    final version = _inboxVersion;
    emit(state.copyWith(clearActionError: true));

    final result = await _markNotificationAsRead(eventId: eventId);
    _handleReadResult(result, version);
  }

  Future<void> markAllAsRead() async {
    if (!_canEmit || _isUnsubscribing) return;

    final eventIds = state.items
        .where((item) => !item.isRead)
        .map((item) => item.notification.eventId)
        .toSet();

    if (eventIds.isEmpty) return;

    final version = _inboxVersion;
    emit(state.copyWith(clearActionError: true));

    final result = await _markAllNotificationsAsRead(eventIds: eventIds);
    _handleReadResult(result, version);
  }

  void _handleReadResult(Either<AppErrorModel, void> result, int version) {
    if (!_canEmit || version != _inboxVersion) return;

    result.fold<void>(
      (error) => emit(state.copyWith(actionError: error)),
      (_) {},
    );
  }

  Future<void> _handleForegroundResult(
    Either<AppErrorModel, AppNotificationEntity> result,
  ) async {
    if (!_canEmit || _isUnsubscribing) return;

    await result.fold<Future<void>>(
      (error) async => _reportServiceError(error),
      (notification) async {
        final showResult = await _showLocalNotification(
          notification: notification,
        );
        showResult.fold<void>(_reportServiceError, (_) {});
      },
    );
  }

  void _reportServiceError(AppErrorModel error) {
    if (_canEmit) emit(state.copyWith(serviceError: error));
  }

  void _requestNavigation(AppNotificationEntity notification) {
    if (_canEmit && !_isUnsubscribing && notification.canNavigate) {
      emit(state.copyWith(pendingNavigation: notification));
    }
  }

  void navigationHandled() {
    if (_canEmit && state.pendingNavigation != null) {
      emit(state.copyWith(clearPendingNavigation: true));
    }
  }

  void openNotification(AppNotificationEntity notification) {
    _requestNavigation(notification);
  }

  @override
  Future<void> close() async {
    _isClosing = true;

    await clearInbox();
    await _foregroundSubscription?.cancel();
    await _openedSubscription?.cancel();
    await super.close();
  }
}
