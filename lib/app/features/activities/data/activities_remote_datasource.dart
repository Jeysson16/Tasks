import 'package:supabase_flutter/supabase_flutter.dart';

class ActivitiesRemoteDatasource {
  Stream<List<Map<String, dynamic>>> streamUserActivities(String userId) {
    return Supabase.instance.client
        .from('activities')
        .stream(primaryKey: ['id']).eq('user_id', userId);
  }
}
