import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/di.dart';
import '../../../services/supabase_service.dart';
import '../../../services/notifications_service.dart';
import '../../../offline/offline_service.dart';

class ActivitiesRepository {
  SupabaseClient get _client => di<SupabaseService>().client;

  Future<void> create({
    required String title,
    String? description,
    required DateTime startAt,
    required DateTime endAt,
    int priority = 2,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('No autenticado');
    }
    final payload = {
      'user_id': userId,
      'title': title,
      'description': description,
      'priority': priority,
      'start_at': startAt.toIso8601String(),
      'end_at': endAt.toIso8601String(),
      'status': 'scheduled',
    };
    try {
      await _client.from('activities').insert(payload);
      await di<NotificationsService>()
          .scheduleActivityReminders('local-$title-$startAt', title, startAt, priority);
    } catch (_) {
      await OfflineService().enqueue('create_activity', payload);
    }
  }
}

