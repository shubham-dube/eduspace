// lib/features/materials/presentation/bloc/material_event.dart

import 'dart:io';

abstract class MaterialEvent {}

class LoadMaterials extends MaterialEvent {
  final String batchId;

  LoadMaterials(this.batchId);
}

class UploadMaterial extends MaterialEvent {
  final String batchId;
  final String title;
  final String? description;
  final File file;
  final String fileName;
  final String uploadedBy;
  final String uploaderName;

  UploadMaterial({
    required this.batchId,
    required this.title,
    this.description,
    required this.file,
    required this.fileName,
    required this.uploadedBy,
    required this.uploaderName,
  });
}

class DeleteMaterial extends MaterialEvent {
  final String materialId;
  final String uploadedBy;
  final String currentUserId;

  DeleteMaterial({
    required this.materialId,
    required this.uploadedBy,
    required this.currentUserId,
  });
}

class RefreshMaterials extends MaterialEvent {
  final String batchId;

  RefreshMaterials(this.batchId);
}