import 'package:bta3_physia/app/routes/app_images_routes.dart';
import 'package:bta3_physia/core/helper/spacer.dart';
import 'package:bta3_physia/features/profile/domain/entities/profile_account_entity.dart';
import 'package:flutter/material.dart';

import 'profile_card.dart';
import 'profile_info_tile.dart';

class ProfileOverviewContent extends StatelessWidget {
  const ProfileOverviewContent({
    super.key,
    required this.account,
    this.onAvatarTap,
    this.onChangePhotoTap,
    this.onPersonalDataTap,
    this.onLogoutTap,
    this.onDeleteAccountTap,
  });

  final ProfileAccountEntity account;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onChangePhotoTap;
  final VoidCallback? onPersonalDataTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onDeleteAccountTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileCard(
          account: account,
          onAvatarTap: onAvatarTap,
          onChangePhotoTap: onChangePhotoTap,
        ),
        verticalSpace(24),
        ProfileInfoTile(
          title: 'البيانات الشخصية',
          subtitle: 'الاسم والبريد الإلكتروني',
          showChevron: true,
          onTap: onPersonalDataTap,
          icon: Icons.person_outline,
        ),
        verticalSpace(20),
        ProfileInfoTile(
          title: 'الصف الدراسي المسجّل',
          subtitle: account.gradeName ?? '',
          svg: AppImage().graduation,
        ),
        verticalSpace(20),
        ProfileInfoTile(
          title: 'تسجيل الخروج',
          subtitle: 'تبقى بياناتك محفوظة في حسابك',
          onTap: onLogoutTap,
          showChevron: true,
          icon: Icons.logout,
        ),
        verticalSpace(20),
        ProfileInfoTile(
          title: 'حذف الحساب',
          subtitle: 'حذف حسابك وبياناته نهائيًا',
          onTap: onDeleteAccountTap,
          showChevron: true,
          icon: Icons.delete_outline_rounded,
        ),
      ],
    );
  }
}
