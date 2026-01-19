import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/di.dart';
import '../services/supabase_service.dart';
import 'event.dart';
import '../features/activities/data/activity_model.dart';
import '../features/notifications/data/notification_model.dart';

class OfflineService {
  static const activitiesBoxName = 'activities';
  static const notificationsBoxName = 'notifications';
  static const eventQueueBoxName = 'event_queue';

  Future<void> openBoxes() async {
    Hive.registerAdapter(ActivityModelAdapter());
    Hive.registerAdapter(NotificationModelAdapter());
    Hive.registerAdapter(OfflineEventAdapter());
    await Hive.openBox<ActivityModel>(activitiesBoxName);
    await Hive.openBox<NotificationModel>(notificationsBoxName);
    await Hive.openBox<OfflineEvent>(eventQueueBoxName);
  }

  Future<void> enqueue(String type, Map<String, dynamic> payload) async {
    final box = Hive.box<OfflineEvent>(eventQueueBoxName);
    await box.add(
        OfflineEvent(type: type, payload: payload, createdAt: DateTime.now()));
  }

  Future<void> sync() async {
    final client = di<SupabaseService>().client;
    final box = Hive.box<OfflineEvent>(eventQueueBoxName);
    for (final event in box.values.toList()) {
      try {
        await _applyEvent(client, event);
        await event.delete();
      } catch (_) {}
    }
  }

  Future<void> _applyEvent(SupabaseClient client, OfflineEvent event) async {
    if (event.type == 'create_activity') {
      await client.from('activities').insert(event.payload);
    } else if (event.type == 'update_activity') {
      await client
          .from('activities')
          .update(event.payload)
          .eq('id', event.payload['id']);
    } else if (event.type == 'mark_notification_read') {
      await client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()}).eq(
              'id', event.payload['id']);
    }
  }
}
