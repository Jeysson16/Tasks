import 'package:hive/hive.dart';

part 'event.g.dart';

@HiveType(typeId: 10)
class OfflineEvent extends HiveObject {
  @HiveField(0)
  String type;
  @HiveField(1)
  Map<String, dynamic> payload;
  @HiveField(2)
  DateTime createdAt;

  OfflineEvent(
      {required this.type, required this.payload, required this.createdAt});
}
