part of 'home_bloc.dart';

abstract class HomeEvent {}

// Load home data
class LoadHomeData extends HomeEvent {
  final String userId;
  final bool isTeacher;

  LoadHomeData({
    required this.userId,
    required this.isTeacher,
  });
}

// Refresh home data
class RefreshHomeData extends HomeEvent {}

// Load batches
class LoadBatches extends HomeEvent {
  final String userId;
  final bool isTeacher;

  LoadBatches({
    required this.userId,
    required this.isTeacher,
  });
}