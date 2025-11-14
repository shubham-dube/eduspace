import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/batch_model.dart';
import '../../domain/models/home_stats.dart';
import '../../domain/repositories/batch_repository.dart';
import '../../domain/repositories/home_repository.dart';
part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _homeRepository;
  final BatchRepository _batchRepository;

  StreamSubscription<List<Batch>>? _batchesSubscription;

  HomeBloc({
    required HomeRepository homeRepository,
    required BatchRepository batchRepository,
  })  : _homeRepository = homeRepository,
        _batchRepository = batchRepository,
        super(HomeInitial()) {

    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshHomeData>(_onRefreshHomeData);
    on<LoadBatches>(_onLoadBatches);
  }

  Future<void> _onLoadHomeData(
      LoadHomeData event,
      Emitter<HomeState> emit,
      ) async {
    emit(HomeLoading());

    try {
      // Get stats
      final stats = event.isTeacher
          ? await _homeRepository.getTeacherStats(event.userId)
          : await _homeRepository.getStudentStats(event.userId);

      // Start listening to batches
      _batchesSubscription?.cancel();

      final batchesStream = event.isTeacher
          ? _batchRepository.getTeacherBatches(event.userId)
          : _batchRepository.getStudentBatches(event.userId);

      _batchesSubscription = batchesStream.listen((batches) {
        if (!isClosed) {
          emit(HomeLoaded(stats: stats, batches: batches));
        }
      });

      // Emit initial state with empty batches (stream will update it)
      emit(HomeLoaded(stats: stats, batches: []));
    } catch (e) {
      emit(HomeError('Failed to load home data: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshHomeData(
      RefreshHomeData event,
      Emitter<HomeState> emit,
      ) async {
    // Keep current state while refreshing
    if (state is! HomeLoaded) return;

    final currentState = state as HomeLoaded;

    try {
      // Re-fetch stats based on last loaded state
      // This is a simplified refresh - in real app you'd store userId and role
      emit(HomeLoaded(
        stats: currentState.stats,
        batches: currentState.batches,
      ));
    } catch (e) {
      emit(HomeError('Failed to refresh: ${e.toString()}'));
    }
  }

  Future<void> _onLoadBatches(
      LoadBatches event,
      Emitter<HomeState> emit,
      ) async {
    try {
      _batchesSubscription?.cancel();

      final batchesStream = event.isTeacher
          ? _batchRepository.getTeacherBatches(event.userId)
          : _batchRepository.getStudentBatches(event.userId);

      _batchesSubscription = batchesStream.listen((batches) {
        if (!isClosed && state is HomeLoaded) {
          final currentState = state as HomeLoaded;
          emit(HomeLoaded(stats: currentState.stats, batches: batches));
        }
      });
    } catch (e) {
      emit(HomeError('Failed to load batches: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() {
    _batchesSubscription?.cancel();
    return super.close();
  }
}