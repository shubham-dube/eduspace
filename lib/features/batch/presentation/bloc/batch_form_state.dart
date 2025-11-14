part of 'batch_form_bloc.dart';

abstract class BatchFormState {}

class BatchFormInitial extends BatchFormState {}

class BatchFormLoading extends BatchFormState {}

class BatchCreatedSuccess extends BatchFormState {
  final Batch batch;

  BatchCreatedSuccess(this.batch);
}

class BatchJoinedSuccess extends BatchFormState {
  final Batch batch;

  BatchJoinedSuccess(this.batch);
}

class BatchDetailsLoaded extends BatchFormState {
  final Batch batch;

  BatchDetailsLoaded(this.batch);
}

class BatchLeftSuccess extends BatchFormState {}

class BatchDeletedSuccess extends BatchFormState {}

class BatchFormError extends BatchFormState {
  final String message;

  BatchFormError(this.message);
}