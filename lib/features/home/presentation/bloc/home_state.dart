part of 'home_bloc.dart';

abstract class HomeState {}

// Initial state
class HomeInitial extends HomeState {}

// Loading state
class HomeLoading extends HomeState {}

// Loaded state
class HomeLoaded extends HomeState {
  final HomeStats stats;
  final List<Batch> batches;

  HomeLoaded({
    required this.stats,
    required this.batches,
  });
}

// Error state
class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}