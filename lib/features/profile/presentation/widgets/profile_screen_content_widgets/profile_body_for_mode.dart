import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_operation_result_dialog.dart';
import 'package:bta3_physia/core/widgets/custom_text_form_field.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_states/profile_feedback_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_states/profile_missing_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_states/profile_processing_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'profile_overview_content.dart';

class ProfileBodyForMode extends StatelessWidget {
  const ProfileBodyForMode({super.key, required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final account = state.activeAccount;

    switch (state.viewMode) {
      case ProfileViewMode.overview:
        if (account == null) return _buildFeedback(cubit);

        return ProfileOverviewContent(
          account: account,
          onChangePhotoTap: () {
            Navigator.of(context).pushNamed(RouteNames.profilePictureScreen);
          },
          onPersonalDataTap: () {
            Navigator.of(context).pushNamed(RouteNames.editProfileScreen);
          },
          onLogoutTap: () {
            Navigator.of(context).pushNamed(RouteNames.logoutScreen);
          },
          onDeleteAccountTap: () {
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => BlocProvider<ProfileCubit>.value(
                value: cubit,
                child: const _DeleteAccountDialog(),
              ),
            );
          },
        );

      case ProfileViewMode.processing:
        return const ProfileProcessingState();

      case ProfileViewMode.missing:
        return ProfileMissingState(
          onCompleteDataPressed: account == null
              ? null
              : () {
                  Navigator.of(context).pushNamed(RouteNames.editProfileScreen);
                },
          onSwitchAccountsPressed: state.accounts.length > 1
              ? () {
                  Navigator.of(context).pushNamed(RouteNames.accountsScreen);
                }
              : null,
        );

      case ProfileViewMode.feedback:
        return _buildFeedback(cubit);
    }
  }

  Widget _buildFeedback(ProfileCubit cubit) {
    return ProfileFeedbackState(
      title: 'تعذّر تحميل الحساب',
      subtitle: state.error?.message ?? 'حاول تحميل بيانات الحساب مرة أخرى.',
      onRetryPressed: cubit.refresh,
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirmDeletion() async {
    final cubit = context.read<ProfileCubit>();

    if (cubit.state.operation != ProfileOperation.idle ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _clearError();
    FocusScope.of(context).unfocus();

    await cubit.deleteAccount(currentPassword: _passwordController.text);
  }

  void _clearError() {
    if (_errorMessage == null) return;
    setState(() => _errorMessage = null);
  }

  Future<void> _handleDeletionResult(
    BuildContext context,
    ProfileState state,
  ) async {
    if (state.operation == ProfileOperation.accountDeleted) {
      _passwordController.clear();
      await getIt.resetLazySingleton<ProfileCubit>();

      if (!context.mounted) return;

      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(RouteNames.loginScreen, (_) => false);
      return;
    }

    final error = state.error;
    if (error != null) {
      setState(() => _errorMessage = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.operation == ProfileOperation.deletingAccount &&
          current.operation != ProfileOperation.deletingAccount,
      listener: _handleDeletionResult,
      buildWhen: (previous, current) => previous.operation != current.operation,
      builder: (context, state) {
        final isDeleting = state.operation == ProfileOperation.deletingAccount;
        final isLeaving =
            isDeleting || state.operation == ProfileOperation.accountDeleted;

        return PopScope(
          canPop: !isLeaving,
          child: CustomOperationResultDialog(
            type: CustomOperationResultType.failure,
            title: 'حذف الحساب',
            message: 'أدخل كلمة المرور الحالية لتأكيد حذف حسابك نهائيًا.',
            actionText: 'حذف الحساب نهائيًا',
            secondaryActionText: 'إلغاء',
            failureIcon: Icons.delete_outline_rounded,
            isActionLoading: isLeaving,
            loadingText: 'جارٍ حذف الحساب',
            onActionPressed: _confirmDeletion,
            content: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: ColorPalette.crimsonHover.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: ColorPalette.crimsonHover.withValues(
                          alpha: 0.35,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 22.r,
                          color: ColorPalette.crimsonHover,
                        ),
                        horizontalSpace(8),
                        Expanded(
                          child: Text(
                            'سيتم حذف حسابك نهائيًا، مع إزالة اشتراكك من جميع الكورسات '
                            'وحذف كل نتائج الامتحانات والتدريبات. لا يمكن التراجع عن هذه العملية.',
                            textAlign: TextAlign.start,
                            textDirection: TextDirection.rtl,
                            style: AppTextStyle.font13TextMutedRegularTajawal()
                                .copyWith(
                                  color: ColorPalette.crimsonHover,
                                  height: 1.5,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  verticalSpace(14),
                  CustomTextFormField(
                    controller: _passwordController,
                    labelText: 'كلمة المرور الحالية',
                    hintText: 'أدخل كلمة المرور الحالية',
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    textDirection: TextDirection.ltr,
                    isPassword: true,
                    obscureText: true,
                    showPasswordCopyIcon: false,
                    enabled: !isLeaving,
                    errorText: _errorMessage,
                    onChanged: (_) => _clearError(),
                    onSubmitted: (_) => _confirmDeletion(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'أدخل كلمة المرور الحالية.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
