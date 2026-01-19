part of 'notification_model.dart';

class NotificationModelAdapter extends TypeAdapter<NotificationModel> {
  @override
  final int typeId = 2;

  @override
  NotificationModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return NotificationModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      activityId: fields[2] as String?,
      type: fields[3] as String,
      title: fields[4] as String,
      body: fields[5] as String,
      scheduledAt: fields[6] as DateTime?,
      sentAt: fields[7] as DateTime?,
      readAt: fields[8] as DateTime?,
      source: fields[9] as String,
      priority: fields[10] as int,
      actionRequired: fields[11] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.activityId)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.body)
      ..writeByte(6)
      ..write(obj.scheduledAt)
      ..writeByte(7)
      ..write(obj.sentAt)
      ..writeByte(8)
      ..write(obj.readAt)
      ..writeByte(9)
      ..write(obj.source)
      ..writeByte(10)
      ..write(obj.priority)
      ..writeByte(11)
      ..write(obj.actionRequired);
  }
}
