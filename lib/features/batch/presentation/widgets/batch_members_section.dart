// lib/features/batch/presentation/widgets/batch_members_section.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../home/domain/models/batch_model.dart';
import 'member_list_item.dart';

class BatchMembersSection extends StatelessWidget {
  final Batch batch;

  const BatchMembersSection({
    super.key,
    required this.batch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Members', style: AppTextStyles.h3Bold),
        AppSpacing.verticalSpaceMD,

        // Teachers Section
        if (batch.teachers.isNotEmpty) ...[
          Text(
            'Teachers (${batch.teachers.length})',
            style: AppTextStyles.b2Bold.text3,
          ),
          AppSpacing.verticalSpaceSM,
          ...batch.teachers.map((teacherId) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildMemberItem(teacherId, true),
          )),
          AppSpacing.verticalSpaceMD,
        ],

        // Students Section
        if (batch.students.isNotEmpty) ...[
          Text(
            'Students (${batch.students.length})',
            style: AppTextStyles.b2Bold.text3,
          ),
          AppSpacing.verticalSpaceSM,
          ...batch.students.map((studentId) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildMemberItem(studentId, false),
          )),
        ],

        // Empty state
        if (batch.students.isEmpty && batch.teachers.length <= 1)
          Container(
            padding: AppSpacing.paddingXL,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border1),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 48,
                  color: AppColors.text4,
                ),
                AppSpacing.verticalSpaceMD,
                Text(
                  'No students yet',
                  style: AppTextStyles.b1Bold.text3,
                ),
                AppSpacing.verticalSpaceXS,
                Text(
                  'Share the batch code to invite students',
                  style: AppTextStyles.b2Regular.text4,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMemberItem(String userId, bool isTeacher) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite1,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border1),
            ),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.text4),
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return MemberListItem(
            name: 'Unknown User',
            email: '',
            isTeacher: isTeacher,
            isCreator: batch.createdBy == userId,
          );
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        return MemberListItem(
          name: userData['name'] ?? 'Unknown',
          email: userData['email'] ?? '',
          photoUrl: userData['photoUrl'],
          isTeacher: isTeacher,
          isCreator: batch.createdBy == userId,
        );
      },
    );
  }
}