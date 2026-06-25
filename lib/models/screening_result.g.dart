// GENERATED CODE - DO NOT MODIFY BY HAND
// (manually written to avoid build_runner dependency)

part of 'screening_result.dart';

class ScreeningResultAdapter extends TypeAdapter<ScreeningResult> {
  @override
  final int typeId = 0;

  @override
  ScreeningResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return ScreeningResult(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      label: fields[2] as String,
      confidence: fields[3] as double,
      imagePath: fields[4] as String,
      probAnemia: fields[5] as double,
      identity: fields[6] as String?,
      age: fields[7] as int?,
      sex: fields[8] as String?,
      pregnancyStatus: fields[9] as String?,
      validationMode: fields[10] as bool? ?? false,
      hbValue: fields[11] as double?,
      hbDate: fields[12] as DateTime?,
      referenceLabel: fields[13] as String?,
      captureNotes: fields[14] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ScreeningResult obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.label)
      ..writeByte(3)
      ..write(obj.confidence)
      ..writeByte(4)
      ..write(obj.imagePath)
      ..writeByte(5)
      ..write(obj.probAnemia)
      ..writeByte(6)
      ..write(obj.identity)
      ..writeByte(7)
      ..write(obj.age)
      ..writeByte(8)
      ..write(obj.sex)
      ..writeByte(9)
      ..write(obj.pregnancyStatus)
      ..writeByte(10)
      ..write(obj.validationMode)
      ..writeByte(11)
      ..write(obj.hbValue)
      ..writeByte(12)
      ..write(obj.hbDate)
      ..writeByte(13)
      ..write(obj.referenceLabel)
      ..writeByte(14)
      ..write(obj.captureNotes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScreeningResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
