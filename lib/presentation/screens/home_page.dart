import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/sync/sync_bloc.dart';
import 'dashboard_page.dart';
import 'grievance_form_page.dart';
import 'sync_queue_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DashboardPage(), GrievanceFormPage(), SyncQueuePage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          const NavigationDestination(icon: Icon(Icons.edit_note), label: 'New Entry'),
          NavigationDestination(
            label: 'Sync Queue',
            icon: BlocBuilder<SyncBloc, SyncState>(
              buildWhen: (a, b) => a.pendingCount != b.pendingCount,
              builder: (_, s) => Badge(
                isLabelVisible: s.pendingCount > 0,
                label: Text('${s.pendingCount}'),
                child: const Icon(Icons.sync),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
