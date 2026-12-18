import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/core/widgets/custom_secondary_button.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_screen_content_widgets/profile_avatar.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_states/profile_feedback_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/profile_states/profile_processing_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfilePictureScreenContent extends StatefulWidget {
  const ProfilePictureScreenContent({super.key});

  @override
  State<ProfilePictureScreenContent> createState() =>
      _ProfilePictureScreenContentState();
}

class _ProfilePictureScreenContentState
    extends State<ProfilePictureScreenContent> {
  int? _selectedAvatarIndex;
  bool _isSaving = false;
  String? _saveError;

  Future<void> _handleSave(int avatarIndex) async {
    final cubit = context.read<ProfileCubit>();
    final account = cubit.state.activeAccount;

    if (_isSaving ||
        account == null ||
        cubit.state.operation != ProfileOperation.idle) {
      return;
    }

    if (account.avatarIndex == avatarIndex) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSaving = true;
      _saveError = null;
    });

    await cubit.saveProfilePhoto(avatarIndex: avatarIndex);

    if (!mounted) return;

    final savedAccount = cubit.state.activeAccount;
    final saved =
        savedAccount?.id == account.id &&
        savedAccount?.avatarIndex == avatarIndex &&
        cubit.state.error == null;

    if (saved) {
      if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop();
      } else {
        setState(() => _isSaving = false);
      }
      return;
    }

    setState(() {
      _isSaving = false;
      _saveError = cubit.state.error?.message ?? 'تعذّر حفظ اختيار الصورة.';
    });
  }

  void _handleSelectAvatar(int index) {
    if (_isSaving) return;

    setState(() {
      _selectedAvatarIndex = index;
      _saveError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final account = state.activeAccount;
        final selectedAvatarIndex =
            _selectedAvatarIndex ?? account?.avatarIndex ?? 0;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const CustomAppBar(
                title: 'الصورة الشخصية',
                subTitle: 'اختر صورة لحسابك',
              ),
              verticalSpace(16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: account != null
                      ? _buildAvatarPicker(context, selectedAvatarIndex)
                      : state.viewMode == ProfileViewMode.processing
                      ? const ProfileProcessingState()
                      : ProfileFeedbackState(
                          title: 'تعذّر تحميل الحساب',
                          subtitle:
                              state.error?.message ??
                              'حاول تحميل بيانات الحساب مرة أخرى.',
                          onRetryPressed: cubit.refresh,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarPicker(BuildContext context, int selectedAvatarIndex) {
    final saveError = _saveError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'سنحفظ اختيار الصورة لهذا الحساب على هذا الجهاز.',
          textAlign: TextAlign.right,
          style: AppTextStyle.font14TextMutedRegularTajawal(),
        ),
        verticalSpace(24),
        Row(
          children: [
            for (var index = 0; index < ProfileAvatar.avatarsCount; index++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: _AvatarChoice(
                    avatarIndex: index,
                    isSelected: index == selectedAvatarIndex,
                    onTap: _isSaving ? null : () => _handleSelectAvatar(index),
                  ),
                ),
              ),
          ],
        ),
        verticalSpace(36),
        CustomSecondaryButton(
          onPressed: _isSaving ? null : () => _handleSelectAvatar(0),
          height: 48.h,
          borderRadius: 24.r,
          text: 'استخدام الصورة الافتراضية',
          textStyle: AppTextStyle.font15TextLightBoldTajawal(),
          borderWidth: 0,
          backgroundColor: ColorPalette.fieldFill,
          foregroundColor: ColorPalette.textLight,
        ),
        verticalSpace(12),
        if (saveError != null) ...[
          Text(
            saveError,
            textAlign: TextAlign.right,
            style: AppTextStyle.font14TextMutedRegularTajawal(),
          ),
          verticalSpace(12),
        ],
        CustomButton(
          onPressed: _isSaving ? null : () => _handleSave(selectedAvatarIndex),
          isLoading: _isSaving,
          titleForRefreash: 'جارٍ الحفظ',
          height: 48.h,
          background: ColorPalette.accent,
          foreground: ColorPalette.textPrimary,
          borderRadius: 24.r,
          text: 'حفظ الصورة',
          textStyle: AppTextStyle.font16TextPrimaryBoldTajawal(),
        ),
        verticalSpace(8),
        Center(
          child: TextButton(
            onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
            child: Text(
              'إلغاء',
              style: AppTextStyle.font14TextMutedRegularTajawal(),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.avatarIndex,
    required this.isSelected,
    this.onTap,
  });

  final int avatarIndex;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 130.h,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: ColorPalette.fieldFill,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          children: [
            ProfileAvatar(size: 80, avatarIndex: avatarIndex),
            verticalSpace(8),
            if (isSelected)
              const Expanded(
                child: Icon(
                  Icons.check_circle,
                  color: ColorPalette.accent,
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
