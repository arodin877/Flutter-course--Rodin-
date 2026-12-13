import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/machines_bloc.dart';
import 'bloc/machines_event.dart';
import 'data/machines_repository.dart';
import 'firebase_options.dart';
import 'ui/screens/workshop_map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (e) {
    if (e.code != 'duplicate-app') rethrow;
  }
  runApp(const CncMonitoringApp());
}

class CncMonitoringApp extends StatelessWidget {
  const CncMonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => MachinesRepository(),
      child: BlocProvider(
        create: (context) =>
            MachinesBloc(context.read<MachinesRepository>())..add(LoadMachines()),
        child: MaterialApp(
          title: 'АксиОМА Контрол · Мониторинг',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: const Color(0xFFEEF2F5),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0066B3),
              secondary: Color(0xFF1B365D),
              surface: Color(0xFFFFFFFF),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFFFFFFF),
              foregroundColor: Color(0xFF1B365D),
              elevation: 0,
            ),
          ),
          home: const WorkshopMapScreen(),
        ),
      ),
    );
  }
}