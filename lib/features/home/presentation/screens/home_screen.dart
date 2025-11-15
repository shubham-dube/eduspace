import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/repositories/batch_repository.dart';
import '../../domain/repositories/home_repository.dart';
import '../bloc/home_bloc.dart';
import '../widgets/home_app_bar.dart';
import 'dual_role_dashboard.dart';
import 'student_dashboard.dart';
import 'teacher_dashboard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! Authenticated) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = authState.user;

        return BlocProvider(
          create: (context) => HomeBloc(
            homeRepository: HomeRepository(),
            batchRepository: BatchRepository(),
          )..add(LoadHomeData(
            userId: user.uid,
            isTeacher: user.isTeacher,
          )),
          child: Scaffold(
            backgroundColor: AppColors.base1,
            body: Stack(
              children: [
                // Positioned.fill(
                //   child: Opacity(
                //     opacity: 0.2,
                //     child: Image.asset(
                //       "assets/images/onboarding_background.png",
                //       fit: BoxFit.cover,
                //     ),
                //   ),
                // ),

                SafeArea(
                  child: Column(
                    children: [
                      // Custom App Bar
                      HomeAppBar(user: user),

                      // Dashboard Content
                      Expanded(
                        child: _buildDashboardContent(user),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDashboardContent(user) {
    // Dual role - show both teacher and student sections
    if (user.isBoth) {
      return DualRoleDashboard(user: user);
    }

    // Teacher only
    if (user.isTeacher) {
      return TeacherDashboard(user: user);
    }

    // Student only
    return StudentDashboard(user: user);
  }
}