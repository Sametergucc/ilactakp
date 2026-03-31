import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'health_metric_model.g.dart';

@HiveType(typeId: AppConstants.bloodPressureTypeId)
class BloodPressureModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late int systolic;

  @HiveField(2)
  late int diastolic;

  @HiveField(3)
  late DateTime timestamp;

  @HiveField(4)
  String? notes;

  BloodPressureModel({
    required this.id,
    required this.systolic,
    required this.diastolic,
    required this.timestamp,
    this.notes,
  });
}

@HiveType(typeId: AppConstants.heartRateTypeId)
class HeartRateModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late int bpm;

  @HiveField(2)
  late DateTime timestamp;

  @HiveField(3)
  String? activity;

  HeartRateModel({
    required this.id,
    required this.bpm,
    required this.timestamp,
    this.activity,
  });
}

@HiveType(typeId: AppConstants.bloodSugarTypeId)
class BloodSugarModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double value;

  @HiveField(2)
  late DateTime timestamp;

  @HiveField(3)
  late bool isFasting;

  @HiveField(4)
  String? notes;

  BloodSugarModel({
    required this.id,
    required this.value,
    required this.timestamp,
    required this.isFasting,
    this.notes,
  });
}
