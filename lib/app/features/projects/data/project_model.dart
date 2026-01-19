import 'package:hive/hive.dart';

part 'project_model.g.dart';

@HiveType(typeId: 3)
class ProjectModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String userId;
  @HiveField(2)
  String title;
  @HiveField(3)
  String? description;
  @HiveField(4)
  int colorStart;
  @HiveField(5)
  int colorEnd;
  @HiveField(6)
  int? iconCodepoint;

  ProjectModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.colorStart,
    required this.colorEnd,
    this.iconCodepoint,
  });
}
