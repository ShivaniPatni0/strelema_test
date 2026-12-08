import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/client_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final ClientRepository _clientRepository;

  DashboardBloc(this._clientRepository) : super(const DashboardState()) {
    on<DashboardLoadRequested>(_onLoadRequested);
    on<DashboardClientSelected>(_onClientSelected);
    on<DashboardFilterChanged>(_onFilterChanged);
  }

  Future<void> _onLoadRequested(
    DashboardLoadRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading));
    try {
      final clients = await _clientRepository.fetchClients();
      emit(state.copyWith(status: DashboardStatus.loaded, clients: clients));
    } catch (_) {
      emit(state.copyWith(
        status: DashboardStatus.error,
        error: 'Could not load data',
      ));
    }
  }

  void _onClientSelected(
    DashboardClientSelected event,
    Emitter<DashboardState> emit,
  ) {
    // Switching client resets the ward filter for the new client.
    emit(state.copyWith(selectedIndex: event.index, filter: WardFilter.all));
  }

  void _onFilterChanged(
    DashboardFilterChanged event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(filter: event.filter));
  }
}
