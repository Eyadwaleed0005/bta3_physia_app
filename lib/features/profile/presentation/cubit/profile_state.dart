import 'package:bta3_physia/core/errors/error_model/app_error_model.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/profile_account_entity.dart';

enum ProfileViewMode { overview, processing, missing, feedback }

enum ProfileOperation {
  idle,
  savingAvatar,
  savingProfile,
  signingOut,
  deletingAccount,
  signedOut,
  accountDeleted,
}

class ProfileState extends Equatable {
  const ProfileState({
    this.viewMode = ProfileViewMode.processing,
    this.accounts = const [],
    this.activeAccountIndex = 0,
    this.draftName,
    this.draftEmail,
    this.operation = ProfileOperation.idle,
    this.error,
  });

  final ProfileViewMode viewMode;
  final List<ProfileAccountEntity> accounts;
  final int activeAccountIndex;
  final String? draftName;
  final String? draftEmail;
  final ProfileOperation operation;
  final AppErrorModel? error;

  ProfileAccountEntity? get activeAccount {
    if (activeAccountIndex < 0 || activeAccountIndex >= accounts.length) {
      return null;
    }

    return accounts[activeAccountIndex];
  }

  String get draftNameOrActive => draftName ?? activeAccount?.name ?? '';
  String get draftEmailOrActive => draftEmail ?? activeAccount?.email ?? '';

  ProfileState copyWith({
    ProfileViewMode? viewMode,
    List<ProfileAccountEntity>? accounts,
    int? activeAccountIndex,
    String? draftName,
    String? draftEmail,
    ProfileOperation? operation,
    AppErrorModel? error,
    bool clearDraft = false,
    bool clearError = false,
  }) {
    return ProfileState(
      viewMode: viewMode ?? this.viewMode,
      accounts: accounts ?? this.accounts,
      activeAccountIndex: activeAccountIndex ?? this.activeAccountIndex,
      draftName: clearDraft ? null : draftName ?? this.draftName,
      draftEmail: clearDraft ? null : draftEmail ?? this.draftEmail,
      operation: operation ?? this.operation,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    viewMode,
    accounts,
    activeAccountIndex,
    draftName,
    draftEmail,
    operation,
    error,
  ];
}
