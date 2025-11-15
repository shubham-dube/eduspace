import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domains/models/announcement_model.dart';
import '../../domains/repositories/announcement_repository.dart';
import '../bloc/announcement_bloc.dart';
import '../widgets/announcement_card.dart';
import 'create_announcement_screen.dart';

class AnnouncementsScreen extends StatefulWidget {
  final String batchId;
  final AppUser currentUser;

  const AnnouncementsScreen({
    super.key,
    required this.batchId,
    required this.currentUser,
  });

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {

  @override
  void initState() {
    context.read<AnnouncementBloc>().add(LoadAnnouncements(widget.batchId));
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.base1,
      appBar: AppBar(
        backgroundColor: AppColors.base1,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Announcements', style: AppTextStyles.h3Bold),
      ),
      floatingActionButton: widget.currentUser.isTeacher
          ? FloatingActionButton.extended(
        onPressed: () => _navigateToCreate(context),
        backgroundColor: AppColors.primaryAccent,
        icon: Icon(Icons.add, color: AppColors.text1),
        label: Text('Create', style: AppTextStyles.b2Bold),
      )
          : null,
      body: BlocBuilder<AnnouncementBloc, AnnouncementState>(
        buildWhen: (prev, curr) => curr is AnnouncementLoading || curr is AnnouncementError || curr is AnnouncementsLoaded ,
        builder: (context, state) {
          if (state is AnnouncementLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AnnouncementError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: AppColors.negative),
                  AppSpacing.verticalSpaceMD,
                  Text(state.message, style: AppTextStyles.b1Regular.text3),
                ],
              ),
            );
          }

          if (state is! AnnouncementsLoaded) {
            return const SizedBox();
          }

          final List<AnnouncementModel> pinnedAnnouncements = state.pinnedAnnouncements;
          final List<AnnouncementModel> regularAnnouncements = state.regularAnnouncements;

          if (pinnedAnnouncements.isEmpty && regularAnnouncements.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<AnnouncementBloc>().add(LoadAnnouncements(widget.batchId));
              // await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView(
              padding: AppSpacing.paddingLG,
              children: [
                // Pinned Section
                if (pinnedAnnouncements.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(Icons.push_pin, size: 20, color: AppColors.secondaryAccent),
                      AppSpacing.horizontalSpaceXS,
                      Text('Pinned', style: AppTextStyles.h3Bold),
                    ],
                  ),
                  AppSpacing.verticalSpaceMD,
                  ...pinnedAnnouncements.map((AnnouncementModel announcement) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnnouncementCard(
                        announcement: announcement,
                        isTeacher: widget.currentUser.isTeacher,
                        currentUserId: widget.currentUser.uid,
                        onTap: () => _showAnnouncementDetails(context, announcement),
                        onPin: widget.currentUser.isTeacher
                            ? () => _togglePin(context, announcement)
                            : null,
                        onDelete: widget.currentUser.isTeacher
                            ? () => _deleteAnnouncement(context, announcement)
                            : null,
                      ),
                    );
                  }).toList(),
                  AppSpacing.verticalSpaceXL,
                ],

                // Regular Announcements
                if (regularAnnouncements.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(Icons.campaign_outlined, size: 20, color: AppColors.text2),
                      AppSpacing.horizontalSpaceXS,
                      Text(
                        pinnedAnnouncements.isNotEmpty
                            ? 'All Announcements'
                            : 'Announcements',
                        style: AppTextStyles.h3Bold,
                      ),
                    ],
                  ),
                  AppSpacing.verticalSpaceMD,
                  ...regularAnnouncements.map((announcement) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnnouncementCard(
                        announcement: announcement,
                        isTeacher: widget.currentUser.isTeacher,
                        currentUserId: widget.currentUser.uid,
                        onTap: () => _showAnnouncementDetails(context, announcement),
                        onPin: widget.currentUser.isTeacher
                            ? () => _togglePin(context, announcement)
                            : null,
                        onDelete: widget.currentUser.isTeacher
                            ? () => _deleteAnnouncement(context, announcement)
                            : null,
                      ),
                    );
                  }).toList(),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: AppBorders.borderRadiusLG,
            ),
            child: Icon(
              Icons.campaign_outlined,
              size: 40,
              color: AppColors.text4,
            ),
          ),
          AppSpacing.verticalSpaceXL,
          Text('No Announcements Yet', style: AppTextStyles.h3Bold),
          AppSpacing.verticalSpaceXS,
          Text(
            widget.currentUser.isTeacher
                ? 'Create your first announcement'
                : 'No announcements have been posted',
            style: AppTextStyles.b2Regular.text3,
          ),
          if (widget.currentUser.isTeacher) ...[
            AppSpacing.verticalSpaceXL,
            ElevatedButton.icon(
              onPressed: () => _navigateToCreate(context),
              icon: Icon(Icons.add),
              label: Text('Create Announcement'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: context.read<AnnouncementBloc>(),
          child: CreateAnnouncementScreen(
            batchId: widget.batchId,
            currentUserId: widget.currentUser.uid,
            currentUserName: widget.currentUser.name,
          ),
        ),
      ),
    );
  }

  void _showAnnouncementDetails(BuildContext context, announcement) {
    // Mark as read if not teacher
    if (!widget.currentUser.isTeacher && !announcement.readBy.contains(widget.currentUser.uid)) {
      context.read<AnnouncementBloc>().add(
        MarkAnnouncementAsRead(
          announcementId: announcement.id,
          userId: widget.currentUser.uid,
        ),
      );
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.base1,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AnnouncementDetailsModal(
        announcement: announcement,
        currentUser: widget.currentUser,
      ),
    );
  }

  void _togglePin(BuildContext context, AnnouncementModel announcement) {
    context.read<AnnouncementBloc>().add(//change
      TogglePin(announcementId: announcement.announcementId, pinned: !announcement.pinned),
    );
  }

  void _deleteAnnouncement(BuildContext context, announcement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.base2,
        title: Text('Delete Announcement', style: AppTextStyles.h3Bold),
        content: Text(
          'Are you sure you want to delete this announcement?',
          style: AppTextStyles.b1Regular,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTextStyles.b2Bold.text3),
          ),
          TextButton(
            onPressed: () {
              context.read<AnnouncementBloc>().add(
                DeleteAnnouncement(announcement.id),
              );
              Navigator.pop(context);
            },
            child: Text(
              'Delete',
              style: AppTextStyles.b2Bold.copyWith(color: AppColors.negative),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementDetailsModal extends StatelessWidget {
  final announcement;
  final AppUser currentUser;

  const _AnnouncementDetailsModal({
    required this.announcement,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingXL,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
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
            Text(announcement.title, style: AppTextStyles.h2Bold),
            AppSpacing.verticalSpaceMD,
            Text(announcement.message, style: AppTextStyles.b1Regular.text2),
            AppSpacing.verticalSpaceXL,
            Divider(color: AppColors.border1),
            AppSpacing.verticalSpaceMD,
            Row(
              children: [
                Icon(Icons.person_outline, size: 16, color: AppColors.text3),
                AppSpacing.horizontalSpaceXS,
                Text(announcement.creatorName, style: AppTextStyles.b2Regular.text3),
              ],
            ),
            AppSpacing.verticalSpaceXS,
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: AppColors.text3),
                AppSpacing.horizontalSpaceXS,
                Text(
                  announcement.createdAt.toString().split('.')[0],
                  style: AppTextStyles.b2Regular.text3,
                ),
              ],
            ),
            AppSpacing.verticalSpaceXL,
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Close', style: AppTextStyles.b1Bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}