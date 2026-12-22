abstract interface class Launcher {
  Future<bool> callExternalPlatform({
    required String studentName,
    required String studentEmail,
    required String gradeName,
    required String courseName,
  });
}
