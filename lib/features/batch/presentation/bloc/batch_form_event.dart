part of 'batch_form_bloc.dart';

abstract class BatchFormEvent {}

class CreateBatchSubmitted extends BatchFormEvent {
  final String batchName;
  final String creatorId;

  CreateBatchSubmitted({
    required this.batchName,
    required this.creatorId,
  });
}

class JoinBatchSubmitted extends BatchFormEvent {
  final String batchCode;
  final String studentId;

  JoinBatchSubmitted({
    required this.batchCode,
    required this.studentId,
  });
}

class LoadBatchDetails extends BatchFormEvent {
  final String batchId;

  LoadBatchDetails(this.batchId);
}

class LeaveBatchRequested extends BatchFormEvent {
  final String batchId;
  final String studentId;

  LeaveBatchRequested({
    required this.batchId,
    required this.studentId,
  });
}

class DeleteBatchRequested extends BatchFormEvent {
  final String batchId;
  final String creatorId;

  DeleteBatchRequested({
    required this.batchId,
    required this.creatorId,
  });
}

class ResetBatchForm extends BatchFormEvent {}