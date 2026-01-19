import 'package:get_it/get_it.dart';
import '../services/supabase_service.dart';
import '../services/ai_service.dart';
import '../services/notifications_service.dart';

final GetIt di = GetIt.instance;

Future<void> configureDependencies() async {
  di.registerLazySingleton<SupabaseService>(() => SupabaseService());
  di.registerLazySingleton<AiService>(() => AiService());
  di.registerLazySingleton<NotificationsService>(() => NotificationsService());
}
