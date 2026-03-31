import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'medication_model.g.dart';

@HiveType(typeId: AppConstants.medicationTypeId)
class MedicationModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String dose;

  @HiveField(3)
  late String unit;

  @HiveField(4)
  late String frequency;

  @HiveField(5)
  late List<String> times;

  @HiveField(6)
  late DateTime startDate;

  @HiveField(7)
  DateTime? endDate;

  @HiveField(8)
  int? totalPills;

  @HiveField(9)
  int? remainingPills;

  @HiveField(10)
  int? refillReminderDays;

  @HiveField(11)
  String? notes;

  @HiveField(12)
  late bool isActive;

  @HiveField(13)
  late DateTime createdAt;

  @HiveField(14)
  List<int>? weekDays;

  MedicationModel({
    required this.id,
    required this.name,
    required this.dose,
    required this.unit,
    required this.frequency,
    required this.times,
    required this.startDate,
    this.endDate,
    this.totalPills,
    this.remainingPills,
    this.refillReminderDays,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    this.weekDays,
  });
}

@HiveType(typeId: AppConstants.medicationLogTypeId)
class MedicationLogModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String medicationId;

  @HiveField(2)
  late DateTime scheduledTime;

  @HiveField(3)
  DateTime? takenTime;

  @HiveField(4)
  late String status;

  @HiveField(5)
  String? note;

  MedicationLogModel({
    required this.id,
    required this.medicationId,
    required this.scheduledTime,
    this.takenTime,
    required this.status,
    this.note,
  });
}

enum MedicationStatus { taken, skipped, missed, pending }
enum MedicationFrequency { daily, weekly, custom }
