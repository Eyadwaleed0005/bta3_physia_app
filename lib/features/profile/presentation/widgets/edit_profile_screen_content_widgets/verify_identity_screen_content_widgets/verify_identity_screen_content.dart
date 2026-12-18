import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/core/widgets/custom_operation_result_dialog.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_state.dart';
import 'package:bta3_physia/features/profile/presentation/widgets/edit_profile_screen_content_widgets/edit_profile_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VerifyIdentityScreenContent extends StatefulWidget {
  const VerifyIdentityScreenContent({super.key});

  @override
  State<VerifyIdentityScreenContent> createState() =>
      _VerifyIdentityScreenContentState();
}

class _VerifyIdentityScreenContentState
    extends State<VerifyIdentityScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _awaitingSaveResult = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    final cubit = context.read<ProfileCubit>();
    final state = cubit.state;

    if (_awaitingSaveResult ||
        state.operation != ProfileOperation.idle ||
        state.activeAccount == null ||
        state.draftName == null ||
        state.draftEmail == null ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _awaitingSaveResult = true;
    FocusScope.of(context).unfocus();

    await cubit.saveProfile(currentPassword: _passwordController.text);
  }

  Future<void> _handleSaveResult(
    BuildContext context,
    ProfileState state,
  ) async {
    if (!_awaitingSaveResult) return;
    _awaitingSaveResult = false;

    final error = state.error;
    if (error != null) {
      await showDialog<void>(
        context: context,
        builder: (_) => CustomOperationResultDialog(
          type: CustomOperationResultType.failure,
          title: 'تعذّر حفظ التعديلات',
          message: error.message,
          actionText: 'حسنًا',
        ),
      );
      return;
    }

    if (state.activeAccount == null ||
        state.draftName != null ||
        state.draftEmail != null) {
      return;
    }

    _passwordController.clear();

    await showDialog<void>(
      context: context,
      builder: (_) => const CustomOperationResultDialog(
        type: CustomOperationResultType.success,
        title: 'تم حفظ التعديلات',
        message: 'اتحدّثت بيانات حسابك بنجاح.',
        actionText: 'حسنًا',
      ),
    );

    if (!context.mounted) return;

    Navigator.of(context).popUntil(
      (route) =>
          route.settings.name == RouteNames.mainNavigationScreen ||
          route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.operation == ProfileOperation.savingProfile &&
          current.operation == ProfileOperation.idle,
      listener: _handleSaveResult,
      builder: (context, state) {
        final isSaving = state.operation == ProfileOperation.savingProfile;
        final canConfirm =
            state.operation == ProfileOperation.idle &&
            state.activeAccount != null &&
            state.draftName != null &&
            state.draftEmail != null;

        return PopScope(
          canPop: !isSaving,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomAppBar(
                  title: 'تأكيد الهوية',
                  subTitle: 'لحماية بيانات حسابك',
                  showContentOnly: !isSaving,
                ),
                verticalSpace(16),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: ColorPalette.panelGlass,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Icon(
                                  Icons.lock_outline_rounded,
                                  size: 48.r,
                                  color: ColorPalette.corona,
                                ),
                                verticalSpace(12),
                                Text(
                                  'أكّد كلمة المرور لحفظ التعديلات',
                                  textAlign: TextAlign.right,
                                  style:
                                      AppTextStyle.font18TextLightBoldTajawal(),
                                ),
                                if (state.draftEmailOrActive.isNotEmpty) ...[
                                  verticalSpace(12),
                                  Text(
                                    state.draftEmailOrActive,
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.right,
                                    style:
                                        AppTextStyle.font13TextMutedRegularTajawal(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          verticalSpace(16),
                          AbsorbPointer(
                            absorbing: isSaving,
                            child: EditProfileTextField(
                              controller: _passwordController,
                              label: 'كلمة المرور الحالية',
                              hint: 'أدخل كلمة المرور الحالية',
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'أدخل كلمة المرور الحالية.';
                                }
                                return null;
                              },
                              onToggleObscure: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                            ),
                          ),
                          verticalSpace(28),
                          CustomButton(
                            onPressed: canConfirm ? _handleConfirm : null,
                            isLoading: isSaving,
                            titleForRefreash: 'جارٍ حفظ التعديلات',
                            height: 48.h,
                            background: ColorPalette.accent,
                            foreground: ColorPalette.textPrimary,
                            borderRadius: 24.r,
                            text: 'تأكيد وحفظ',
                            textStyle:
                                AppTextStyle.font16TextPrimaryBoldTajawal(),
                          ),
                          verticalSpace(8),
                          Center(
                            child: TextButton(
                              onPressed: isSaving
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Text(
                                'إلغاء',
                                style:
                                    AppTextStyle.font14TextSecondaryBoldTajawal(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
