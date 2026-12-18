import 'package:bta3_physia/features/notifications/data/local/flutter_local_notification_data_source.dart';
import 'package:bta3_physia/features/notifications/data/local/local_notification_data_source.dart';
import 'package:bta3_physia/features/notifications/data/local/notification_topic_local_data_source.dart';
import 'package:bta3_physia/features/notifications/data/local/secure_notification_topic_local_data_source.dart';
import 'package:bta3_physia/features/notifications/data/remote/firebase_notification_inbox_data_source.dart';
import 'package:bta3_physia/features/notifications/data/remote/firebase_notification_remote_data_source.dart';
import 'package:bta3_physia/features/notifications/data/remote/notification_inbox_data_source.dart';
import 'package:bta3_physia/features/notifications/data/remote/notification_remote_data_source.dart';
import 'package:bta3_physia/features/notifications/data/repositories/notification_inbox_repository_impl.dart';
import 'package:bta3_physia/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:bta3_physia/features/notifications/domain/repositories/notification_inbox_repository.dart';
import 'package:bta3_physia/features/notifications/domain/repositories/notification_repository.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/get_initial_notification_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/initialize_notifications_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/mark_all_notifications_as_read_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/mark_notification_as_read_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/show_local_notification_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/stream_foreground_notifications_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/stream_opened_notifications_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/sync_notification_grade_topic_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/unsubscribe_notification_grade_topic_use_case.dart';
import 'package:bta3_physia/features/notifications/domain/use_cases/watch_my_notifications_use_case.dart';
import 'package:bta3_physia/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';

void registerNotificationsDependencies(GetIt getIt) {
  getIt.registerLazySingleton<LocalNotificationDataSource>(
    () => FlutterLocalNotificationDataSource(
      localNotificationsPlugin: FlutterLocalNotificationsPlugin(),
    ),
  );

  getIt.registerLazySingleton<NotificationTopicLocalDataSource>(
    () => const SecureNotificationTopicLocalDataSource(),
  );

  getIt.registerLazySingleton<NotificationRemoteDataSource>(
    () => FirebaseNotificationRemoteDataSource(
      firebaseMessaging: FirebaseMessaging.instance,
    ),
  );

  getIt.registerLazySingleton<NotificationInboxDataSource>(
    () => FirebaseNotificationInboxDataSource(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    ),
  );

  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: getIt<NotificationRemoteDataSource>(),
      localNotificationDataSource: getIt<LocalNotificationDataSource>(),
      topicLocalDataSource: getIt<NotificationTopicLocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<NotificationInboxRepository>(
    () => NotificationInboxRepositoryImpl(
      dataSource: getIt<NotificationInboxDataSource>(),
    ),
  );

  getIt.registerLazySingleton<InitializeNotificationsUseCase>(
    () => InitializeNotificationsUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<SyncNotificationGradeTopicUseCase>(
    () => SyncNotificationGradeTopicUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<UnsubscribeNotificationGradeTopicUseCase>(
    () => UnsubscribeNotificationGradeTopicUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<StreamForegroundNotificationsUseCase>(
    () => StreamForegroundNotificationsUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<StreamOpenedNotificationsUseCase>(
    () => StreamOpenedNotificationsUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<GetInitialNotificationUseCase>(
    () => GetInitialNotificationUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<ShowLocalNotificationUseCase>(
    () => ShowLocalNotificationUseCase(
      repository: getIt<NotificationRepository>(),
    ),
  );

  getIt.registerLazySingleton<WatchMyNotificationsUseCase>(
    () => WatchMyNotificationsUseCase(
      repository: getIt<NotificationInboxRepository>(),
    ),
  );

  getIt.registerLazySingleton<MarkNotificationAsReadUseCase>(
    () => MarkNotificationAsReadUseCase(
      repository: getIt<NotificationInboxRepository>(),
    ),
  );

  getIt.registerLazySingleton<MarkAllNotificationsAsReadUseCase>(
    () => MarkAllNotificationsAsReadUseCase(
      repository: getIt<NotificationInboxRepository>(),
    ),
  );

  getIt.registerLazySingleton<NotificationsCubit>(
    () => NotificationsCubit(
      initializeNotificationsUseCase: getIt<InitializeNotificationsUseCase>(),
      syncNotificationGradeTopicUseCase:
          getIt<SyncNotificationGradeTopicUseCase>(),
      unsubscribeNotificationGradeTopicUseCase:
          getIt<UnsubscribeNotificationGradeTopicUseCase>(),
      streamForegroundNotificationsUseCase:
          getIt<StreamForegroundNotificationsUseCase>(),
      streamOpenedNotificationsUseCase:
          getIt<StreamOpenedNotificationsUseCase>(),
      getInitialNotificationUseCase: getIt<GetInitialNotificationUseCase>(),
      showLocalNotificationUseCase: getIt<ShowLocalNotificationUseCase>(),
      watchMyNotificationsUseCase: getIt<WatchMyNotificationsUseCase>(),
      markNotificationAsReadUseCase: getIt<MarkNotificationAsReadUseCase>(),
      markAllNotificationsAsReadUseCase:
          getIt<MarkAllNotificationsAsReadUseCase>(),
    ),
    dispose: (cubit) => cubit.close(),
  );
}
