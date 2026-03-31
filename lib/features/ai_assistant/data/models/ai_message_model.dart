import 'package:hive/hive.dart';
import '../../../../core/constants/app_constants.dart';

part 'ai_message_model.g.dart';

@HiveType(typeId: AppConstants.aiMessageTypeId)
class AiMessageModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String content;

  @HiveField(2)
  late bool isUser;

  @HiveField(3)
  late DateTime timestamp;

  @HiveField(4)
  bool? isError;

  AiMessageModel({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.isError,
  });
}
