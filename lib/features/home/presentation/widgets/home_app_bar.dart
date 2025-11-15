import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

class HomeAppBar extends StatelessWidget {
  final AppUser user;

  const HomeAppBar({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: AppColors.base1,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border1,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // User Avatar (Tappable)
          GestureDetector(
            onTap: () => _navigateToProfile(context),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border2,
                  width: 2,
                ),
                image: user.photoUrl != null
                    ? DecorationImage(
                  image: NetworkImage(user.photoUrl!),
                  fit: BoxFit.cover,
                )
                    : null,
              ),
              child: user.photoUrl == null
                  ? Icon(
                Icons.person,
                color: AppColors.text3,
                size: 24,
              )
                  : null,
            ),
          ),

          AppSpacing.horizontalSpaceMD,

          // User Info (Tappable)
          Expanded(
            child: GestureDetector(
              onTap: () => _navigateToProfile(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Welcome back,',
                    style: AppTextStyles.s1Regular.text3,
                  ),
                  Text(
                    user.name.split(' ').first, // First name only
                    style: AppTextStyles.h3Bold,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          // Notification Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: AppBorders.borderRadiusSM,
              border: Border.all(
                color: AppColors.border1,
                width: 1,
              ),
            ),
            child: IconButton(
              icon: Icon(
                Icons.notifications_outlined,
                color: AppColors.text2,
                size: 20,
              ),
              onPressed: () {
                // TODO: Navigate to notifications
              },
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfileScreen(currentUser: user),
      ),
    );
  }
}