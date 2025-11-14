// lib/features/materials/presentation/bloc/material_bloc.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/material_repository.dart';
import 'material_event.dart';
import 'material_state.dart';

class MaterialBloc extends Bloc<MaterialEvent, MaterialState> {
  final MaterialRepository materialRepository;
  StreamSubscription? _materialsSubscription;

  MaterialBloc({required this.materialRepository}) : super(MaterialInitial()) {
    on<LoadMaterials>(_onLoadMaterials);
    on<UploadMaterial>(_onUploadMaterial);
    on<DeleteMaterial>(_onDeleteMaterial);
    on<RefreshMaterials>(_onRefreshMaterials);
  }

  Future<void> _onLoadMaterials(
      LoadMaterials event,
      Emitter<MaterialState> emit,
      ) async {
    emit(MaterialLoading());
    try {
      await _materialsSubscription?.cancel();
      _materialsSubscription = materialRepository
          .getMaterialsStream(event.batchId)
          .listen((materials) {
        add(RefreshMaterials(event.batchId));
      });

      final materials = await materialRepository.getMaterials(event.batchId);
      emit(MaterialsLoaded(materials));
    } catch (e) {
      emit(MaterialError('Failed to load materials: ${e.toString()}'));
    }
  }

  Future<void> _onUploadMaterial(
      UploadMaterial event,
      Emitter<MaterialState> emit,
      ) async {
    emit(MaterialUploading(0.0));
    try {
      // Simulate upload progress
      emit(MaterialUploading(0.3));

      final material = await materialRepository.uploadMaterial(
        batchId: event.batchId,
        title: event.title,
        description: event.description,
        file: event.file,
        fileName: event.fileName,
        uploadedBy: event.uploadedBy,
        uploaderName: event.uploaderName,
      );

      emit(MaterialUploading(1.0));
      emit(MaterialUploadSuccess(material));

      // Reload materials
      add(LoadMaterials(event.batchId));
    } catch (e) {
      emit(MaterialError('Failed to upload material: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteMaterial(
      DeleteMaterial event,
      Emitter<MaterialState> emit,
      ) async {
    try {
      await materialRepository.deleteMaterial(
        materialId: event.materialId,
        uploadedBy: event.uploadedBy,
        currentUserId: event.currentUserId,
      );
      emit(MaterialDeleteSuccess());
    } catch (e) {
      emit(MaterialError('Failed to delete material: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshMaterials(
      RefreshMaterials event,
      Emitter<MaterialState> emit,
      ) async {
    try {
      final materials = await materialRepository.getMaterials(event.batchId);
      emit(MaterialsLoaded(materials));
    } catch (e) {
      emit(MaterialError('Failed to refresh materials: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() {
    _materialsSubscription?.cancel();
    return super.close();
  }
}