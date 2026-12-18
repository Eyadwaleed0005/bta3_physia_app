import 'package:bta3_physia/app/dependency_injection/service_locator.dart';
import 'package:bta3_physia/app/routes/screen_routes/route_names.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/style/app_color.dart';
import 'package:bta3_physia/core/style/textstyles.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/core/widgets/custom_button.dart';
import 'package:bta3_physia/core/widgets/custom_operation_result_dialog.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LogoutScreenContent extends StatelessWidget {
  const LogoutScreenContent({
    super.key,
    this.onLogoutPressed,
    this.onStayPressed,
  });

  final VoidCallback? onLogoutPressed;
  final VoidCallback? onStayPressed;

  Future<void> _handleSignOutResult(
    BuildContext context,
    ProfileState state,
  ) async {
    if (state.operation == ProfileOperation.signedOut) {
      await getIt.resetLazySingleton<ProfileCubit>();

      if (!context.mounted) return;

      final onSuccess = onLogoutPressed;
      if (onSuccess != null) {
        onSuccess();
      } else {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(RouteNames.loginScreen, (_) => false);
      }
      return;
    }

    final error = state.error;
    if (error == null) return;

    await showDialog<void>(
      context: context,
      builder: (_) => CustomOperationResultDialog(
        type: CustomOperationResultType.failure,
        title: 'تعذّر تسجيل الخروج',
        message: error.message,
        actionText: 'حسنًا',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.operation == ProfileOperation.signingOut &&
          current.operation != ProfileOperation.signingOut,
      listener: _handleSignOutResult,
      buildWhen: (previous, current) => previous.operation != current.operation,
      builder: (context, state) {
        final isSigningOut = state.operation == ProfileOperation.signingOut;
        final isLeaving =
            isSigningOut || state.operation == ProfileOperation.signedOut;

        return PopScope(
          canPop: !isLeaving,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomAppBar(
                  title: 'تسجيل الخروج',
                  subTitle: 'تأكيد الإجراء',
                  showContentOnly: !isLeaving,
                ),
                verticalSpace(16),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 28.h,
                          ),
                          decoration: BoxDecoration(
                            color: ColorPalette.panelGlass,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Icon(
                                Icons.logout_rounded,
                                size: 40.r,
                                color: ColorPalette.wine200,
                              ),
                              verticalSpace(14),
                              Text(
                                'هل تريد تسجيل الخروج؟',
                                style:
                                    AppTextStyle.font20TextLightBoldTajawal(),
                              ),
                              verticalSpace(8),
                              Text(
                                'تبقى بياناتك ونتائجك واشتراكاتك محفوظة. '
                                'يمكنك العودة إلى الحساب بعد تسجيل الدخول.',
                                textAlign: TextAlign.right,
                                style:
                                    AppTextStyle.font14TextMutedRegularTajawal(),
                              ),
                            ],
                          ),
                        ),
                        verticalSpace(24),
                        CustomButton(
                          onPressed: state.operation == ProfileOperation.idle
                              ? context.read<ProfileCubit>().signOut
                              : null,
                          isLoading: isSigningOut,
                          titleForRefreash: 'جارٍ تسجيل الخروج',
                          height: 48.h,
                          background: ColorPalette.accent,
                          foreground: ColorPalette.textPrimary,
                          borderRadius: 24.r,
                          text: 'تسجيل الخروج',
                          textStyle:
                              AppTextStyle.font16TextPrimaryBoldTajawal(),
                        ),
                        verticalSpace(12),
                        Center(
                          child: TextButton(
                            onPressed: isLeaving
                                ? null
                                : onStayPressed ??
                                      () => Navigator.of(context).pop(),
                            child: Text(
                              'البقاء في الحساب',
                              style:
                                  AppTextStyle.font14TextSecondaryBoldTajawal(),
                            ),
                          ),
                        ),
                      ],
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
