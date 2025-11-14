// lib/features/materials/presentation/screens/materials_screen.dart

import 'package:flutter/material.dart' hide MaterialState;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../home/domain/models/batch_model.dart';
import '../../domain/repositories/material_repository.dart';
import '../bloc/material_bloc.dart';
import '../bloc/material_event.dart';
import '../bloc/material_state.dart';
import '../widgets/material_card.dart';
import 'upload_material_screen.dart';

class MaterialsScreen extends StatelessWidget {
  final Batch batch;

  const MaterialsScreen({
    super.key,
    required this.batch,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MaterialBloc(
        materialRepository: MaterialRepository(),
      )..add(LoadMaterials(batch.batchId)),
      child: BlocConsumer<MaterialBloc, MaterialState>(
        listener: (context, state) {
          if (state is MaterialDeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Material deleted successfully',
                  style: AppTextStyles.b2Regular,
                ),
                backgroundColor: AppColors.positive,
              ),
            );
            // Reload materials
            context.read<MaterialBloc>().add(LoadMaterials(batch.batchId));
          } else if (state is MaterialError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.negative,
              ),
            );
          }
        },
        builder: (context, materialState) {
          return Scaffold(
            backgroundColor: AppColors.base1,
            appBar: AppBar(
              backgroundColor: AppColors.base1,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: AppColors.text1),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Materials', style: AppTextStyles.h3Bold),
                  Text(
                    batch.name,
                    style: AppTextStyles.s1Regular.text4,
                  ),
                ],
              ),
            ),
            body: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                final currentUserId = authState.user.uid;
                final isTeacher = batch.teachers.contains(currentUserId);

                if (materialState is MaterialLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (materialState is MaterialError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.negative,
                        ),
                        AppSpacing.verticalSpaceMD,
                        Text(
                          materialState.message,
                          style: AppTextStyles.b1Regular.text3,
                        ),
                      ],
                    ),
                  );
                }

                if (materialState is! MaterialsLoaded) {
                  return const SizedBox();
                }

                final materials = materialState.materials;

                if (materials.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: AppSpacing.paddingLG,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.folder_open,
                            size: 64,
                            color: AppColors.text4,
                          ),
                          AppSpacing.verticalSpaceMD,
                          Text(
                            'No materials yet',
                            style: AppTextStyles.h3Bold.text3,
                          ),
                          AppSpacing.verticalSpaceXS,
                          Text(
                            isTeacher
                                ? 'Upload your first material'
                                : 'Materials will appear here',
                            style: AppTextStyles.b2Regular.text4,
                            textAlign: TextAlign.center,
                          ),
                          if (isTeacher) ...[
                            AppSpacing.verticalSpaceXL,
                            ElevatedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UploadMaterialScreen(
                                      batchId: batch.batchId,
                                    ),
                                  ),
                                );
                                if (result == true && context.mounted) {
                                  context.read<MaterialBloc>().add(
                                    LoadMaterials(batch.batchId),
                                  );
                                }
                              },
                              icon: Icon(Icons.upload),
                              label: Text('Upload Material'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryAccent,
                                foregroundColor: AppColors.text1,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<MaterialBloc>().add(LoadMaterials(batch.batchId));
                    await Future.delayed(const Duration(milliseconds: 500));
                  },
                  child: ListView.separated(
                    padding: AppSpacing.paddingLG,
                    itemCount: materials.length,
                    separatorBuilder: (context, index) =>
                    AppSpacing.verticalSpaceMD,
                    itemBuilder: (context, index) {
                      final material = materials[index];
                      final canDelete = material.uploadedBy == currentUserId;

                      return MaterialCard(
                        material: material,
                        canDelete: canDelete,
                        onDelete: () => _showDeleteDialog(
                          context,
                          material.id,
                          material.uploadedBy,
                          currentUserId,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            floatingActionButton: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                if (authState is! Authenticated) return const SizedBox();
                final isTeacher =
                batch.teachers.contains(authState.user.uid);

                if (!isTeacher) return const SizedBox();

                return FloatingActionButton.extended(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UploadMaterialScreen(
                          batchId: batch.batchId,
                        ),
                      ),
                    );
                    if (result == true && context.mounted) {
                      context.read<MaterialBloc>().add(
                        LoadMaterials(batch.batchId),
                      );
                    }
                  },
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: AppColors.text1,
                  icon: Icon(Icons.upload),
                  label: Text('Upload', style: AppTextStyles.b2Bold),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context,
      String materialId,
      String uploadedBy,
      String currentUserId,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.base2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.border1),
        ),
        title: Text('Delete Material?', style: AppTextStyles.h3Bold),
        content: Text(
          'This action cannot be undone.',
          style: AppTextStyles.b2Regular.text3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTextStyles.b2Bold.text3),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<MaterialBloc>().add(
                DeleteMaterial(
                  materialId: materialId,
                  uploadedBy: uploadedBy,
                  currentUserId: currentUserId,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: AppColors.text1,
            ),
            child: Text('Delete', style: AppTextStyles.b2Bold),
          ),
        ],
      ),
    );
  }
}