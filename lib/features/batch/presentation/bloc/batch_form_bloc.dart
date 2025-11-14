
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../home/domain/models/batch_model.dart';
import '../../../home/domain/repositories/batch_repository.dart';
part 'batch_form_event.dart';
part 'batch_form_state.dart';

class BatchFormBloc extends Bloc<BatchFormEvent, BatchFormState> {
  final BatchRepository batchRepository;

  BatchFormBloc({required this.batchRepository}) : super(BatchFormInitial()) {
    on<CreateBatchSubmitted>(_onCreateBatch);
    on<JoinBatchSubmitted>(_onJoinBatch);
    on<LoadBatchDetails>(_onLoadBatchDetails);
    on<LeaveBatchRequested>(_onLeaveBatch);
    on<DeleteBatchRequested>(_onDeleteBatch);
    on<ResetBatchForm>(_onResetForm);
  }

  Future<void> _onCreateBatch(
      CreateBatchSubmitted event,
      Emitter<BatchFormState> emit,
      ) async {
    emit(BatchFormLoading());
    try {
      final batch = await batchRepository.createBatch(
        name: event.batchName,
        createdBy: event.creatorId,
      );
      emit(BatchCreatedSuccess(batch));
    } catch (e) {
      emit(BatchFormError('Failed to create batch: ${e.toString()}'));
    }
  }

  Future<void> _onJoinBatch(
      JoinBatchSubmitted event,
      Emitter<BatchFormState> emit,
      ) async {
    emit(BatchFormLoading());
    try {
      await batchRepository.joinBatch(
        code: event.batchCode,
        studentUid: event.studentId,
      );

      // Load batch details after joining
      final batch = await batchRepository.getBatchByCode(event.batchCode);
      if (batch != null) {
        emit(BatchJoinedSuccess(batch));
      } else {
        emit(BatchFormError('Failed to load batch details'));
      }
    } catch (e) {
      emit(BatchFormError('Failed to join batch: ${e.toString()}'));
    }
  }

  Future<void> _onLoadBatchDetails(
      LoadBatchDetails event,
      Emitter<BatchFormState> emit,
      ) async {
    emit(BatchFormLoading());
    try {
      final batch = await batchRepository.getBatchById(event.batchId);
      if (batch != null) {
        emit(BatchDetailsLoaded(batch));
      } else {
        emit(BatchFormError('Batch not found'));
      }
    } catch (e) {
      emit(BatchFormError('Failed to load batch: ${e.toString()}'));
    }
  }

  Future<void> _onLeaveBatch(
      LeaveBatchRequested event,
      Emitter<BatchFormState> emit,
      ) async {
    emit(BatchFormLoading());
    try {
      await batchRepository.leaveBatch(
        batchId: event.batchId,
        studentUid: event.studentId,
      );
      emit(BatchLeftSuccess());
    } catch (e) {
      emit(BatchFormError('Failed to leave batch: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteBatch(
      DeleteBatchRequested event,
      Emitter<BatchFormState> emit,
      ) async {
    emit(BatchFormLoading());
    try {
      await batchRepository.deleteBatch(
        batchId: event.batchId,
        teacherUid: event.creatorId,
      );
      emit(BatchDeletedSuccess());
    } catch (e) {
      emit(BatchFormError('Failed to delete batch: ${e.toString()}'));
    }
  }

  void _onResetForm(
      ResetBatchForm event,
      Emitter<BatchFormState> emit,
      ) {
    emit(BatchFormInitial());
  }
}