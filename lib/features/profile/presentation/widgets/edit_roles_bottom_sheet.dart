import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditRolesBottomSheet extends StatefulWidget {
  final List<String> currentRoles;

  const EditRolesBottomSheet({
    super.key,
    required this.currentRoles,
  });

  @override
  State<EditRolesBottomSheet> createState() => _EditRolesBottomSheetState();
}

class _EditRolesBottomSheetState extends State<EditRolesBottomSheet> {
  late Set<String> _selectedRoles;

  @override
  void initState() {
    super.initState();
    _selectedRoles = Set.from(widget.currentRoles);
  }

  void _toggleRole(String role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        _selectedRoles.add(role);
      }
    });
  }

  void _saveRoles() {
    if (_selectedRoles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one role'),
          backgroundColor: AppColors.negative,
        ),
      );
      return;
    }

    context.read<ProfileBloc>().add(
      UpdateProfileRoles(_selectedRoles.toList()),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.base1,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      padding: AppSpacing.paddingXL,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border2,
                borderRadius: AppBorders.borderRadiusCircle,
              ),
            ),
          ),

          AppSpacing.verticalSpaceXL,

          // Title
          Text('Edit Roles', style: AppTextStyles.h2Bold),

          AppSpacing.verticalSpaceXS,

          Text(
            'Select your roles in the app',
            style: AppTextStyles.b2Regular.text3,
          ),

          AppSpacing.verticalSpaceXL,

          // Teacher Role
          _RoleSelectionCard(
            icon: Icons.school,
            title: 'Teacher',
            description: 'Create and manage batches, assignments',
            isSelected: _selectedRoles.contains('teacher'),
            onTap: () => _toggleRole('teacher'),
          ),

          AppSpacing.verticalSpaceMD,

          // Student Role
          _RoleSelectionCard(
            icon: Icons.person,
            title: 'Student',
            description: 'Join batches and submit assignments',
            isSelected: _selectedRoles.contains('student'),
            onTap: () => _toggleRole('student'),
          ),

          AppSpacing.verticalSpaceXL,

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text('Cancel', style: AppTextStyles.b1Bold),
                ),
              ),
              AppSpacing.horizontalSpaceMD,
              Expanded(
                child: BlocBuilder<ProfileBloc, ProfileState>(
                  builder: (context, state) {
                    final isUpdating = state is ProfileUpdating;

                    return ElevatedButton(
                      onPressed: isUpdating ? null : _saveRoles,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedRoles.isEmpty
                            ? AppColors.surfaceWhite1
                            : AppColors.primaryAccent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isUpdating
                          ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            AppColors.text1,
                          ),
                        ),
                      )
                          : Text('Save', style: AppTextStyles.b1Bold),
                    );
                  },
                ),
              ),
            ],
          ),

          AppSpacing.verticalSpaceMD,
        ],
      ),
    );
  }
}

class _RoleSelectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleSelectionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.surfaceWhite2 : AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: isSelected ? AppColors.primaryAccent : AppColors.border1,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusMD,
          child: Padding(
            padding: AppSpacing.paddingLG,
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryAccent.withOpacity(0.1)
                        : AppColors.surfaceWhite2,
                    borderRadius: AppBorders.borderRadiusSM,
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: isSelected
                        ? AppColors.primaryAccent
                        : AppColors.text3,
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.b1Bold.copyWith(
                          color: isSelected
                              ? AppColors.text1
                              : AppColors.text2,
                        ),
                      ),
                      AppSpacing.verticalSpaceXS,
                      Text(
                        description,
                        style: AppTextStyles.s1Regular.text3,
                      ),
                    ],
                  ),
                ),

                AppSpacing.horizontalSpaceMD,

                // Checkmark
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? AppColors.primaryAccent
                        : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryAccent
                          : AppColors.border2,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.text1,
                  )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}