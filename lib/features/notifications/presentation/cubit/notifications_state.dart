import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/app_notification_entity.dart';
import '../../domain/entities/notification_inbox_item_entity.dart';

enum NotificationsViewMode {
  list,
  empty,
  permission,
  failure,
  unavailable,
  loading,
}

enum NotificationFilter { all, unreadOnly }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.viewMode = NotificationsViewMode.loading,
    this.filter = NotificationFilter.all,
    this.items = const [],
    this.error,
    this.actionError,
    this.serviceError,
    this.pendingNavigation,
  });

  final NotificationsViewMode viewMode;
  final NotificationFilter filter;
  final List<NotificationInboxItemEntity> items;
  final AppErrorModel? error;
  final AppErrorModel? actionError;
  final AppErrorModel? serviceError;
  final AppNotificationEntity? pendingNavigation;

  int get unreadCount => items.where((item) => !item.isRead).length;

  List<NotificationInboxItemEntity> get filteredItems {
    if (filter == NotificationFilter.unreadOnly) {
      return items.where((item) => !item.isRead).toList(growable: false);
    }

    return items;
  }

  NotificationsState copyWith({
    NotificationsViewMode? viewMode,
    NotificationFilter? filter,
    List<NotificationInboxItemEntity>? items,
    AppErrorModel? error,
    AppErrorModel? actionError,
    AppErrorModel? serviceError,
    AppNotificationEntity? pendingNavigation,
    bool clearError = false,
    bool clearActionError = false,
    bool clearServiceError = false,
    bool clearPendingNavigation = false,
  }) {
    return NotificationsState(
      viewMode: viewMode ?? this.viewMode,
      filter: filter ?? this.filter,
      items: items ?? this.items,
      error: clearError ? null : error ?? this.error,
      actionError: clearActionError ? null : actionError ?? this.actionError,
      serviceError: clearServiceError
          ? null
          : serviceError ?? this.serviceError,
      pendingNavigation: clearPendingNavigation
          ? null
          : pendingNavigation ?? this.pendingNavigation,
    );
  }

  @override
  List<Object?> get props => [
    viewMode,
    filter,
    items,
    error,
    actionError,
    serviceError,
    pendingNavigation,
  ];
}
