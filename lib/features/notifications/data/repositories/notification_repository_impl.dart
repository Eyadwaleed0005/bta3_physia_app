import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/app_notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../error_handler/notification_error_handler.dart';
import '../local/local_notification_data_source.dart';
import '../local/notification_topic_local_data_source.dart';
import '../models/app_notification_model.dart';
import '../remote/notification_remote_data_source.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl({
    required NotificationRemoteDataSource remoteDataSource,
    required LocalNotificationDataSource localNotificationDataSource,
    required NotificationTopicLocalDataSource topicLocalDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localNotificationDataSource = localNotificationDataSource,
       _topicLocalDataSource = topicLocalDataSource;

  final NotificationRemoteDataSource _remoteDataSource;
  final LocalNotificationDataSource _localNotificationDataSource;
  final NotificationTopicLocalDataSource _topicLocalDataSource;

  Future<void> _topicOperations = Future<void>.value();

  @override
  Future<Either<AppErrorModel, void>> initialize() async {
    try {
      await _localNotificationDataSource.initialize(requestPermission: false);
      await _remoteDataSource.requestPermission();

      return const Right(null);
    } catch (error) {
      return Left(NotificationErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, void>> syncGradeTopic({
    required String gradeId,
  }) {
    final normalizedGradeId = gradeId.trim();

    if (normalizedGradeId.isEmpty) {
      return Future.value(Left(NotificationErrorHandler.invalidGradeId()));
    }

    return _runTopicOperation(() async {
      final previousGradeId =
          (await _topicLocalDataSource.getSubscribedGradeId())?.trim();

      // Resubscribing is idempotent and repairs a subscription lost with the
      // previous FCM registration, which the cached grade alone cannot detect.
      await _remoteDataSource.subscribeToGradeTopic(gradeId: normalizedGradeId);

      var previousGradeUnsubscribed = false;

      try {
        if (previousGradeId != null &&
            previousGradeId.isNotEmpty &&
            previousGradeId != normalizedGradeId) {
          await _remoteDataSource.unsubscribeFromGradeTopic(
            gradeId: previousGradeId,
          );
          previousGradeUnsubscribed = true;
        }

        await _topicLocalDataSource.saveSubscribedGradeId(
          gradeId: normalizedGradeId,
        );
      } catch (_) {
        try {
          await _remoteDataSource.unsubscribeFromGradeTopic(
            gradeId: normalizedGradeId,
          );
        } catch (_) {
          // Preserve the original switch error.
        }

        if (previousGradeUnsubscribed && previousGradeId != null) {
          try {
            await _remoteDataSource.subscribeToGradeTopic(
              gradeId: previousGradeId,
            );
          } catch (_) {
            // Preserve the original switch error.
          }
        }

        rethrow;
      }
    });
  }

  @override
  Future<Either<AppErrorModel, void>> unsubscribeFromCurrentGradeTopic() {
    return _runTopicOperation(() async {
      final gradeId = (await _topicLocalDataSource.getSubscribedGradeId())
          ?.trim();

      if (gradeId == null || gradeId.isEmpty) return;

      await _remoteDataSource.unsubscribeFromGradeTopic(gradeId: gradeId);
      await _topicLocalDataSource.clearSubscribedGradeId();
    });
  }

  Future<Either<AppErrorModel, void>> _runTopicOperation(
    Future<void> Function() operation,
  ) {
    final result = _topicOperations.then<Either<AppErrorModel, void>>((
      _,
    ) async {
      try {
        await operation();
        return const Right(null);
      } catch (error) {
        return Left(NotificationErrorHandler.handle(error));
      }
    });

    _topicOperations = result.then<void>((_) {});
    return result;
  }

  @override
  Stream<Either<AppErrorModel, AppNotificationEntity>>
  streamForegroundNotifications() {
    return _notificationResults(
      _remoteDataSource.streamForegroundNotifications,
    );
  }

  @override
  Stream<Either<AppErrorModel, AppNotificationEntity>>
  streamOpenedNotifications() {
    late final StreamController<Either<AppErrorModel, AppNotificationEntity>>
    controller;

    final subscriptions =
        <StreamSubscription<Either<AppErrorModel, AppNotificationEntity>>>[];
    var remainingStreams = 2;

    void onStreamDone() {
      remainingStreams--;
      if (remainingStreams == 0) {
        unawaited(controller.close());
      }
    }

    controller = StreamController<Either<AppErrorModel, AppNotificationEntity>>(
      onListen: () {
        subscriptions.add(
          _notificationResults(_remoteDataSource.streamOpenedNotifications)
              .listen(controller.add, onDone: onStreamDone),
        );

        subscriptions.add(
          _notificationResults(
            _localNotificationDataSource.streamOpenedNotifications,
          ).listen(controller.add, onDone: onStreamDone),
        );
      },
      onPause: () {
        for (final subscription in subscriptions) {
          subscription.pause();
        }
      },
      onResume: () {
        for (final subscription in subscriptions) {
          subscription.resume();
        }
      },
      onCancel: () async {
        await Future.wait(
          subscriptions.map((subscription) => subscription.cancel()),
        );
      },
    );

    return controller.stream;
  }

  Stream<Either<AppErrorModel, AppNotificationEntity>> _notificationResults(
    Stream<AppNotificationModel> Function() createStream,
  ) async* {
    try {
      yield* createStream().transform(
        StreamTransformer<
          AppNotificationModel,
          Either<AppErrorModel, AppNotificationEntity>
        >.fromHandlers(
          handleData: (notification, sink) {
            sink.add(Right(notification.toEntity()));
          },
          handleError: (error, stackTrace, sink) {
            sink.add(Left(NotificationErrorHandler.handle(error)));
          },
        ),
      );
    } catch (error) {
      yield Left(NotificationErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, AppNotificationEntity?>>
  getInitialNotification() async {
    try {
      final localNotification = await _localNotificationDataSource
          .getInitialNotification();

      if (localNotification != null) {
        return Right(localNotification.toEntity());
      }

      final remoteNotification = await _remoteDataSource
          .getInitialNotification();

      return Right(remoteNotification?.toEntity());
    } catch (error) {
      return Left(NotificationErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, void>> showLocalNotification({
    required AppNotificationEntity notification,
  }) async {
    try {
      await _localNotificationDataSource.showNotification(
        notification: AppNotificationModel.fromEntity(notification),
      );

      return const Right(null);
    } catch (error) {
      return Left(NotificationErrorHandler.handle(error));
    }
  }
}
