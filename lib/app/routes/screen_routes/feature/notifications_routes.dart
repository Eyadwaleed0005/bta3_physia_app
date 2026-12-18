import 'dart:async';

import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bta3_physia/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class NotificationsRoutes {
  const NotificationsRoutes._();

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.notificationsScreen:
        final cubit = getIt<NotificationsCubit>();
        unawaited(cubit.refresh());

        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider<NotificationsCubit>.value(
            value: cubit,
            child: const NotificationsScreen(),
          ),
        );

      default:
        return null;
    }
  }
}
