import 'dart:async';

import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/constant/main_navigation_tabs.dart';
import 'package:bta3_physia/features/main_navigation/presentation/cubit/bottom_navigation_cubit.dart';
import 'package:bta3_physia/features/notifications/domain/entities/app_notification_entity.dart';
import 'package:bta3_physia/features/notifications/domain/entities/app_notification_type.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationNavigationHandler extends StatefulWidget {
  const NotificationNavigationHandler({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationNavigationHandler> createState() =>
      _NotificationNavigationHandlerState();
}

class _NotificationNavigationHandlerState
    extends State<NotificationNavigationHandler> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final cubit = context.read<NotificationsCubit>();
      final notification = cubit.state.pendingNavigation;

      if (notification != null) {
        _navigateFromNotification(notification);
      }

      unawaited(cubit.initialize());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<NotificationsCubit, NotificationsState>(
      listenWhen: (previous, current) =>
          current.pendingNavigation != null &&
          previous.pendingNavigation != current.pendingNavigation,
      listener: (_, state) {
        final notification = state.pendingNavigation;

        if (notification != null) {
          _navigateFromNotification(notification);
        }
      },
      child: widget.child,
    );
  }

  void _navigateFromNotification(AppNotificationEntity notification) {
    final cubit = context.read<NotificationsCubit>();

    if (!identical(cubit.state.pendingNavigation, notification)) return;

    final navigator = Navigator.of(context, rootNavigator: true);
    cubit.navigationHandled();

    switch (notification.type) {
      case AppNotificationType.course:
        _openTab(navigator, MainNavigationTabs.courses);
        break;

      case AppNotificationType.liveSession:
        _openTab(navigator, MainNavigationTabs.live);
        break;

      case AppNotificationType.exam:
        _backToMainNavigation(navigator);
        navigator.pushNamed(RouteNames.examsScreen);
        break;

      case AppNotificationType.unknown:
        break;
    }
  }

  void _openTab(NavigatorState navigator, int index) {
    _backToMainNavigation(navigator);
    getIt<BottomNavigationCubit>().changeIndex(index);
  }

  void _backToMainNavigation(NavigatorState navigator) {
    navigator.popUntil(
      (route) =>
          route.settings.name == RouteNames.mainNavigationScreen ||
          route.isFirst,
    );
  }
}
