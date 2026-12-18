import '../../models/profile_account_model.dart';

abstract interface class ProfileRemoteDataSource {
  String? get currentUserId;

  Future<ProfileAccountModel?> getProfile({required String userId});

  Future<ProfileAccountModel> updateProfile({
    required String userId,
    required String name,
    required String email,
    required String currentPassword,
  });

  Future<void> signOut();

  Future<void> deleteAccount({required String currentPassword});
}
