import 'package:hive/hive.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 2)
class NotificationModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  String? activityId;
  @HiveField(3)
  String type;
  @HiveField(4)
  String title;
  @HiveField(5)
  String body;
  @HiveField(6)
  DateTime? scheduledAt;
  @HiveField(7)
  DateTime? sentAt;
  @HiveField(8)
  DateTime? readAt;
  @HiveField(9)
  String source;
  @HiveField(10)
  int priority;
  @HiveField(11)
  bool actionRequired;

  NotificationModel({
    required this.id,
    required this.userId,
    this.activityId,
    required this.type,
    required this.title,
    required this.body,
    this.scheduledAt,
    this.sentAt,
    this.readAt,
    required this.source,
    required this.priority,
    required this.actionRequired,
  });
}
