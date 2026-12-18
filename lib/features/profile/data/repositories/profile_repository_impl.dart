import 'package:bta3_physia/core/cache/errors/cache_error_handler.dart';
import 'package:bta3_physia/core/cache/errors/cache_error_model.dart';
import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_codes.dart';
import 'package:bta3_physia/core/errors/handlers/firebase_error_handler.dart';
import 'package:cloud_functions/cloud_functions.dart'
    show FirebaseFunctionsException;
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../domain/entities/profile_account_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../data_sources/cache/profile_cache.dart';
import '../data_sources/remote/profile_remote_data_source.dart';
import '../models/profile_account_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl({
    required this._remoteDataSource,
    required this._cache,
  });

  final ProfileRemoteDataSource _remoteDataSource;
  final ProfileCache _cache;

  @override
  Stream<Either<AppErrorModel, ProfileAccountEntity>> loadProfile() async* {
    final userId = _remoteDataSource.currentUserId;

    if (userId == null) {
      yield Left(_unauthenticated());
      return;
    }

    final cached = await _readCachedProfile(userId);

    if (_remoteDataSource.currentUserId != userId) return;

    if (cached != null) {
      final avatarIndex = await _readAvatarIndex(userId);

      if (_remoteDataSource.currentUserId != userId) return;

      yield Right(cached.copyWith(avatarIndex: avatarIndex).toEntity());
    }

    if (_remoteDataSource.currentUserId != userId) return;

    try {
      final fetched = await _remoteDataSource.getProfile(userId: userId);

      if (_remoteDataSource.currentUserId != userId) return;

      if (fetched == null) {
        if (cached == null) {
          yield Left(
            FirebaseErrorHandler.handleAuth(
              FirebaseErrorCodes.studentProfileMissing,
            ),
          );
        }
        return;
      }

      final fresh = _withCachedGrade(fetched, cached);

      if (fresh == cached) return;

      await _saveCachedProfile(fresh);

      final avatarIndex = await _readAvatarIndex(userId);

      if (_remoteDataSource.currentUserId != userId) return;

      yield Right(fresh.copyWith(avatarIndex: avatarIndex).toEntity());
    } on FirebaseAuthException catch (error) {
      if (cached == null && _remoteDataSource.currentUserId == userId) {
        yield Left(FirebaseErrorHandler.handleAuth(error.code));
      }
    } on FirebaseException catch (error) {
      if (cached == null && _remoteDataSource.currentUserId == userId) {
        yield Left(FirebaseErrorHandler.handleFirestore(error.code));
      }
    } catch (_) {
      if (cached == null && _remoteDataSource.currentUserId == userId) {
        yield Left(_unexpectedError());
      }
    }
  }

  @override
  Future<Either<AppErrorModel, ProfileAccountEntity>> updateProfile({
    required String name,
    required String email,
    required String currentPassword,
  }) async {
    final userId = _remoteDataSource.currentUserId;
    if (userId == null) return Left(_unauthenticated());

    try {
      final updated = await _remoteDataSource.updateProfile(
        userId: userId,
        name: name,
        email: email,
        currentPassword: currentPassword,
      );

      final cached = await _readCachedProfile(userId);
      if (_remoteDataSource.currentUserId != userId) {
        return Left(_unauthenticated());
      }

      final profile = _withCachedGrade(updated, cached);
      await _saveCachedProfile(profile);

      final avatarIndex = await _readAvatarIndex(userId);
      if (_remoteDataSource.currentUserId != userId) {
        return Left(_unauthenticated());
      }

      return Right(profile.copyWith(avatarIndex: avatarIndex).toEntity());
    } on FirebaseFunctionsException catch (error) {
      return Left(
        FirebaseErrorHandler.handleUpdateEmail(
          error.code,
          details: error.details,
        ),
      );
    } on FirebaseAuthException catch (error) {
      return Left(FirebaseErrorHandler.handleAuth(error.code));
    } on FirebaseException catch (error) {
      return Left(FirebaseErrorHandler.handleFirestore(error.code));
    } catch (_) {
      return Left(_unexpectedError());
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> saveAvatar({
    required int avatarIndex,
  }) async {
    final userId = _remoteDataSource.currentUserId;

    if (userId == null) return Left(_unauthenticated());

    try {
      await _cache.saveAvatarIndex(userId: userId, avatarIndex: avatarIndex);
      return const Right(unit);
    } catch (_) {
      final error = CacheErrorHandler.handle(CacheErrorType.writeFailed);

      return Left(
        AppErrorModel(
          code: error.type.name,
          message: error.message,
          type: AppErrorType.unknown,
          isRetryable: true,
        ),
      );
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> signOut() async {
    try {
      await _remoteDataSource.signOut();
      return const Right(unit);
    } on FirebaseAuthException catch (error) {
      return Left(FirebaseErrorHandler.handleAuth(error.code));
    } on FirebaseException catch (error) {
      return Left(FirebaseErrorHandler.handleFirestore(error.code));
    } catch (_) {
      return Left(_unexpectedError());
    }
  }

  @override
  Future<Either<AppErrorModel, Unit>> deleteAccount({
    required String currentPassword,
  }) async {
    final userId = _remoteDataSource.currentUserId;

    if (userId == null) return Left(_unauthenticated());

    try {
      await _remoteDataSource.deleteAccount(currentPassword: currentPassword);
    } on FirebaseFunctionsException catch (error) {
      return Left(
        FirebaseErrorHandler.handleDeleteAccount(
          error.code,
          details: error.details,
        ),
      );
    } on FirebaseAuthException catch (error) {
      return Left(FirebaseErrorHandler.handleAuth(error.code));
    } catch (_) {
      return Left(
        FirebaseErrorHandler.handleDeleteAccount(FirebaseErrorCodes.internal),
      );
    }

    try {
      await _cache.clearAccountData(userId: userId);
    } catch (_) {
      // The server has already confirmed account deletion.
    }

    return const Right(unit);
  }

  ProfileAccountModel _withCachedGrade(
    ProfileAccountModel profile,
    ProfileAccountModel? cached,
  ) {
    if (cached != null &&
        profile.gradeId == cached.gradeId &&
        profile.grade.isEmpty) {
      return profile.copyWith(grade: cached.grade);
    }

    return profile;
  }

  Future<void> _saveCachedProfile(ProfileAccountModel profile) async {
    try {
      await _cache.saveProfile(profile);
    } catch (_) {
      // The server profile can still be displayed.
    }
  }

  Future<ProfileAccountModel?> _readCachedProfile(String userId) async {
    try {
      return await _cache.readProfile(userId: userId);
    } catch (_) {
      return null;
    }
  }

  Future<int> _readAvatarIndex(String userId) async {
    try {
      return await _cache.readAvatarIndex(userId: userId) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  AppErrorModel _unauthenticated() {
    return FirebaseErrorHandler.handleAuth(FirebaseErrorCodes.unauthenticated);
  }

  AppErrorModel _unexpectedError() {
    return FirebaseErrorHandler.handleFirestore(
      FirebaseErrorCodes.unexpectedError,
    );
  }
}
