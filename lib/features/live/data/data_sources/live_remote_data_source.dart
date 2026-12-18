import '../models/live_session_model.dart';

abstract interface class LiveRemoteDataSource {
  Stream<LiveSessionModel?> watchLiveSession({
    void Function(String gradeName)? onGradeChanged,
  });
}
