import 'package:hive/hive.dart';

part 'screening_result.g.dart';

@HiveType(typeId: 0)
class ScreeningResult extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime timestamp;

  @HiveField(2)
  late String label;

  @HiveField(3)
  late double confidence;

  @HiveField(4)
  late String imagePath;

  @HiveField(5)
  late double probAnemia;

  @HiveField(6)
  String? identity;

  @HiveField(7)
  int? age;

  @HiveField(8)
  String? sex;

  @HiveField(9)
  String? pregnancyStatus;

  @HiveField(10)
  late bool validationMode;

  @HiveField(11)
  double? hbValue;

  @HiveField(12)
  DateTime? hbDate;

  @HiveField(13)
  String? referenceLabel;

  @HiveField(14)
  String? captureNotes;

  ScreeningResult({
    required this.id,
    required this.timestamp,
    required this.label,
    required this.confidence,
    required this.imagePath,
    required this.probAnemia,
    this.identity,
    this.age,
    this.sex,
    this.pregnancyStatus,
    this.validationMode = false,
    this.hbValue,
    this.hbDate,
    this.referenceLabel,
    this.captureNotes,
  });

  /// Convenience getter for checking if the result is anemia.
  bool get isAnemia => label == 'Anemia';

  String get displayIdentity {
    final value = identity?.trim();
    return value == null || value.isEmpty ? 'Tanpa identitas' : value;
  }
}
