import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants.dart';
import 'data/repositories/client_repository.dart';
import 'data/repositories/grievance_repository.dart';
import 'data/services/api_service.dart';
import 'logic/dashboard/dashboard_bloc.dart';
import 'logic/dashboard/dashboard_event.dart';
import 'logic/sync/sync_bloc.dart';
import 'presentation/screens/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox(AppConstants.grievanceBox);
  runApp(MyApp(
    clientRepository: ClientRepository(),
    grievanceRepository: GrievanceRepository(box, ApiService()),
  ));
}

class MyApp extends StatelessWidget {
  final ClientRepository clientRepository;
  final GrievanceRepository grievanceRepository;

  const MyApp({
    super.key,
    required this.clientRepository,
    required this.grievanceRepository,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: grievanceRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => DashboardBloc(clientRepository)..add(DashboardLoadRequested()),
          ),
          BlocProvider(
            create: (_) => SyncBloc(grievanceRepository)..add(SyncStarted()),
          ),
        ],
        child: MaterialApp(
          title: 'Constituency Dashboard',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF1B3A6B),
          ),
          home: const HomePage(),
        ),
      ),
    );
  }
}
