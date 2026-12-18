import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/profile_account_entity.dart';
import '../../domain/use_cases/delete_account_use_case.dart';
import '../../domain/use_cases/load_profile_use_case.dart';
import '../../domain/use_cases/save_profile_avatar_use_case.dart';
import '../../domain/use_cases/sign_out_use_case.dart';
import '../../domain/use_cases/update_profile_use_case.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required LoadProfileUseCase loadProfileUseCase,
    required SaveProfileAvatarUseCase saveProfileAvatarUseCase,
    required SignOutUseCase signOutUseCase,
    required DeleteAccountUseCase deleteAccountUseCase,
    required UpdateProfileUseCase updateProfileUseCase,
  }) : _loadProfile = loadProfileUseCase,
       _saveProfileAvatar = saveProfileAvatarUseCase,
       _signOut = signOutUseCase,
       _deleteAccount = deleteAccountUseCase,
       _updateProfile = updateProfileUseCase,
       super(const ProfileState());

  final LoadProfileUseCase _loadProfile;
  final SaveProfileAvatarUseCase _saveProfileAvatar;
  final SignOutUseCase _signOut;
  final DeleteAccountUseCase _deleteAccount;
  final UpdateProfileUseCase _updateProfile;

  Future<void>? _refreshTask;
  int _avatarRevision = 0;

  Future<void> refresh() async {
    if (isClosed ||
        _refreshTask != null ||
        state.operation != ProfileOperation.idle) {
      return;
    }

    final task = _refreshProfile();
    _refreshTask = task;

    try {
      await task;
    } finally {
      _refreshTask = null;

      if (!isClosed &&
          state.operation == ProfileOperation.idle &&
          state.viewMode == ProfileViewMode.processing) {
        emit(state.copyWith(viewMode: ProfileViewMode.missing));
      }
    }
  }

  Future<void> _refreshProfile() async {
    final avatarRevision = _avatarRevision;

    emit(
      state.copyWith(
        viewMode: state.activeAccount == null
            ? ProfileViewMode.processing
            : ProfileViewMode.overview,
        clearError: true,
      ),
    );

    await for (final result in _loadProfile()) {
      if (isClosed ||
          state.operation == ProfileOperation.signedOut ||
          state.operation == ProfileOperation.accountDeleted) {
        return;
      }

      result.fold<void>(
        (error) {
          if (state.activeAccount == null) {
            emit(
              state.copyWith(viewMode: ProfileViewMode.feedback, error: error),
            );
          }
        },
        (profile) {
          final active = state.activeAccount;
          final updatedProfile =
              active != null &&
                  active.id == profile.id &&
                  avatarRevision != _avatarRevision
              ? _withAvatar(profile, active.avatarIndex)
              : profile;

          emit(
            state.copyWith(
              viewMode: ProfileViewMode.overview,
              accounts: [updatedProfile],
              activeAccountIndex: 0,
              clearDraft: active?.id != profile.id,
            ),
          );
        },
      );
    }
  }

  Future<void> saveProfilePhoto({required int avatarIndex}) async {
    final account = state.activeAccount;

    if (isClosed ||
        account == null ||
        state.operation != ProfileOperation.idle) {
      return;
    }

    if (account.avatarIndex == avatarIndex) return;

    emit(
      state.copyWith(
        operation: ProfileOperation.savingAvatar,
        clearError: true,
      ),
    );

    final result = await _saveProfileAvatar(avatarIndex: avatarIndex);

    if (isClosed) return;

    result.fold<void>(
      (error) {
        emit(state.copyWith(operation: ProfileOperation.idle, error: error));
      },
      (_) {
        final active = state.activeAccount;

        if (active == null || active.id != account.id) {
          emit(state.copyWith(operation: ProfileOperation.idle));
          return;
        }

        _avatarRevision++;
        _replaceActiveAccount(_withAvatar(active, avatarIndex));
      },
    );
  }

  Future<void> signOut() {
    return _endSession(
      pending: ProfileOperation.signingOut,
      completed: ProfileOperation.signedOut,
      action: _signOut.call,
    );
  }

  Future<void> deleteAccount({required String currentPassword}) {
    return _endSession(
      pending: ProfileOperation.deletingAccount,
      completed: ProfileOperation.accountDeleted,
      action: () => _deleteAccount(currentPassword: currentPassword),
    );
  }

  Future<void> _endSession({
    required ProfileOperation pending,
    required ProfileOperation completed,
    required Future<Either<AppErrorModel, Unit>> Function() action,
  }) async {
    if (isClosed || state.operation != ProfileOperation.idle) return;

    emit(state.copyWith(operation: pending, clearError: true));

    final result = await action();

    if (isClosed) return;

    result.fold<void>((error) {
      emit(state.copyWith(operation: ProfileOperation.idle, error: error));
    }, (_) => emit(ProfileState(operation: completed)));
  }

  void switchAccount(int index) {
    if (state.operation != ProfileOperation.idle ||
        index < 0 ||
        index >= state.accounts.length) {
      return;
    }

    emit(
      state.copyWith(
        activeAccountIndex: index,
        viewMode: ProfileViewMode.overview,
        clearDraft: true,
        clearError: true,
      ),
    );
  }

  void prepareEditDraft({required String name, required String email}) {
    if (state.operation != ProfileOperation.idle) return;

    emit(state.copyWith(draftName: name, draftEmail: email, clearError: true));
  }

  Future<void> saveProfile({required String currentPassword}) async {
    final account = state.activeAccount;
    final name = state.draftName;
    final email = state.draftEmail;

    if (isClosed ||
        account == null ||
        name == null ||
        email == null ||
        state.operation != ProfileOperation.idle) {
      return;
    }

    emit(
      state.copyWith(
        operation: ProfileOperation.savingProfile,
        clearError: true,
      ),
    );

    final refreshTask = _refreshTask;
    if (refreshTask != null) await refreshTask;

    if (isClosed) return;
    if (state.activeAccount?.id != account.id) {
      emit(state.copyWith(operation: ProfileOperation.idle));
      return;
    }

    final result = await _updateProfile(
      name: name,
      email: email,
      currentPassword: currentPassword,
    );

    if (isClosed) return;

    result.fold<void>(
      (error) {
        emit(state.copyWith(operation: ProfileOperation.idle, error: error));
      },
      (profile) {
        if (state.activeAccount?.id != profile.id) {
          emit(state.copyWith(operation: ProfileOperation.idle));
          return;
        }

        _replaceActiveAccount(profile, clearDraft: true);
      },
    );
  }

  void _replaceActiveAccount(
    ProfileAccountEntity account, {
    bool clearDraft = false,
  }) {
    final accounts = [...state.accounts];
    accounts[state.activeAccountIndex] = account;

    emit(
      state.copyWith(
        accounts: accounts,
        viewMode: ProfileViewMode.overview,
        operation: ProfileOperation.idle,
        clearDraft: clearDraft,
        clearError: true,
      ),
    );
  }

  ProfileAccountEntity _withAvatar(
    ProfileAccountEntity account,
    int avatarIndex,
  ) {
    return ProfileAccountEntity(
      id: account.id,
      name: account.name,
      email: account.email,
      gradeId: account.gradeId,
      gradeName: account.gradeName,
      avatarIndex: avatarIndex,
    );
  }
}
