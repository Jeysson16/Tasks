import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:smart_tasks/app/features/activities/data/activity_model.dart';

void main() {
  test('ActivityModel Hive adapter read/write', () async {
    final dir = Directory.systemTemp.createTempSync();
    Hive
      ..init(dir.path)
      ..registerAdapter(ActivityModelAdapter());
    final box = await Hive.openBox<ActivityModel>('activities_test');
    final model = ActivityModel(
      id: 'a1',
      userId: 'u1',
      title: 'Tarea',
      priority: 1,
      startAt: DateTime.now(),
      endAt: DateTime.now().add(const Duration(hours: 1)),
      status: 'scheduled',
    );
    await box.put('a1', model);
    final read = box.get('a1');
    expect(read?.title, 'Tarea');
    await box.close();
    dir.deleteSync(recursive: true);
  });
}
