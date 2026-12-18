import 'dart:async';

import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

abstract final class NotificationErrorHandler {
  const NotificationErrorHandler._();

  static const _networkError = AppErrorModel(
    code: 'notification-no-internet',
    message: 'لا يوجد اتصال بالإنترنت لإعداد الإشعارات.',
    type: AppErrorType.network,
    isRetryable: true,
  );

  static const _permissionDenied = AppErrorModel(
    code: 'notification-permission-denied',
    message: 'لم يتم السماح للتطبيق بإرسال الإشعارات.',
    type: AppErrorType.authorization,
    isRetryable: false,
  );

  static AppErrorModel handle(Object error) {
    if (error is FirebaseAuthException) {
      return FirebaseErrorHandler.handleAuth(error.code);
    }

    if (error is FirebaseException) {
      if (error.plugin == 'cloud_firestore') {
        return FirebaseErrorHandler.handleFirestore(error.code);
      }

      return _handleFirebaseException(error);
    }

    if (error is MissingPluginException) {
      return const AppErrorModel(
        code: 'notification-service-unavailable',
        message: 'خدمة الإشعارات غير متاحة على هذا الجهاز.',
        type: AppErrorType.unsupportedPlatform,
        isRetryable: false,
      );
    }

    if (error is PlatformException) {
      return _handlePlatformException(error);
    }

    if (error is TimeoutException) {
      return const AppErrorModel(
        code: 'notification-timeout',
        message: 'استغرقت عملية الإشعارات وقتًا أطول من المتوقع.',
        type: AppErrorType.timeout,
        isRetryable: true,
      );
    }

    if (error is FormatException) {
      return const AppErrorModel(
        code: 'invalid-notification-data',
        message: 'تعذّر قراءة بيانات الإشعار.',
        type: AppErrorType.validation,
        isRetryable: false,
      );
    }

    if (error is ArgumentError) {
      return invalidGradeId();
    }

    return const AppErrorModel(
      code: 'notification-unknown',
      message: 'حدث خطأ أثناء إعداد الإشعارات، حاول مرة أخرى.',
      type: AppErrorType.unknown,
      isRetryable: true,
    );
  }

  static AppErrorModel invalidGradeId() {
    return const AppErrorModel(
      code: 'invalid-notification-grade-id',
      message: 'تعذّر تحديد الصف الدراسي الخاص بالإشعارات.',
      type: AppErrorType.validation,
      isRetryable: false,
    );
  }

  static AppErrorModel _handleFirebaseException(FirebaseException error) {
    final code = _normalizeCode(error.code);
    final message = (error.message ?? '').toLowerCase();

    if (_isNetworkError(code: code, message: message)) {
      return _networkError;
    }

    return switch (code) {
      'permission-denied' || 'unauthorized' => _permissionDenied,
      'invalid-argument' || 'invalid-topic-name' => const AppErrorModel(
        code: 'invalid-notification-topic',
        message: 'بيانات الاشتراك في إشعارات الصف غير صحيحة.',
        type: AppErrorType.validation,
        isRetryable: false,
      ),
      'too-many-topics' => const AppErrorModel(
        code: 'too-many-notification-topics',
        message: 'تعذّر الاشتراك في إشعارات الصف حاليًا.',
        type: AppErrorType.rateLimit,
        isRetryable: false,
      ),
      'unavailable' ||
      'internal' ||
      'server-unavailable' => const AppErrorModel(
        code: 'notification-server-unavailable',
        message: 'خدمة الإشعارات غير متاحة حاليًا، حاول مرة أخرى.',
        type: AppErrorType.server,
        isRetryable: true,
      ),
      _ => AppErrorModel(
        code: code.isEmpty ? 'notification-firebase-error' : code,
        message: 'تعذّر تنفيذ عملية الإشعارات، حاول مرة أخرى.',
        type: AppErrorType.unknown,
        isRetryable: true,
      ),
    };
  }

  static AppErrorModel _handlePlatformException(PlatformException error) {
    final code = _normalizeCode(error.code);
    final message = (error.message ?? '').toLowerCase();

    if (_isNetworkError(code: code, message: message)) {
      return _networkError;
    }

    if (code.contains('permission') || message.contains('permission')) {
      return _permissionDenied;
    }

    return AppErrorModel(
      code: code.isEmpty ? 'notification-platform-error' : code,
      message: 'تعذّر تشغيل خدمة الإشعارات على الجهاز.',
      type: AppErrorType.unknown,
      isRetryable: true,
    );
  }

  static bool _isNetworkError({required String code, required String message}) {
    return code.contains('network') ||
        message.contains('network') ||
        message.contains('offline') ||
        message.contains('no internet') ||
        message.contains('failed to connect');
  }

  static String _normalizeCode(String code) {
    return code
        .trim()
        .toLowerCase()
        .replaceFirst('firebase_messaging/', '')
        .replaceFirst('messaging/', '')
        .replaceAll('_', '-');
  }
}
