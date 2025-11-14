import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/google_sign_in_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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

          return SafeArea(
            child: Padding(
              padding: AppSpacing.paddingHorizontalXL,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App Logo/Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite1,
                      borderRadius: AppBorders.borderRadiusLG,
                      border: Border.all(
                        color: AppColors.border1,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      size: 48,
                      color: AppColors.primaryAccent,
                    ),
                  ),

                  AppSpacing.verticalSpaceXXXL,

                  // Welcome Text
                  Text(
                    'Welcome to Eduspace\nClassroom',
                    style: AppTextStyles.h1Bold.copyWith(
                      height: 1.2,
                    ),
                    textAlign: TextAlign.left,
                  ),

                  AppSpacing.verticalSpaceLG,

                  Text(
                    'Manage your coaching batches,\nattendance, and assignments effortlessly',
                    style: AppTextStyles.b1Regular.text3,
                    textAlign: TextAlign.left,
                  ),

                  AppSpacing.verticalSpaceXXXL,
                  AppSpacing.verticalSpaceXXXL,

                  // Google Sign In Button
                  GoogleSignInButton(
                    onPressed: isLoading
                        ? null
                        : () {
                      context.read<AuthBloc>().add(SignInWithGoogleRequested());
                    },
                    isLoading: isLoading,
                  ),

                  AppSpacing.verticalSpaceXL,

                  // Terms and Privacy
                  Text(
                    'By signing in, you agree to our Terms of Service\nand Privacy Policy',
                    style: AppTextStyles.s1Regular.text4,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}