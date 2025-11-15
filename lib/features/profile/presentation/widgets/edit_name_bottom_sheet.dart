import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditNameBottomSheet extends StatefulWidget {
  final String currentName;

  const EditNameBottomSheet({
    super.key,
    required this.currentName,
  });

  @override
  State<EditNameBottomSheet> createState() => _EditNameBottomSheetState();
}

class _EditNameBottomSheetState extends State<EditNameBottomSheet> {
  late TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveName() {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileBloc>().add(
        UpdateProfileName(_nameController.text.trim()),
      );
      Navigator.pop(context);
    }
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
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Padding(
        padding: AppSpacing.paddingXL,
        child: Form(
          key: _formKey,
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
              Text('Edit Name', style: AppTextStyles.h2Bold),

              AppSpacing.verticalSpaceLG,

              // Name Input
              TextFormField(
                controller: _nameController,
                style: AppTextStyles.b1Regular,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: AppTextStyles.b2Regular.text3,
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
                    borderSide: BorderSide(
                      color: AppColors.primaryAccent,
                      width: 2,
                    ),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: AppBorders.borderRadiusSM,
                    borderSide: BorderSide(color: AppColors.negative),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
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
                          onPressed: isUpdating ? null : _saveName,
                          style: ElevatedButton.styleFrom(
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
        ),
      ),
    );
  }
}