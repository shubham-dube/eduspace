import 'package:eduspace/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../../auth/domain/services/auth_service.dart';
import '../../domain/repositories/profile_repository.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/edit_name_bottom_sheet.dart';
import '../widgets/edit_roles_bottom_sheet.dart';
import '../widgets/profile_menu_button.dart';

class ProfileScreen extends StatelessWidget {
  final AppUser currentUser;

  const ProfileScreen({
    super.key,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProfileBloc(
        profileRepository: ProfileRepository(),
        authService: AuthService(),
      )..add(LoadProfile(currentUser.uid)),
      child: Scaffold(
        backgroundColor: AppColors.base1,
        appBar: AppBar(
          backgroundColor: AppColors.base1,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.text1),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('Profile', style: AppTextStyles.h3Bold),
        ),
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileUpdated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.positive,
                ),
              );
            } else if (state is ProfileError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.negative,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final user = state is ProfileLoaded ? state.user : currentUser;

            return SingleChildScrollView(
              child: Column(
                children: [
                  // Profile Header
                  Container(
                    width: double.infinity,
                    padding: AppSpacing.paddingXXL,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite1,
                      border: Border(
                        bottom: BorderSide(color: AppColors.border1),
                      ),
                    ),
                    child: Column(
                      children: [
                        // Avatar
                        Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryAccent,
                                  width: 3,
                                ),
                                image: user.photoUrl != null
                                    ? DecorationImage(
                                  image: NetworkImage(user.photoUrl!),
                                  fit: BoxFit.cover,
                                )
                                    : null,
                              ),
                              child: user.photoUrl == null
                                  ? Center(
                                child: Text(
                                  user.name[0].toUpperCase(),
                                  style: AppTextStyles.h1Bold.copyWith(
                                    fontSize: 40,
                                  ),
                                ),
                              )
                                  : null,
                            ),
                          ],
                        ),

                        AppSpacing.verticalSpaceLG,

                        // Name
                        Text(user.name, style: AppTextStyles.h2Bold),

                        AppSpacing.verticalSpaceXS,

                        // Email
                        Text(
                          user.email,
                          style: AppTextStyles.b2Regular.text3,
                        ),

                        AppSpacing.verticalSpaceMD,

                        // Role Badges
                        Wrap(
                          spacing: 8,
                          children: user.roles.map((role) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: role == 'teacher'
                                    ? AppColors.primaryAccent.withOpacity(0.1)
                                    : AppColors.secondaryAccent.withOpacity(0.1),
                                borderRadius: AppBorders.borderRadiusXS,
                                border: Border.all(
                                  color: role == 'teacher'
                                      ? AppColors.primaryAccent
                                      : AppColors.secondaryAccent,
                                ),
                              ),
                              child: Text(
                                role == 'teacher' ? 'Teacher' : 'Student',
                                style: AppTextStyles.s1Bold.copyWith(
                                  color: role == 'teacher'
                                      ? AppColors.primaryAccent
                                      : AppColors.secondaryAccent,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  AppSpacing.verticalSpaceLG,

                  // Account Section
                  Padding(
                    padding: AppSpacing.paddingHorizontalLG,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Settings',
                          style: AppTextStyles.b1Bold.text3,
                        ),
                        AppSpacing.verticalSpaceMD,

                        // Edit Name
                        ProfileMenuItem(
                          icon: Icons.person_outline,
                          title: 'Edit Name',
                          subtitle: user.name,
                          onTap: () => _showEditNameSheet(context, user.name),
                        ),

                        AppSpacing.verticalSpaceMD,

                        // Edit Roles
                        ProfileMenuItem(
                          icon: Icons.work_outline,
                          title: 'Edit Roles',
                          subtitle: user.roles.join(', '),
                          onTap: () => _showEditRolesSheet(context, user.roles),
                        ),

                        AppSpacing.verticalSpaceMD,

                        // Email (Read-only)
                        ProfileMenuItem(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          subtitle: user.email,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.positive.withOpacity(0.1),
                              borderRadius: AppBorders.borderRadiusXS,
                            ),
                            child: Text(
                              'Verified',
                              style: AppTextStyles.s2Regular.copyWith(
                                color: AppColors.positive,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  AppSpacing.verticalSpaceXXL,

                  // Danger Zone
                  Padding(
                    padding: AppSpacing.paddingHorizontalLG,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Danger Zone',
                          style: AppTextStyles.b1Bold.copyWith(
                            color: AppColors.negative,
                          ),
                        ),
                        AppSpacing.verticalSpaceMD,

                        // Logout
                        ProfileMenuItem(
                          icon: Icons.logout,
                          title: 'Logout',
                          subtitle: 'Sign out of your account',
                          textColor: AppColors.negative,
                          onTap: () => _showLogoutDialog(context),
                        ),
                      ],
                    ),
                  ),

                  AppSpacing.verticalSpaceXXL,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showEditNameSheet(BuildContext context, String currentName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<ProfileBloc>(),
        child: EditNameBottomSheet(currentName: currentName),
      ),
    );
  }

  void _showEditRolesSheet(BuildContext context, List<String> currentRoles) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => BlocProvider.value(
        value: context.read<ProfileBloc>(),
        child: EditRolesBottomSheet(currentRoles: currentRoles),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.base2,
        shape: RoundedRectangleBorder(
          borderRadius: AppBorders.borderRadiusMD,
        ),
        title: Text('Logout', style: AppTextStyles.h3Bold),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTextStyles.b1Regular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTextStyles.b2Bold.text3),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<ProfileBloc>().add(LogoutRequested());
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> LoginScreen()));
            },
            child: Text(
              'Logout',
              style: AppTextStyles.b2Bold.copyWith(
                color: AppColors.negative,
              ),
            ),
          ),
        ],
      ),
    );
  }
}