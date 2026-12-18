import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/profile_account_entity.dart';

class ProfileAccountModel extends Equatable {
  const ProfileAccountModel({
    required this.id,
    required this.name,
    required this.email,
    required this.grade,
    this.gradeId = '',
    this.avatarIndex = 0,
  });

  final String id;
  final String name;
  final String email;
  final String grade;
  final String gradeId;
  final int avatarIndex;

  static ProfileAccountModel? tryFromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final name = _nonEmptyString(data[FirestoreFields.name]);
    final email = _nonEmptyString(data[FirestoreFields.email]);
    final gradeId = _nonEmptyString(data[FirestoreFields.gradeId]);

    if (name == null || email == null || gradeId == null) {
      return null;
    }

    return ProfileAccountModel(
      id: id,
      name: name,
      email: email,
      gradeId: gradeId,
      grade: '',
    );
  }

  ProfileAccountEntity toEntity() {
    return ProfileAccountEntity(
      id: id,
      name: name,
      email: email,
      gradeId: gradeId,
      gradeName: grade.isEmpty ? null : grade,
      avatarIndex: avatarIndex,
    );
  }

  ProfileAccountModel copyWith({
    String? id,
    String? name,
    String? email,
    String? grade,
    String? gradeId,
    int? avatarIndex,
  }) {
    return ProfileAccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      grade: grade ?? this.grade,
      gradeId: gradeId ?? this.gradeId,
      avatarIndex: avatarIndex ?? this.avatarIndex,
    );
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) return null;

    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  @override
  List<Object?> get props => [id, name, email, grade, gradeId, avatarIndex];
}
