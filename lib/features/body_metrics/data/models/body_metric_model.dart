import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'body_metric_model.g.dart';

@HiveType(typeId: AppConstants.bodyMetricTypeId)
class BodyMetricModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime date;

  @HiveField(2)
  double? weight;

  @HiveField(3)
  double? height;

  @HiveField(4)
  double? bodyFat;

  @HiveField(5)
  double? waist;

  @HiveField(6)
  double? chest;

  @HiveField(7)
  double? arm;

  @HiveField(8)
  String? notes;

  BodyMetricModel({
    required this.id,
    required this.date,
    this.weight,
    this.height,
    this.bodyFat,
    this.waist,
    this.chest,
    this.arm,
    this.notes,
  });

  double? get bmi {
    if (weight == null || height == null || height! <= 0) return null;
    final h = height! / 100;
    return weight! / (h * h);
  }
}
