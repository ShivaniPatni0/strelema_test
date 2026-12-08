import 'package:equatable/equatable.dart';
import '../../data/models/client_model.dart';

enum DashboardStatus { loading, loaded, error }

enum WardFilter { all, high, low }

class DashboardState extends Equatable {
  final DashboardStatus status;
  final List<Client> clients;
  final int selectedIndex;
  final WardFilter filter;
  final String? error;

  const DashboardState({
    this.status = DashboardStatus.loading,
    this.clients = const [],
    this.selectedIndex = 0,
    this.filter = WardFilter.all,
    this.error,
  });

  Client? get selected => clients.isEmpty ? null : clients[selectedIndex];

  /// High = outreach >= 60%, Low = below 60%.
  List<Ward> get filteredWards {
    final wards = selected?.wards ?? [];
    switch (filter) {
      case WardFilter.all:
        return wards;
      case WardFilter.high:
        return wards.where((w) => w.outreach >= 60).toList();
      case WardFilter.low:
        return wards.where((w) => w.outreach < 60).toList();
    }
  }

  DashboardState copyWith({
    DashboardStatus? status,
    List<Client>? clients,
    int? selectedIndex,
    WardFilter? filter,
    String? error,
  }) =>
      DashboardState(
        status: status ?? this.status,
        clients: clients ?? this.clients,
        selectedIndex: selectedIndex ?? this.selectedIndex,
        filter: filter ?? this.filter,
        error: error,
      );

  @override
  List<Object?> get props => [status, clients, selectedIndex, filter, error];
}
