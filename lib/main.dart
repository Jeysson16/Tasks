import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'app/core/app_router.dart';
import 'app/core/app_theme.dart';
import 'app/core/di.dart';
import 'app/offline/offline_service.dart';
import 'app/services/notifications_service.dart';
import 'app/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Hive.initFlutter();

  // Intento seguro de inicializar Firebase si el usuario lo configuró
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase no configurado aún: $e');
  }

  tzdata.initializeTimeZones();
  await configureDependencies();
  await SupabaseService.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );
  await di<NotificationsService>().initialize();
  await OfflineService().openBoxes();
  runApp(const SmartTasksApp());
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/features/auth/application/auth_cubit.dart';

class SmartTasksApp extends StatelessWidget {
  const SmartTasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.router;
    return BlocProvider(
      create: (context) => AppRouter.authCubit,
      child: MaterialApp.router(
        title: 'Smart Tasks',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es'), // Español
          Locale('en'), // Inglés (backup)
        ],
      ),
    );
  }
}
