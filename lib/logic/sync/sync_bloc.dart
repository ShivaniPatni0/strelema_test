import 'dart:async';
import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/grievance_model.dart';
import '../../data/repositories/grievance_repository.dart';

// ---------- events ----------
abstract class SyncEvent {}

class SyncStarted extends SyncEvent {}

class SyncRefreshed extends SyncEvent {}

class SyncNowPressed extends SyncEvent {}

class _ConnectivityChanged extends SyncEvent {
  final bool online;
  _ConnectivityChanged(this.online);
}

// ---------- state ----------
class SyncState {
  final List<Grievance> items;
  final bool isOnline;
  final bool isSyncing;
  final String? message; // one-shot message (shown as snackbar)

  const SyncState({
    this.items = const [],
    this.isOnline = true,
    this.isSyncing = false,
    this.message,
  });

  int get pendingCount => items.where((g) => !g.synced).length;

  SyncState copyWith({
    List<Grievance>? items,
    bool? isOnline,
    bool? isSyncing,
    String? message,
  }) =>
      SyncState(
        items: items ?? this.items,
        isOnline: isOnline ?? this.isOnline,
        isSyncing: isSyncing ?? this.isSyncing,
        message: message,
      );
}

// ---------- bloc ----------
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final GrievanceRepository _repo;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  SyncBloc(this._repo, {Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity(),
        super(const SyncState()) {
    on<SyncStarted>(_onStarted);
    on<SyncRefreshed>((e, emit) => emit(state.copyWith(items: _repo.getAll())));
    on<SyncNowPressed>(_onSyncNow);
    on<_ConnectivityChanged>(
        (e, emit) => emit(state.copyWith(isOnline: e.online)));
  }

  static bool _isOnline(List<ConnectivityResult> r) =>
      r.any((x) => x != ConnectivityResult.none);

  Future<void> _onStarted(SyncStarted e, Emitter<SyncState> emit) async {
    final result = await _connectivity.checkConnectivity();
    emit(state.copyWith(items: _repo.getAll(), isOnline: _isOnline(result)));
    _sub = _connectivity.onConnectivityChanged
        .listen((r) => add(_ConnectivityChanged(_isOnline(r))));
  }

  Future<void> _onSyncNow(
    SyncNowPressed e,
    Emitter<SyncState> emit,
  ) async {
    if (state.isSyncing) return;

    if (!state.isOnline) {
      emit(state.copyWith(
        message: 'No internet connection. Try again when online.',
      ));
      return;
    }

    emit(state.copyWith(isSyncing: true));

    var ok = 0;
    var failed = 0;

    try {
      final pending = _repo.getPending();

      if (pending.isEmpty) {
        emit(state.copyWith(
          isSyncing: false,
          message: 'Nothing to sync',
        ));
        return;
      }

      for (final grievance in pending) {
        try {
          await _repo.syncOne(grievance);
          ok++;

          print(
            'SYNC SUCCESS: ${grievance.citizenName}',
          );
        } catch (error) {
          failed++;

          print('SYNC FAILED: $error');
        }
      }

      emit(state.copyWith(
        items: _repo.getAll(),
        isSyncing: false,
        message: failed == 0
            ? 'Synced $ok item(s) successfully'
            : 'Synced $ok, $failed failed. Tap Retry.',
      ));
    } catch (error) {
      print('SYNC ERROR: $error');

      emit(state.copyWith(
        items: _repo.getAll(),
        isSyncing: false,
        message: 'Sync failed. Please try again.',
      ));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
