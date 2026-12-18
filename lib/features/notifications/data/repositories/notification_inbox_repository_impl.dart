import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';

import '../../domain/entities/notification_inbox_item_entity.dart';
import '../../domain/repositories/notification_inbox_repository.dart';
import '../error_handler/notification_error_handler.dart';
import '../remote/notification_inbox_data_source.dart';

class NotificationInboxRepositoryImpl implements NotificationInboxRepository {
  const NotificationInboxRepositoryImpl({
    required NotificationInboxDataSource dataSource,
  }) : _dataSource = dataSource;

  final NotificationInboxDataSource _dataSource;

  @override
  Stream<Either<AppErrorModel, List<NotificationInboxItemEntity>>>
  watchMyNotifications() async* {
    try {
      yield* _dataSource.watchMyNotifications().transform(
        StreamTransformer<
          List<NotificationInboxItemEntity>,
          Either<AppErrorModel, List<NotificationInboxItemEntity>>
        >.fromHandlers(
          handleData: (items, sink) {
            sink.add(Right(items));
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
  Future<Either<AppErrorModel, void>> markAsRead({
    required String eventId,
  }) async {
    try {
      await _dataSource.markAsRead(eventId: eventId);
      return const Right(null);
    } catch (error) {
      return Left(NotificationErrorHandler.handle(error));
    }
  }

  @override
  Future<Either<AppErrorModel, void>> markAllAsRead({
    required Set<String> eventIds,
  }) async {
    try {
      await _dataSource.markAllAsRead(eventIds: eventIds);
      return const Right(null);
    } catch (error) {
      return Left(NotificationErrorHandler.handle(error));
    }
  }
}
