import 'package:hive/hive.dart';

part 'activity_model.g.dart';

@HiveType(typeId: 1)
class ActivityModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  String title;
  @HiveField(3)
  String? description;
  @HiveField(4)
  String? category;
  @HiveField(5)
  int priority;
  @HiveField(6)
  DateTime startAt;
  @HiveField(7)
  DateTime endAt;
  @HiveField(8)
  String status;
  @HiveField(9)
  String? projectId;

  ActivityModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.category,
    required this.priority,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.projectId,
  });
}
