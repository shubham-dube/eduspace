import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/announcement_model.dart';
import '../bloc/announcement_bloc.dart';

class CreateAnnouncementScreen extends StatefulWidget {
  final String batchId;
  final String currentUserId;
  final String currentUserName;

  const CreateAnnouncementScreen({
    super.key,
    required this.batchId,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<CreateAnnouncementScreen> createState() => _CreateAnnouncementScreenState();
}

class _CreateAnnouncementScreenState extends State<CreateAnnouncementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  AnnouncementPriority _selectedPriority = AnnouncementPriority.normal;
  bool _isPinned = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _createAnnouncement() {
    if (_formKey.currentState!.validate()) {
      context.read<AnnouncementBloc>().add(
        CreateAnnouncement(
          batchId: widget.batchId,
          title: _titleController.text.trim(),
          message: _messageController.text.trim(),
          priority: _selectedPriority,
          createdBy: widget.currentUserId,
          creatorName: widget.currentUserName,
          pinned: _isPinned,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnnouncementBloc, AnnouncementState>(
      listener: (context, state) {
        if (state is AnnouncementCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Announcement created successfully'),
              backgroundColor: AppColors.positive,
            ),
          );
          Navigator.pop(context);
        } else if (state is AnnouncementCreationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.negative,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.base1,
        appBar: AppBar(
          backgroundColor: AppColors.base1,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: AppColors.text1),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('Create Announcement', style: AppTextStyles.h3Bold),
          actions: [
            BlocBuilder<AnnouncementBloc, AnnouncementState>(
              builder: (context, state) {
                final isCreating = state is AnnouncementCreating;

                return TextButton(
                  onPressed: isCreating ? null : _createAnnouncement,
                  child: isCreating
                      ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
                    ),
                  )
                      : Text(
                    'Post',
                    style: AppTextStyles.b1Bold.copyWith(
                      color: AppColors.primaryAccent,
                    ),
                  ),
                );
              },
            ),
            AppSpacing.horizontalSpaceSM,
          ],
        ),
        body: SingleChildScrollView(
          padding: AppSpacing.paddingLG,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Input
                Text('Title', style: AppTextStyles.b1Bold),
                AppSpacing.verticalSpaceXS,
                TextFormField(
                  controller: _titleController,
                  style: AppTextStyles.b1Regular,
                  maxLength: 100,
                  decoration: InputDecoration(
                    hintText: 'Enter announcement title',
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
                    counterStyle: AppTextStyles.s1Regular.text4,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),

                AppSpacing.verticalSpaceLG,

                // Message Input
                Text('Message', style: AppTextStyles.b1Bold),
                AppSpacing.verticalSpaceXS,
                TextFormField(
                  controller: _messageController,
                  style: AppTextStyles.b1Regular,
                  maxLines: 6,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: 'Enter announcement message',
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
                    counterStyle: AppTextStyles.s1Regular.text4,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a message';
                    }
                    return null;
                  },
                ),

                AppSpacing.verticalSpaceXL,

                // Priority Selection
                Text('Priority', style: AppTextStyles.b1Bold),
                AppSpacing.verticalSpaceMD,

                _PriorityOption(
                  priority: AnnouncementPriority.urgent,
                  isSelected: _selectedPriority == AnnouncementPriority.urgent,
                  onTap: () => setState(() => _selectedPriority = AnnouncementPriority.urgent),
                ),

                AppSpacing.verticalSpaceMD,

                _PriorityOption(
                  priority: AnnouncementPriority.important,
                  isSelected: _selectedPriority == AnnouncementPriority.important,
                  onTap: () => setState(() => _selectedPriority = AnnouncementPriority.important),
                ),

                AppSpacing.verticalSpaceMD,

                _PriorityOption(
                  priority: AnnouncementPriority.normal,
                  isSelected: _selectedPriority == AnnouncementPriority.normal,
                  onTap: () => setState(() => _selectedPriority = AnnouncementPriority.normal),
                ),

                AppSpacing.verticalSpaceXL,

                // Pin Option
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite1,
                    borderRadius: AppBorders.borderRadiusSM,
                    border: Border.all(color: AppColors.border1),
                  ),
                  child: CheckboxListTile(
                    value: _isPinned,
                    onChanged: (value) => setState(() => _isPinned = value ?? false),
                    title: Text('Pin this announcement', style: AppTextStyles.b1Bold),
                    subtitle: Text(
                      'Pinned announcements appear at the top',
                      style: AppTextStyles.s1Regular.text3,
                    ),
                    activeColor: AppColors.primaryAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppBorders.borderRadiusSM,
                    ),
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

class _PriorityOption extends StatelessWidget {
  final AnnouncementPriority priority;
  final bool isSelected;
  final VoidCallback onTap;

  const _PriorityOption({
    required this.priority,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getPriorityColor(priority);
    final icon = _getPriorityIcon(priority);
    final label = _getPriorityLabel(priority);
    final description = _getPriorityDescription(priority);

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.1) : AppColors.surfaceWhite1,
        borderRadius: AppBorders.borderRadiusSM,
        border: Border.all(
          color: isSelected ? color : AppColors.border1,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusSM,
          child: Padding(
            padding: AppSpacing.paddingMD,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                AppSpacing.horizontalSpaceMD,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: AppTextStyles.b1Bold),
                      Text(description, style: AppTextStyles.s1Regular.text3),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check_circle, color: color, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return AppColors.negative;
      case AnnouncementPriority.important:
        return AppColors.secondaryAccent;
      case AnnouncementPriority.normal:
        return AppColors.text3;
    }
  }

  IconData _getPriorityIcon(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return Icons.warning_rounded;
      case AnnouncementPriority.important:
        return Icons.info_rounded;
      case AnnouncementPriority.normal:
        return Icons.notifications_rounded;
    }
  }

  String _getPriorityLabel(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return 'Urgent';
      case AnnouncementPriority.important:
        return 'Important';
      case AnnouncementPriority.normal:
        return 'Normal';
    }
  }

  String _getPriorityDescription(AnnouncementPriority priority) {
    switch (priority) {
      case AnnouncementPriority.urgent:
        return 'Critical updates that need immediate attention';
      case AnnouncementPriority.important:
        return 'Important notices that should be read soon';
      case AnnouncementPriority.normal:
        return 'General announcements and updates';
    }
  }
}