import '../../domain/entities/live_session_entity.dart';

class LiveSessionModel {
  const LiveSessionModel({
    required this.id,
    required this.gradeId,
    required this.meetingUrl,
    this.platformType,
    this.title,
  });

  final String id;
  final String gradeId;
  final Uri meetingUrl;
  final String? platformType;
  final String? title;

  LiveSessionEntity toEntity() {
    return LiveSessionEntity(
      id: id,
      gradeId: gradeId,
      meetingUrl: meetingUrl,
      platformType: platformType,
      title: title,
    );
  }
}
