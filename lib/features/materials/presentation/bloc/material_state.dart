// lib/features/materials/presentation/bloc/material_state.dart

import '../../domain/models/material_model.dart';

abstract class MaterialState {}

class MaterialInitial extends MaterialState {}

class MaterialLoading extends MaterialState {}

class MaterialUploading extends MaterialState {
  final double progress;

  MaterialUploading(this.progress);
}

class MaterialsLoaded extends MaterialState {
  final List<Material> materials;

  MaterialsLoaded(this.materials);
}

class MaterialUploadSuccess extends MaterialState {
  final Material material;

  MaterialUploadSuccess(this.material);
}

class MaterialDeleteSuccess extends MaterialState {}

class MaterialError extends MaterialState {
  final String message;

  MaterialError(this.message);
}