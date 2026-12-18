abstract final class FirebaseErrorCodes {
  static const String permissionDenied = 'permission-denied';
  static const String unauthenticated = 'unauthenticated';
  static const String unavailable = 'unavailable';
  static const String deadlineExceeded = 'deadline-exceeded';

  static const String invalidEmail = 'invalid-email';
  static const String invalidCredential = 'invalid-credential';
  static const String emailAlreadyInUse = 'email-already-in-use';
  static const String weakPassword = 'weak-password';
  static const String userDisabled = 'user-disabled';
  static const String networkRequestFailed = 'network-request-failed';
  static const String tooManyRequests = 'too-many-requests';
  static const String operationNotAllowed = 'operation-not-allowed';

  static const String registrationUserMissing = 'registration-user-missing';
  static const String gradeUnavailable = 'grade-unavailable';
  static const String loginUserMissing = 'login-user-missing';
  static const String studentProfileMissing = 'student-profile-missing';
  static const String accountInactive = 'account-inactive';
  static const String alreadyLoggedIn = 'already-logged-in';

  static const String failedPrecondition = 'failed-precondition';
  static const String invalidStudentProfileResponse =
      'invalid-student-profile-response';
  static const String functionDetailsCodeKey = 'code';

  static const String accessDenied = 'access_denied';
  static const String authenticationRequired = 'authentication_required';
  static const String serviceUnavailable = 'service_unavailable';
  static const String requestTimeout = 'request_timeout';
  static const String unexpectedError = 'unexpected_error';
  static const String invalidHomeData = 'invalid_home_data';

  static const String invalidCredentials = 'invalid_credentials';
  static const String emailAlreadyInUseAppCode = 'email_already_in_use';
  static const String accountInactiveAppCode = 'account_inactive';
  static const String networkError = 'network_error';
  static const String tooManyRequestsAppCode = 'too_many_requests';
  static const String authOperationNotAllowed = 'auth_operation_not_allowed';
  static const String gradeUnavailableAppCode = 'grade_unavailable';
  static const String alreadyLoggedInAppCode = 'already_logged_in';
  static const String studentProfileMissingAppCode = 'student_profile_missing';
  static const String authUserMissing = 'auth_user_missing';
  static const String unexpectedAuthError = 'unexpected_auth_error';
  static const String internal = 'internal';
  static const String requiresRecentLogin = 'requires-recent-login';
  static const String functionDetailsReasonKey = 'reason';
  static const String accountDeletionFailed = 'account-deletion-failed';
  static const String alreadyExists = 'already-exists';
  static const String invalidArgument = 'invalid-argument';
  static const String notFound = 'not-found';
  static const String profileSyncFailed = 'profile-sync-failed';
  static const String emailUpdateFailed = 'email-update-failed';
  static const String emailUpdatedSessionRefreshFailed =
      'email-updated-session-refresh-failed';

  static const String studentProfileCreationFailed =
      'student_profile_creation_failed';

  static const String invalidExamResultData = 'invalid-exam-result-data';
  static const String invalidExamAttemptCache = 'invalid_exam_attempt_cache';
  static const String cachedExamAttemptNotFound = 'cached_exam_attempt_not_found';
}
