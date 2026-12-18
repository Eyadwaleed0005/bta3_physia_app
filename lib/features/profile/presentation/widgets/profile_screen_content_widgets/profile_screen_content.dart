import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/core/widgets/custom_app_bar.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:bta3_physia/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'profile_body_for_mode.dart';

class ProfileScreenContent extends StatelessWidget {
  const ProfileScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ProfileCubit>();

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomAppBar(
                title: _titleFor(state.viewMode),
                subTitle: _subtitleFor(state.viewMode),
                showContentOnly: false,
              ),
              verticalSpace(16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ProfileBodyForMode(state: state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _titleFor(ProfileViewMode mode) {
    return mode == ProfileViewMode.missing ? 'أكمل حسابك' : 'حسابي';
  }

  String _subtitleFor(ProfileViewMode mode) {
    return switch (mode) {
      ProfileViewMode.processing => 'جارٍ تحميل بيانات الحساب',
      ProfileViewMode.missing => 'بياناتك غير مكتملة',
      ProfileViewMode.feedback => 'حالة الحساب',
      ProfileViewMode.overview => 'بياناتك وإعدادات التعلم',
    };
  }
}
