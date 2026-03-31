import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'sleep_entry_model.g.dart';

@HiveType(typeId: AppConstants.sleepEntryTypeId)
class SleepEntryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime sleepStart;

  @HiveField(2)
  late DateTime wakeTime;

  @HiveField(3)
  late int qualityRating;

  @HiveField(4)
  String? notes;

  SleepEntryModel({
    required this.id,
    required this.sleepStart,
    required this.wakeTime,
    required this.qualityRating,
    this.notes,
  });

  double get durationHours =>
      wakeTime.difference(sleepStart).inMinutes / 60.0;
}
