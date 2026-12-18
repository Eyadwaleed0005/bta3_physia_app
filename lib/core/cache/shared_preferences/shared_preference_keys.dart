abstract final class SharedPreferenceKeys {
  const SharedPreferenceKeys._();

  static const String hasCompletedOnboarding = 'has_completed_onboarding';
  static const String profileGradeName = 'gradeName';

  static String profileData(String userId) => 'student_profile:data:$userId';

  static String profileAvatar(String userId) =>
      'student_profile:avatar:$userId';
  static const String examAttemptIds = 'exam_attempt:ids';

  static String examAttempt(String resultId) => 'exam_attempt:data:$resultId';
}
