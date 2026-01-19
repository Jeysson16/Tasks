part of 'event.dart';

class OfflineEventAdapter extends TypeAdapter<OfflineEvent> {
  @override
  final int typeId = 10;

  @override
  OfflineEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return OfflineEvent(
      type: fields[0] as String,
      payload: Map<String, dynamic>.from(fields[1] as Map),
      createdAt: fields[2] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, OfflineEvent obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.payload)
      ..writeByte(2)
      ..write(obj.createdAt);
  }
}
