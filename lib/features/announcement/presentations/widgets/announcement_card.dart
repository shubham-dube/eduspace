import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../domains/models/announcement_model.dart';

class AnnouncementCard extends StatelessWidget {
  final AnnouncementModel announcement;
  final bool isTeacher;
  final String currentUserId;
  final VoidCallback onTap;
  final VoidCallback? onPin;
  final VoidCallback? onDelete;

  const AnnouncementCard({
    super.key,
    required this.announcement,
    required this.isTeacher,
    required this.currentUserId,
    required this.onTap,
    this.onPin,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isRecent = DateTime.now().difference(announcement.createdAt).inHours < 24;
    final isRead = announcement.readBy.contains(currentUserId);

    return Container(
      decoration: BoxDecoration(
        color: isRead ? AppColors.surfaceWhite1 : AppColors.surfaceWhite2,
        borderRadius: AppBorders.borderRadiusMD,
        border: Border.all(
          color: isRead ? AppColors.border1 : _getPriorityColor().withOpacity(0.3),
          width: isRead ? 1 : 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppBorders.borderRadiusMD,
          child: Padding(
            padding: AppSpacing.paddingLG,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    // Priority Icon
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _getPriorityColor().withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getPriorityIcon(),
                        color: _getPriorityColor(),
                        size: 16,
                      ),
                    ),

                    AppSpacing.horizontalSpaceXS,

                    // Priority Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getPriorityColor().withOpacity(0.1),
                        borderRadius: AppBorders.borderRadiusXS,
                      ),
                      child: Text(
                        _getPriorityLabel().toUpperCase(),
                        style: AppTextStyles.s2Regular.copyWith(
                          color: _getPriorityColor(),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    if (announcement.pinned) ...[
                      AppSpacing.horizontalSpaceXS,
                      Icon(
                        Icons.push_pin,
                        size: 16,
                        color: AppColors.secondaryAccent,
                      ),
                    ],

                    if (isRecent) ...[
                      AppSpacing.horizontalSpaceXS,
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.positive.withOpacity(0.1),
                          borderRadius: AppBorders.borderRadiusXS,
                        ),
                        child: Text(
                          'NEW',
                          style: AppTextStyles.s2Regular.copyWith(
                            color: AppColors.positive,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],

                    const Spacer(),

                    // Teacher Actions
                    if (isTeacher && announcement.createdBy == currentUserId)
                      PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_vert,
                          color: AppColors.text3,
                          size: 20,
                        ),
                        color: AppColors.base2,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppBorders.borderRadiusSM,
                        ),
                        onSelected: (value) {
                          if (value == 'pin' && onPin != null) {
                            onPin!();
                          } else if (value == 'delete' && onDelete != null) {
                            onDelete!();
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'pin',
                            child: Row(
                              children: [
                                Icon(
                                  announcement.pinned ? Icons.push_pin_outlined : Icons.push_pin,
                                  size: 18,
                                  color: AppColors.text2,
                                ),
                                AppSpacing.horizontalSpaceXS,
                                Text(
                                  announcement.pinned ? 'Unpin' : 'Pin',
                                  style: AppTextStyles.b2Regular,
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: AppColors.negative,
                                ),
                                AppSpacing.horizontalSpaceXS,
                                Text(
                                  'Delete',
                                  style: AppTextStyles.b2Regular.copyWith(
                                    color: AppColors.negative,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),

                AppSpacing.verticalSpaceMD,

                // Title
                Text(
                  announcement.title,
                  style: AppTextStyles.b1Bold.copyWith(
                    color: isRead ? AppColors.text2 : AppColors.text1,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                AppSpacing.verticalSpaceXS,

                // Message Preview
                Text(
                  announcement.message,
                  style: AppTextStyles.b2Regular.copyWith(
                    color: isRead ? AppColors.text3 : AppColors.text2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                AppSpacing.verticalSpaceMD,

                // Footer
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 14,
                      color: AppColors.text4,
                    ),
                    AppSpacing.horizontalSpaceXS,
                    Text(
                      announcement.creatorName,
                      style: AppTextStyles.s1Regular.text4,
                    ),
                    AppSpacing.horizontalSpaceMD,
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: AppColors.text4,
                    ),
                    AppSpacing.horizontalSpaceXS,
                    Text(
                      _formatTime(announcement.createdAt),
                      style: AppTextStyles.s1Regular.text4,
                    ),
                    if (isTeacher && announcement.readBy.isNotEmpty) ...[
                      const Spacer(),
                      Icon(
                        Icons.visibility_outlined,
                        size: 14,
                        color: AppColors.text4,
                      ),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        '${announcement.readBy.length}',
                        style: AppTextStyles.s1Regular.text4,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor() {
    switch (announcement.priority) {
      case AnnouncementPriority.urgent:
        return AppColors.negative;
      case AnnouncementPriority.important:
        return AppColors.secondaryAccent;
      case AnnouncementPriority.normal:
        return AppColors.text3;
    }
  }

  IconData _getPriorityIcon() {
    switch (announcement.priority) {
      case AnnouncementPriority.urgent:
        return Icons.warning_rounded;
      case AnnouncementPriority.important:
        return Icons.info_rounded;
      case AnnouncementPriority.normal:
        return Icons.notifications_rounded;
    }
  }

  String _getPriorityLabel() {
    switch (announcement.priority) {
      case AnnouncementPriority.urgent:
        return 'Urgent';
      case AnnouncementPriority.important:
        return 'Important';
      case AnnouncementPriority.normal:
        return 'Normal';
    }
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(dateTime);
    }
  }
}