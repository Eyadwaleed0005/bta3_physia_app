import '../error_model/app_error_model.dart';
import 'firebase_error_codes.dart';

abstract final class FirebaseErrorHandler {
  static AppErrorModel handleFirestore(String code) {
    return switch (code) {
      FirebaseErrorCodes.permissionDenied => const AppErrorModel(
        code: FirebaseErrorCodes.accessDenied,
        message: 'ليس لديك صلاحية لعرض هذه البيانات.',
        type: AppErrorType.authorization,
        isRetryable: false,
      ),
      FirebaseErrorCodes.unauthenticated => const AppErrorModel(
        code: FirebaseErrorCodes.authenticationRequired,
        message: 'سجّل الدخول للمتابعة.',
        type: AppErrorType.authentication,
        isRetryable: false,
      ),
      FirebaseErrorCodes.unavailable => const AppErrorModel(
        code: FirebaseErrorCodes.serviceUnavailable,
        message: 'الخدمة غير متاحة حاليًا. حاول مرة أخرى لاحقًا.',
        type: AppErrorType.server,
        isRetryable: true,
      ),
      FirebaseErrorCodes.deadlineExceeded => const AppErrorModel(
        code: FirebaseErrorCodes.requestTimeout,
        message: 'انتهت مهلة الطلب. حاول مرة أخرى.',
        type: AppErrorType.timeout,
        isRetryable: true,
      ),
      FirebaseErrorCodes.invalidHomeData => const AppErrorModel(
        code: FirebaseErrorCodes.invalidHomeData,
        message: 'تعذّر قراءة بيانات الصفحة الرئيسية.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
      _ => const AppErrorModel(
        code: FirebaseErrorCodes.unexpectedError,
        message: 'حدث خطأ أثناء تحميل البيانات.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
    };
  }

  static AppErrorModel handleAuth(String code) {
    return switch (code) {
      FirebaseErrorCodes.unauthenticated => handleFirestore(code),
      FirebaseErrorCodes.invalidCredential => const AppErrorModel(
        code: FirebaseErrorCodes.invalidCredentials,
        message: 'تحقّق من البريد الإلكتروني وكلمة المرور.',
        type: AppErrorType.authentication,
        isRetryable: false,
      ),
      FirebaseErrorCodes.emailAlreadyInUse => const AppErrorModel(
        code: FirebaseErrorCodes.emailAlreadyInUseAppCode,
        message: 'هذا البريد الإلكتروني مستخدم بالفعل. جرّب تسجيل الدخول.',
        type: AppErrorType.conflict,
        isRetryable: false,
      ),
      FirebaseErrorCodes.userDisabled ||
      FirebaseErrorCodes.accountInactive => const AppErrorModel(
        code: FirebaseErrorCodes.accountInactiveAppCode,
        message: 'حسابك موقوف. تواصل مع المدرّس.',
        type: AppErrorType.authorization,
        isRetryable: false,
      ),
      FirebaseErrorCodes.networkRequestFailed => const AppErrorModel(
        code: FirebaseErrorCodes.networkError,
        message: 'تحقّق من اتصالك بالإنترنت وحاول مرة أخرى.',
        type: AppErrorType.network,
        isRetryable: true,
      ),
      FirebaseErrorCodes.tooManyRequests => const AppErrorModel(
        code: FirebaseErrorCodes.tooManyRequestsAppCode,
        message:
            'تجاوزت الحد المسموح به للمحاولات. انتظر قليلًا ثم حاول مجددًا.',
        type: AppErrorType.rateLimit,
        isRetryable: false,
      ),
      FirebaseErrorCodes.operationNotAllowed => const AppErrorModel(
        code: FirebaseErrorCodes.authOperationNotAllowed,
        message: 'الخدمة غير متاحة حاليًا. تواصل مع الدعم.',
        type: AppErrorType.server,
        isRetryable: false,
      ),
      FirebaseErrorCodes.gradeUnavailable => const AppErrorModel(
        code: FirebaseErrorCodes.gradeUnavailableAppCode,
        message: 'الصف الذي اخترته لم يعد متاحًا. اختر صفًا آخر.',
        type: AppErrorType.validation,
        isRetryable: false,
      ),
      FirebaseErrorCodes.alreadyLoggedIn => const AppErrorModel(
        code: FirebaseErrorCodes.alreadyLoggedInAppCode,
        message: 'توجد جلسة دخول نشطة لهذا الحساب. تواصل مع المدرّس لإنهائها.',
        type: AppErrorType.conflict,
        isRetryable: false,
      ),
      FirebaseErrorCodes.studentProfileMissing => const AppErrorModel(
        code: FirebaseErrorCodes.studentProfileMissingAppCode,
        message: 'تعذّر العثور على ملف الطالب. تواصل مع المدرّس.',
        type: AppErrorType.notFound,
        isRetryable: false,
      ),
      FirebaseErrorCodes.loginUserMissing ||
      FirebaseErrorCodes.registrationUserMissing => const AppErrorModel(
        code: FirebaseErrorCodes.authUserMissing,
        message: 'تعذّر إكمال العملية. تواصل مع الدعم.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
      _ => const AppErrorModel(
        code: FirebaseErrorCodes.unexpectedAuthError,
        message: 'حدث خطأ أثناء تنفيذ العملية.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
    };
  }

  static AppErrorModel handleFunctions(String code, {Object? details}) {
    if (code == FirebaseErrorCodes.failedPrecondition &&
        details is Map &&
        details[FirebaseErrorCodes.functionDetailsCodeKey] ==
            FirebaseErrorCodes.gradeUnavailable) {
      return handleAuth(FirebaseErrorCodes.gradeUnavailable);
    }

    return switch (code) {
      FirebaseErrorCodes.invalidStudentProfileResponse => const AppErrorModel(
        code: FirebaseErrorCodes.invalidStudentProfileResponse,
        message: 'تعذّر تأكيد إنشاء ملف الطالب.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
      FirebaseErrorCodes.unauthenticated ||
      FirebaseErrorCodes.unavailable ||
      FirebaseErrorCodes.deadlineExceeded => handleFirestore(code),
      _ => const AppErrorModel(
        code: FirebaseErrorCodes.studentProfileCreationFailed,
        message: 'تعذّر إنشاء ملف الطالب.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
    };
  }

  static AppErrorModel handleDeleteAccount(String code, {Object? details}) {
    if (code == FirebaseErrorCodes.failedPrecondition &&
        details is Map &&
        details[FirebaseErrorCodes.functionDetailsReasonKey] ==
            FirebaseErrorCodes.requiresRecentLogin) {
      return const AppErrorModel(
        code: FirebaseErrorCodes.requiresRecentLogin,
        message: 'أكّد كلمة المرور الحالية ثم حاول حذف الحساب مرة أخرى.',
        type: AppErrorType.authentication,
        isRetryable: false,
      );
    }

    return switch (code) {
      FirebaseErrorCodes.unauthenticated ||
      FirebaseErrorCodes.unavailable ||
      FirebaseErrorCodes.deadlineExceeded => handleFirestore(code),
      FirebaseErrorCodes.permissionDenied => const AppErrorModel(
        code: FirebaseErrorCodes.accessDenied,
        message: 'ليس لديك صلاحية لحذف هذا الحساب.',
        type: AppErrorType.authorization,
        isRetryable: false,
      ),
      _ => AppErrorModel(
        code: FirebaseErrorCodes.accountDeletionFailed,
        message: 'تعذّر إكمال حذف الحساب.',
        type: AppErrorType.server,
        isRetryable: code == FirebaseErrorCodes.internal,
      ),
    };
  }

  static AppErrorModel handleUpdateEmail(String code, {Object? details}) {
    final reason = details is Map
        ? details[FirebaseErrorCodes.functionDetailsReasonKey]
        : null;

    if (code == FirebaseErrorCodes.internal &&
        reason == FirebaseErrorCodes.profileSyncFailed) {
      return const AppErrorModel(
        code: FirebaseErrorCodes.profileSyncFailed,
        message:
            'اتغيّر إيميل تسجيل الدخول، لكن تعذّر تحديث ملف الطالب. '
            'استخدم الإيميل الجديد عند تسجيل الدخول.',
        type: AppErrorType.server,
        isRetryable: false,
      );
    }

    if (code == FirebaseErrorCodes.failedPrecondition &&
        reason == FirebaseErrorCodes.requiresRecentLogin) {
      return const AppErrorModel(
        code: FirebaseErrorCodes.requiresRecentLogin,
        message: 'أكّد كلمة المرور الحالية ثم حاول مرة أخرى.',
        type: AppErrorType.authentication,
        isRetryable: true,
      );
    }

    return switch (code) {
      FirebaseErrorCodes.alreadyExists => handleAuth(
        FirebaseErrorCodes.emailAlreadyInUse,
      ),
      FirebaseErrorCodes.invalidArgument => const AppErrorModel(
        code: FirebaseErrorCodes.invalidEmail,
        message: 'أدخل بريدًا إلكترونيًا صحيحًا.',
        type: AppErrorType.validation,
        isRetryable: false,
      ),
      FirebaseErrorCodes.notFound => handleAuth(
        FirebaseErrorCodes.studentProfileMissing,
      ),
      FirebaseErrorCodes.invalidExamResultData => const AppErrorModel(
        code: FirebaseErrorCodes.invalidExamResultData,
        message: 'تعذّر عرض النتائج بسبب خطأ في بيانات إحدى النتائج.',
        type: AppErrorType.unknown,
        isRetryable: false,
      ),
      FirebaseErrorCodes.permissionDenied ||
      FirebaseErrorCodes.unauthenticated ||
      FirebaseErrorCodes.unavailable ||
      FirebaseErrorCodes.deadlineExceeded => handleFirestore(code),
      FirebaseErrorCodes.emailUpdatedSessionRefreshFailed =>
        const AppErrorModel(
          code: FirebaseErrorCodes.emailUpdatedSessionRefreshFailed,
          message:
              'تم تغيير البريد الإلكتروني، لكن تعذّر تجديد جلسة تسجيل الدخول. '
              'عنوان الدخول الحالي هو البريد الجديد.',
          type: AppErrorType.authentication,
          isRetryable: false,
        ),
      _ => const AppErrorModel(
        code: FirebaseErrorCodes.emailUpdateFailed,
        message: 'تعذّر تحديث البريد الإلكتروني. حاول مرة أخرى.',
        type: AppErrorType.server,
        isRetryable: true,
      ),
    };
  }

  static AppErrorModel handleInvalidExamAttemptCache() {
    return const AppErrorModel(
      code: FirebaseErrorCodes.invalidExamAttemptCache,
      message: 'المحاولة المحفوظة غير متوافقة مع جلسة الامتحان الحالية.',
      type: AppErrorType.validation,
      isRetryable: false,
    );
  }

  static AppErrorModel handleCachedExamAttemptNotFound() {
    return const AppErrorModel(
      code: FirebaseErrorCodes.cachedExamAttemptNotFound,
      message: 'لا توجد محاولة امتحان محفوظة.',
      type: AppErrorType.notFound,
      isRetryable: false,
    );
  }
}
