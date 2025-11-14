import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/role_selection_card.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  final Set<String> _selectedRoles = {};

  void _toggleRole(String role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        _selectedRoles.add(role);
      }
    });
  }

  void _continueWithRoles() {
    if (_selectedRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one role'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(UpdateUserRoles(_selectedRoles.toList()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.base1,
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          final user = state is NeedRoleSelection ? state.user : null;

          return SafeArea(
            child: Padding(
              padding: AppSpacing.paddingHorizontalXL,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSpacing.verticalSpaceXXL,

                  // User Info
                  if (user != null) ...[
                    Row(
                      children: [
                        // User Avatar
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.border1,
                              width: 1,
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
                        AppSpacing.horizontalSpaceMD,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: AppTextStyles.b1Bold.text1,
                              ),
                              Text(
                                user.email,
                                style: AppTextStyles.b2Regular.text3,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.verticalSpaceXXXL,
                  ],

                  // Title
                  Text(
                    'Select Your Role',
                    style: AppTextStyles.h1Bold,
                  ),

                  AppSpacing.verticalSpaceMD,

                  Text(
                    'Choose how you want to use CoachSync.\nYou can select both if you teach and learn.',
                    style: AppTextStyles.b1Regular.text3,
                  ),

                  AppSpacing.verticalSpaceXXXL,

                  // Role Cards
                  RoleSelectionCard(
                    icon: Icons.person_outline_rounded,
                    title: 'I am a Teacher',
                    description: 'Create and manage batches, upload materials, and track student progress',
                    isSelected: _selectedRoles.contains('teacher'),
                    onTap: () => _toggleRole('teacher'),
                  ),

                  AppSpacing.verticalSpaceLG,

                  RoleSelectionCard(
                    icon: Icons.school_outlined,
                    title: 'I am a Student',
                    description: 'Join batches, access materials, and submit assignments',
                    isSelected: _selectedRoles.contains('student'),
                    onTap: () => _toggleRole('student'),
                  ),

                  const Spacer(),

                  // Continue Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _continueWithRoles,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedRoles.isEmpty
                            ? AppColors.surfaceWhite1
                            : AppColors.primaryAccent,
                        foregroundColor: _selectedRoles.isEmpty
                            ? AppColors.text4
                            : AppColors.text1,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorders.borderRadiusSM,
                        ),
                        elevation: 0,
                      ),
                      child: isLoading
                          ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.text1,
                          ),
                        ),
                      )
                          : Text(
                        'Continue',
                        style: AppTextStyles.b1Bold,
                      ),
                    ),
                  ),

                  AppSpacing.verticalSpaceXXL,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}