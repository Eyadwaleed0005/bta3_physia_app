import 'dart:convert';

import 'package:bta3_physia/core/cache/shared_preferences/shared_preference_keys.dart';
import 'package:bta3_physia/core/cache/shared_preferences/shared_preferences.dart';
import 'package:bta3_physia/core/firebase/firestore/firestore_fields.dart';
import 'package:bta3_physia/features/profile/data/models/profile_account_model.dart';

import 'profile_cache.dart';

class SharedPreferencesProfileCache implements ProfileCache {
  const SharedPreferencesProfileCache();

  @override
  Future<ProfileAccountModel?> readProfile({
    required String userId,
  }) async {
    final value = await SharedPreferencesHelper.getString(
      key: SharedPreferenceKeys.profileData(userId),
    );

    if (value == null) return null;

    try {
      final data = jsonDecode(value);

      if (data is! Map<String, dynamic>) return null;

      final profile = ProfileAccountModel.tryFromMap(
        id: userId,
        data: data,
      );
      final gradeName = data[SharedPreferenceKeys.profileGradeName];

      return profile?.copyWith(
        grade: gradeName is String ? gradeName : '',
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> saveProfile(ProfileAccountModel profile) {
    return SharedPreferencesHelper.saveString(
      key: SharedPreferenceKeys.profileData(profile.id),
      value: jsonEncode({
        FirestoreFields.name: profile.name,
        FirestoreFields.email: profile.email,
        FirestoreFields.gradeId: profile.gradeId,
        SharedPreferenceKeys.profileGradeName: profile.grade,
      }),
    );
  }

  @override
  Future<int?> readAvatarIndex({
    required String userId,
  }) {
    return SharedPreferencesHelper.getInt(
      key: SharedPreferenceKeys.profileAvatar(userId),
    );
  }

  @override
  Future<void> saveAvatarIndex({
    required String userId,
    required int avatarIndex,
  }) {
    return SharedPreferencesHelper.saveInt(
      key: SharedPreferenceKeys.profileAvatar(userId),
      value: avatarIndex,
    );
  }

  @override
  Future<void> clearAccountData({
    required String userId,
  }) async {
    await Future.wait([
      SharedPreferencesHelper.removeData(
        key: SharedPreferenceKeys.profileData(userId),
      ),
      SharedPreferencesHelper.removeData(
        key: SharedPreferenceKeys.profileAvatar(userId),
      ),
    ]);
  }
}