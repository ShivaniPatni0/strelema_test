import 'package:bloc_test/bloc_test.dart';
import 'package:field_dashboard/data/models/client_model.dart';
import 'package:field_dashboard/data/repositories/client_repository.dart';
import 'package:field_dashboard/logic/dashboard/dashboard_bloc.dart';
import 'package:field_dashboard/logic/dashboard/dashboard_event.dart';
import 'package:field_dashboard/logic/dashboard/dashboard_state.dart';
import 'package:flutter_test/flutter_test.dart';

const _clients = [
  Client(
    id: 'c1', name: 'A', constituency: 'X', region: 'R',
    totalVoters: 100, totalBooths: 10, outreach: 50, resolved: 5, pending: 2,
    positive: 50, neutral: 30, negative: 20,
    wards: [
      Ward(name: 'Ward 1', voters: 10, outreach: 80, resolved: 1, pending: 1),
      Ward(name: 'Ward 2', voters: 10, outreach: 40, resolved: 1, pending: 1),
    ],
  ),
  Client(
    id: 'c2', name: 'B', constituency: 'Y', region: 'R',
    totalVoters: 200, totalBooths: 20, outreach: 60, resolved: 6, pending: 3,
    positive: 40, neutral: 40, negative: 20,
    wards: [Ward(name: 'Ward 1', voters: 10, outreach: 70, resolved: 1, pending: 1)],
  ),
];

class FakeClientRepository extends ClientRepository {
  @override
  Future<List<Client>> fetchClients() async => _clients;
}

void main() {
  group('DashboardBloc', () {
    blocTest<DashboardBloc, DashboardState>(
      'emits loading then loaded when clients load',
      build: () => DashboardBloc(FakeClientRepository()),
      act: (bloc) => bloc.add(DashboardLoadRequested()),
      expect: () => [
        predicate<DashboardState>((s) => s.status == DashboardStatus.loading),
        predicate<DashboardState>(
          (s) => s.status == DashboardStatus.loaded && s.clients.length == 2,
        ),
      ],
    );

    blocTest<DashboardBloc, DashboardState>(
      'switching client selects it and resets the ward filter',
      build: () => DashboardBloc(FakeClientRepository()),
      seed: () => const DashboardState(
        status: DashboardStatus.loaded,
        clients: _clients,
        filter: WardFilter.high,
      ),
      act: (bloc) => bloc.add(const DashboardClientSelected(1)),
      expect: () => [
        isA<DashboardState>()
            .having((s) => s.selected?.name, 'selected name', 'B')
            .having((s) => s.filter, 'filter', WardFilter.all),
      ],
    );

    blocTest<DashboardBloc, DashboardState>(
      'high outreach filter keeps only wards at 60% or more',
      build: () => DashboardBloc(FakeClientRepository()),
      seed: () => const DashboardState(
        status: DashboardStatus.loaded,
        clients: _clients,
      ),
      act: (bloc) => bloc.add(const DashboardFilterChanged(WardFilter.high)),
      expect: () => [
        isA<DashboardState>().having(
          (s) => s.filteredWards.map((w) => w.name).toList(),
          'filtered wards',
          ['Ward 1'],
        ),
      ],
    );
  });
}
