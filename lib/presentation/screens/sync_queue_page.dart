import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/grievance_model.dart';
import '../../logic/sync/sync_bloc.dart';

class SyncQueuePage extends StatelessWidget {
  const SyncQueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SyncBloc, SyncState>(
      listenWhen: (_, curr) => curr.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(state.message!)));
      },
      builder: (context, state) {
        final hasFailedRetry = state.pendingCount > 0;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Sync Queue'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  state.isOnline ? Icons.wifi : Icons.wifi_off,
                  color: state.isOnline ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (!state.isOnline)
                Container(
                  width: double.infinity,
                  color: Colors.red.shade100,
                  padding: const EdgeInsets.all(8),
                  child: const Text('You are offline. Entries are safe on this device.',
                      textAlign: TextAlign.center),
                ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(child: Text('${state.pendingCount} pending of ${state.items.length} total')),
                    FilledButton.icon(
                      onPressed: state.isSyncing || state.pendingCount == 0
                          ? null
                          : () => context.read<SyncBloc>().add(SyncNowPressed()),
                      icon: state.isSyncing
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.sync),
                      label: Text(state.isSyncing
                          ? 'Syncing...'
                          : hasFailedRetry
                              ? 'Sync Now / Retry'
                              : 'Sync Now'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.items.isEmpty
                    ? const Center(child: Text('No grievances saved yet'))
                    : ListView.builder(
                        itemCount: state.items.length,
                        itemBuilder: (_, i) => _GrievanceTile(item: state.items[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GrievanceTile extends StatelessWidget {
  final Grievance item;
  const _GrievanceTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.synced ? Colors.green : Colors.orange;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        title: Text('${item.citizenName} - ${item.category}'),
        subtitle: Text('${item.clientName} | ${item.ward}\n'
            '${item.createdAt.toString().substring(0, 16)}'),
        isThreeLine: true,
        trailing: Chip(
          label: Text(item.synced ? 'Synced' : 'Pending Sync',
              style: TextStyle(color: color, fontSize: 12)),
          side: BorderSide(color: color),
          backgroundColor: color.withOpacity(0.1),
        ),
      ),
    );
  }
}
