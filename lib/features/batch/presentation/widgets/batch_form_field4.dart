// lib/features/batch/presentation/widgets/batch_form_field.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';

class BatchFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final bool isCode;
  final String? Function(String?)? validator;

  const BatchFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.isCode = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.b1Bold),
        AppSpacing.verticalSpaceXS,
        TextFormField(
          controller: controller,
          validator: validator,
          textCapitalization: isCode ? TextCapitalization.characters : TextCapitalization.words,
          style: AppTextStyles.b1Regular,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.b1Regular.text4,
            prefixIcon: Icon(icon, color: AppColors.text3),
            filled: true,
            fillColor: AppColors.surfaceWhite1,
            border: OutlineInputBorder(
              borderRadius: AppBorders.borderRadiusSM,
              borderSide: BorderSide(color: AppColors.border1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppBorders.borderRadiusSM,
              borderSide: BorderSide(color: AppColors.border1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppBorders.borderRadiusSM,
              borderSide: BorderSide(color: AppColors.primaryAccent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppBorders.borderRadiusSM,
              borderSide: BorderSide(color: AppColors.negative),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }
}