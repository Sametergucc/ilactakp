import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'mood_entry_model.g.dart';

@HiveType(typeId: AppConstants.moodEntryTypeId)
class MoodEntryModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late int rating;

  @HiveField(2)
  late DateTime timestamp;

  @HiveField(3)
  String? note;

  MoodEntryModel({
    required this.id,
    required this.rating,
    required this.timestamp,
    this.note,
  });
}
