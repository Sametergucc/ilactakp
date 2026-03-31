import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'water_entry_model.g.dart';

@HiveType(typeId: AppConstants.waterEntryTypeId)
class WaterEntryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late int amountMl;

  @HiveField(2)
  late DateTime timestamp;

  @HiveField(3)
  String? label;

  WaterEntryModel({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    this.label,
  });
}
