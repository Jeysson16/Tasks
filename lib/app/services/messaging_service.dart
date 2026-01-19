import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/di.dart';
import 'notifications_service.dart';

class MessagingService {
  FirebaseMessaging? _fm;

  FirebaseMessaging get fm {
    if (_fm != null) return _fm!;
    try {
      _fm = FirebaseMessaging.instance;
    } catch (e) {
      // Firebase not initialized
      print('Firebase Messaging not initialized: $e');
      rethrow;
    }
    return _fm!;
  }

  Future<void> requestPermission() async {
    try {
      await fm.requestPermission();
    } catch (_) {}
  }

  Future<void> registerDeviceToken() async {
    try {
      final token = await fm.getToken();
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (token != null && userId != null) {
        await Supabase.instance.client.from('user_settings').upsert(
            {'user_id': userId, 'device_push_token': token},
            onConflict: 'user_id');
      }
      FirebaseMessaging.onMessage.listen((message) {
        final title = message.notification?.title ?? 'Smart Tasks';
        final body = message.notification?.body ?? '';
        di<NotificationsService>().showImmediate(
            DateTime.now().millisecondsSinceEpoch ~/ 1000, title, body);
      });
    } catch (e) {
      print('Error registering device token: $e');
    }
  }
}
