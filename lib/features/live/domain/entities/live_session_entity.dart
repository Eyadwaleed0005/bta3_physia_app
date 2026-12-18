class LiveSessionEntity {
  const LiveSessionEntity({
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
}
