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
}
