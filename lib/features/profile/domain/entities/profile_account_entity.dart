import 'package:equatable/equatable.dart';

class ProfileAccountEntity extends Equatable {
  const ProfileAccountEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.gradeId,
    this.gradeName,
    this.avatarIndex = 0,
  });

  final String id;
  final String name;
  final String email;
  final String gradeId;
  final String? gradeName;
  final int avatarIndex;

  @override
  List<Object?> get props => [id, name, email, gradeId, gradeName, avatarIndex];
}
