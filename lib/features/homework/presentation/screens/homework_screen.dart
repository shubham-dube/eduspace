import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_borders.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domain/repositories/homework_repository.dart';
import '../bloc/homework_bloc.dart';
import '../widgets/homework_card.dart';
import 'create_homework_screen.dart';
import 'homework_details_screen.dart';

class HomeworkScreen extends StatefulWidget {
  final String batchId;
  final AppUser currentUser;
  final bool isTeacher;

  const HomeworkScreen({
    super.key,
    required this.batchId,
    required this.currentUser,
    required this.isTeacher
  });

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {

  @override
  void initState() {
    context.read<HomeworkBloc>().add(LoadHomework(widget.batchId));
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
          icon: const Icon(Icons.arrow_back, color: AppColors.text1),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Homework',
          style: AppTextStyles.h2Bold.text1,
        ),
        actions: [
          if (widget.isTeacher)
            IconButton(
              icon: const Icon(Icons.add, color: AppColors.primaryAccent),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateHomeworkScreen(
                      batchId: widget.batchId,
                      currentUser: widget.currentUser,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: BlocConsumer<HomeworkBloc, HomeworkState>(
        buildWhen: (previous, current) => current is HomeworkError || current is HomeworkLoaded || current is HomeworkLoading,
        listener: (context, state) {
          if (state is HomeworkError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is HomeworkLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is HomeworkLoaded) {
            if (state.homework.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<HomeworkBloc>().add(LoadHomework(widget.batchId));
              },
              color: AppColors.primaryAccent,
              backgroundColor: AppColors.base2,
              child: ListView.separated(
                padding: AppSpacing.paddingLG,
                itemCount: state.homework.length,
                separatorBuilder: (context, index) =>
                AppSpacing.verticalSpaceMD,
                itemBuilder: (context, index) {
                  final homework = state.homework[index];
                  return HomeworkCard(
                    homework: homework,
                    currentUser: widget.currentUser,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context)=>
                            HomeworkDetailsScreen(
                              homeworkId: homework.homeworkId,
                              currentUser: widget.currentUser,
                              isTeacher: widget.isTeacher
                            ))
                      );
                    },

                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 80,
            color: AppColors.text5,
          ),
          AppSpacing.verticalSpaceLG,
          Text(
            'No Homework Yet',
            style: AppTextStyles.h3Bold.text2,
          ),
          AppSpacing.verticalSpaceSM,
          Text(
            widget.isTeacher
                ? 'Create homework to assign to students'
                : 'No homework has been assigned',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}