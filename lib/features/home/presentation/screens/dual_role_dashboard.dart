import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../bloc/home_bloc.dart';
import 'teacher_dashboard.dart';
import 'student_dashboard.dart';

class DualRoleDashboard extends StatefulWidget {
  final AppUser user;

  const DualRoleDashboard({
    super.key,
    required this.user,
  });

  @override
  State<DualRoleDashboard> createState() => _DualRoleDashboardState();
}

class _DualRoleDashboardState extends State<DualRoleDashboard> {
  int _selectedIndex = 0; // 0 = Teacher, 1 = Student

  @override
  void initState() {
    super.initState();
    // Load teacher data by default
    _loadRoleData(true);
  }

  void _loadRoleData(bool isTeacher) {
    context.read<HomeBloc>().add(LoadHomeData(
      userId: widget.user.uid,
      isTeacher: isTeacher,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Role Switcher
        Container(
          margin: AppSpacing.paddingHorizontalLG,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite1,
            borderRadius: AppBorders.borderRadiusSM,
            border: Border.all(
              color: AppColors.border1,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _RoleSwitchButton(
                  icon: Icons.school,
                  label: 'Teacher',
                  isSelected: _selectedIndex == 0,
                  onTap: () {
                    setState(() => _selectedIndex = 0);
                    _loadRoleData(true);
                  },
                ),
              ),
              AppSpacing.horizontalSpaceXS,
              Expanded(
                child: _RoleSwitchButton(
                  icon: Icons.person,
                  label: 'Student',
                  isSelected: _selectedIndex == 1,
                  onTap: () {
                    setState(() => _selectedIndex = 1);
                    _loadRoleData(false);
                  },
                ),
              ),
            ],
          ),
        ),

        AppSpacing.verticalSpaceLG,

        // Dashboard Content
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            child: _selectedIndex == 0
                ? TeacherDashboard(
              key: const ValueKey('teacher'),
              user: widget.user,
            )
                : StudentDashboard(
              key: const ValueKey('student'),
              user: widget.user,
            ),
          ),
        ),
      ],
    );
  }
}

class _RoleSwitchButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleSwitchButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryAccent : Colors.transparent,
        borderRadius: AppBorders.borderRadiusXS,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusXS,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? AppColors.text1 : AppColors.text3,
                ),
                AppSpacing.horizontalSpaceXS,
                Text(
                  label,
                  style: AppTextStyles.b2Bold.copyWith(
                    color: isSelected ? AppColors.text1 : AppColors.text3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}