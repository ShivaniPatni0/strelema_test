import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils.dart';
import '../../data/models/client_model.dart';
import '../../logic/dashboard/dashboard_bloc.dart';
import '../../logic/dashboard/dashboard_event.dart';
import '../../logic/dashboard/dashboard_state.dart';
import '../widgets/kpi_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Constituency Dashboard')),
      body: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          switch (state.status) {
            case DashboardStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case DashboardStatus.error:
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.error ?? 'Something went wrong'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => context.read<DashboardBloc>().add(DashboardLoadRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            case DashboardStatus.loaded:
              return _DashboardBody(state: state);
          }
        },
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  final DashboardState state;
  const _DashboardBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final client = state.selected!;
    final cubit = context.read<DashboardBloc>();
    final wards = state.filteredWards;

    return Column(
      children: [
        // client switcher
        SizedBox(
          height: 56,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: state.clients.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(state.clients[i].name),
                selected: i == state.selectedIndex,
                onSelected: (_) => cubit.add(DashboardClientSelected(i)),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _ProfileCard(client: client),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: KpiCard(
                      title: 'Voter Outreach',
                      value: '${client.outreach}%',
                      icon: Icons.groups,
                      color: Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: KpiCard(
                      title: 'Resolved',
                      value: formatNumber(client.resolved),
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ),
                  Expanded(
                    child: KpiCard(
                      title: 'Pending',
                      value: formatNumber(client.pending),
                      icon: Icons.pending_actions,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              _SentimentCard(client: client),
              const SizedBox(height: 12),
              Text('Ward Summary', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in WardFilter.values)
                    ChoiceChip(
                      label: Text(switch (f) {
                        WardFilter.all => 'All',
                        WardFilter.high => 'High outreach (60%+)',
                        WardFilter.low => 'Low outreach',
                      }),
                      selected: state.filter == f,
                      onSelected: (_) => cubit.add(DashboardFilterChanged(f)),
                    ),
                ],
              ),
              if (wards.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No wards match this filter')),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: wards.length,
                  itemBuilder: (_, i) => _WardTile(ward: wards[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final Client client;
  const _ProfileCard({required this.client});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(client.name[0])),
        title: Text(client.name),
        subtitle: Text(
          '${client.constituency} (${client.region})\n'
          'Voters: ${formatNumber(client.totalVoters)}  |  Booths: ${client.totalBooths}',
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _SentimentCard extends StatelessWidget {
  final Client client;
  const _SentimentCard({required this.client});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sentiment Breakdown', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    Expanded(flex: client.positive, child: Container(color: Colors.green)),
                    Expanded(flex: client.neutral, child: Container(color: Colors.grey)),
                    Expanded(flex: client.negative, child: Container(color: Colors.red)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Positive ${client.positive}%'),
                Text('Neutral ${client.neutral}%'),
                Text('Negative ${client.negative}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WardTile extends StatelessWidget {
  final Ward ward;
  const _WardTile({required this.ward});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(ward.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Voters: ${formatNumber(ward.voters)}  |  '
                'Resolved: ${ward.resolved}  |  Pending: ${ward.pending}'),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: ward.outreach / 100),
          ],
        ),
        trailing: Text('${ward.outreach}%'),
      ),
    );
  }
}
