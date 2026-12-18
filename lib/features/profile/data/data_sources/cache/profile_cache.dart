import 'package:bta3_physia/features/profile/data/models/profile_account_model.dart';

abstract interface class ProfileCache {
  Future<ProfileAccountModel?> readProfile({required String userId});

  Future<void> saveProfile(ProfileAccountModel profile);

  Future<int?> readAvatarIndex({required String userId});

  Future<void> saveAvatarIndex({
    required String userId,
    required int avatarIndex,
  });

  Future<void> clearAccountData({required String userId});
}
