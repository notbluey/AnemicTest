class ScreeningSubjectData {
  const ScreeningSubjectData({
    this.identity,
    required this.age,
    required this.sex,
    required this.pregnancyStatus,
    this.validationMode = false,
    this.hbValue,
    this.hbDate,
    this.referenceLabel,
    this.captureNotes,
  });

  final String? identity;
  final int age;
  final String sex;
  final String pregnancyStatus;
  final bool validationMode;
  final double? hbValue;
  final DateTime? hbDate;
  final String? referenceLabel;
  final String? captureNotes;

  String get displayIdentity {
    final value = identity?.trim();
    return value == null || value.isEmpty ? 'Tanpa identitas' : value;
  }
}
