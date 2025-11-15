import 'package:eduspace/features/tests/presentations/screens/test_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/domain/models/app_user.dart';
import '../../domains/repositories/test_repository.dart';
import '../bloc/test_bloc.dart';
import '../widgets/test_card.dart';
import 'create_test_screen.dart';

class TestsScreen extends StatefulWidget {
  final String batchId;
  final AppUser currentUser;
  final bool isTeacher;

  const TestsScreen({
    super.key,
    required this.batchId,
    required this.currentUser,
    required this.isTeacher
  });

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {

  @override
  void initState() {
    context.read<TestBloc>().add(LoadTests(widget.batchId));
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
          'Tests',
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
                    builder: (context) => CreateTestScreen(
                      batchId: widget.batchId,
                      currentUser: widget.currentUser,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: BlocConsumer<TestBloc, TestState>(
        buildWhen: (prev, curr) => curr is TestError || curr is TestLoading || curr is TestsLoaded,
        listener: (context, state) {
          if (state is TestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TestLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryAccent,
              ),
            );
          }

          if (state is TestsLoaded) {
            if (state.tests.isEmpty) {
              return _buildEmptyState();
            }

            // Separate tests by status
            final upcomingTests =
            state.tests.where((test) => test.isUpcoming).toList();
            final completedTests =
            state.tests.where((test) => test.isCompleted).toList();

            return RefreshIndicator(
              onRefresh: () async {
                context.read<TestBloc>().add(LoadTests(widget.batchId));
              },
              color: AppColors.primaryAccent,
              backgroundColor: AppColors.base2,
              child: ListView(
                padding: AppSpacing.paddingLG,
                children: [
                  if (upcomingTests.isNotEmpty) ...[
                    _buildSectionHeader('Upcoming Tests'),
                    AppSpacing.verticalSpaceMD,
                    ...upcomingTests.map(
                          (test) => Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        child: TestCard(
                          test: test,
                          currentUser: widget.currentUser,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) =>
                                  TestDetailsScreen(
                                      testId: test.testId,
                                      currentUser: widget.currentUser,
                                      isTeacher: widget.isTeacher
                                  )
                              )
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                  if (completedTests.isNotEmpty) ...[
                    if (upcomingTests.isNotEmpty)
                      AppSpacing.verticalSpaceLG,
                    _buildSectionHeader('Past Tests'),
                    AppSpacing.verticalSpaceMD,
                    ...completedTests.map(
                          (test) => Padding(
                        padding: EdgeInsets.only(
                          bottom: AppSpacing.md,
                        ),
                        child: TestCard(
                          test: test,
                          currentUser: widget.currentUser,
                          onTap: () {
                            MaterialPageRoute(builder: (context) =>
                                TestDetailsScreen(
                                    testId: test.testId,
                                    currentUser: widget.currentUser,
                                  isTeacher: widget.isTeacher,
                                )
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h3Bold.text2,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.quiz_outlined,
            size: 80,
            color: AppColors.text5,
          ),
          AppSpacing.verticalSpaceLG,
          Text(
            'No Tests Yet',
            style: AppTextStyles.h3Bold.text2,
          ),
          AppSpacing.verticalSpaceSM,
          Text(
            widget.isTeacher
                ? 'Create a test to assess students'
                : 'No tests have been scheduled',
            style: AppTextStyles.b2Regular.text3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}