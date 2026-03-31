import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/hive_service.dart';
import '../models/ai_message_model.dart';
import 'package:uuid/uuid.dart';

class AiRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.claudeApiUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
  ));
  final _box = HiveService.instance
      .getBox<AiMessageModel>(AppConstants.aiChatBox);
  final _uuid = const Uuid();

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('claude_api_key');
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('claude_api_key', key);
  }

  List<AiMessageModel> getAllMessages() {
    return _box.values.toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  Future<AiMessageModel> sendMessage({
    required String userMessage,
    required String systemPrompt,
  }) async {
    final userMsg = AiMessageModel(
      id: _uuid.v4(),
      content: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );
    await _box.put(userMsg.id, userMsg);

    try {
      final apiKey = await getApiKey();
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('Claude API anahtarı bulunamadı. Lütfen profil sayfasından ayarlayın.');
      }

      final messages = getAllMessages()
          .where((m) => m.isUser)
          .take(10)
          .map((m) => {'role': 'user', 'content': m.content})
          .toList();

      final response = await _dio.post(
        '',
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
        ),
        data: {
          'model': AppConstants.claudeModel,
          'max_tokens': AppConstants.claudeMaxTokens,
          'system': systemPrompt,
          'messages': [
            ...messages,
            {'role': 'user', 'content': userMessage},
          ],
        },
      );

      final content = response.data['content'][0]['text'] as String;
      final aiMsg = AiMessageModel(
        id: _uuid.v4(),
        content: content,
        isUser: false,
        timestamp: DateTime.now(),
      );
      await _box.put(aiMsg.id, aiMsg);
      return aiMsg;
    } catch (e) {
      final errorMsg = AiMessageModel(
        id: _uuid.v4(),
        content: e is DioException
            ? 'API hatası: ${e.response?.data?['error']?['message'] ?? e.message}'
            : e.toString(),
        isUser: false,
        timestamp: DateTime.now(),
        isError: true,
      );
      await _box.put(errorMsg.id, errorMsg);
      return errorMsg;
    }
  }

  Future<void> clearHistory() async {
    await _box.clear();
  }

  Future<String> generateDailyInsight(String healthContext) async {
    try {
      final apiKey = await getApiKey();
      if (apiKey == null || apiKey.isEmpty) return '';

      final response = await _dio.post(
        '',
        options: Options(
          headers: {
            'x-api-key': apiKey,
            'anthropic-version': '2023-06-01',
            'content-type': 'application/json',
          },
        ),
        data: {
          'model': AppConstants.claudeModel,
          'max_tokens': 200,
          'messages': [
            {
              'role': 'user',
              'content':
                  'Kullanıcının sağlık verilerine göre 1-2 cümlelik kısa, motive edici bir günlük sağlık ipucu ver. Türkçe cevap ver. Veri: $healthContext',
            },
          ],
        },
      );
      return response.data['content'][0]['text'] as String;
    } catch (_) {
      return '';
    }
  }
}
