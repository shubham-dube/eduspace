// lib/features/materials/domain/models/material_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class Material {
  final String id;
  final String batchId;
  final String title;
  final String? description;
  final String fileName;
  final String fileUrl;
  final String fileType;
  final int fileSize;
  final String uploadedBy;
  final String uploaderName;
  final DateTime uploadedAt;

  Material({
    required this.id,
    required this.batchId,
    required this.title,
    this.description,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    required this.uploadedBy,
    required this.uploaderName,
    required this.uploadedAt,
  });

  factory Material.fromJson(Map<String, dynamic> json) {
    return Material(
      id: json['id'] ?? '',
      batchId: json['batchId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      fileName: json['fileName'] ?? '',
      fileUrl: json['fileUrl'] ?? '',
      fileType: json['fileType'] ?? '',
      fileSize: json['fileSize'] ?? 0,
      uploadedBy: json['uploadedBy'] ?? '',
      uploaderName: json['uploaderName'] ?? '',
      uploadedAt: (json['uploadedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'title': title,
      'description': description,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'fileType': fileType,
      'fileSize': fileSize,
      'uploadedBy': uploadedBy,
      'uploaderName': uploaderName,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }

  Material copyWith({
    String? id,
    String? batchId,
    String? title,
    String? description,
    String? fileName,
    String? fileUrl,
    String? fileType,
    int? fileSize,
    String? uploadedBy,
    String? uploaderName,
    DateTime? uploadedAt,
  }) {
    return Material(
      id: id ?? this.id,
      batchId: batchId ?? this.batchId,
      title: title ?? this.title,
      description: description ?? this.description,
      fileName: fileName ?? this.fileName,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploaderName: uploaderName ?? this.uploaderName,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}