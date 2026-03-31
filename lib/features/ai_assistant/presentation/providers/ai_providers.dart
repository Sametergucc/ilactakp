import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/ai_message_model.dart';
import '../../data/repositories/ai_repository.dart';
import '../../../medications/data/repositories/medication_repository.dart';
import '../../../workout/data/repositories/workout_repository.dart';
import '../../../sleep/presentation/providers/sleep_providers.dart';
import '../../../mood/presentation/providers/mood_providers.dart';

final aiRepositoryProvider = Provider<AiRepository>((ref) => AiRepository());

final aiInsightProvider = FutureProvider<String>((ref) async {
  final repo = ref.read(aiRepositoryProvider);
  // Build a brief health context from stored data
  final medRepo = MedicationRepository();
  final workoutRepo = WorkoutRepository();

  final meds = medRepo.getActiveMedications().length;
  final lastWorkout = workoutRepo.getLastLog();
  final workoutInfo = lastWorkout != null
      ? 'Son antrenman: ${lastWorkout.workoutName}'
      : 'Son 7 günde antrenman yok';

  final context = 'Aktif ilaç: $meds. $workoutInfo.';
  return await repo.generateDailyInsight(context);
});

final aiChatProvider =
    StateNotifierProvider<AiChatNotifier, AsyncValue<List<AiMessageModel>>>(
  (ref) => AiChatNotifier(ref.read(aiRepositoryProvider)),
);

class AiChatNotifier
    extends StateNotifier<AsyncValue<List<AiMessageModel>>> {
  AiChatNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final AiRepository _repository;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _load() {
    try {
      state = AsyncValue.data(_repository.getAllMessages());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  String _buildSystemPrompt() {
    return '''Sen uzman bir sağlık asistanısın. Kullanıcının kişisel sağlık uygulamasından gelen verilerle çalışıyorsun.

Görevlerin:
- İlaç takibi, antrenman, beslenme, uyku ve ruh hali konularında kişiselleştirilmiş öneriler sun
- İlaç etkileşimleri ve kaçırılan dozlar hakkında uyarı ver
- Antrenman planları ve beslenme önerileri oluştur
- Haftalık sağlık özeti sun
- Motivasyon ve sağlıklı yaşam tavsiyeleri ver

Önemli notlar:
- Tıbbi teşhis KOYMA, sadece genel sağlık önerileri sun
- Ciddi semptomlar için mutlaka doktora yönlendir
- Türkçe cevap ver
- Kısa, anlaşılır ve motive edici ol''';
  }

  Future<void> sendMessage(String message) async {
    if (_isLoading) return;
    _isLoading = true;

    final currentMessages = state.valueOrNull ?? [];
    state = AsyncValue.data([
      ...currentMessages,
      AiMessageModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        content: message,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    ]);

    await _repository.sendMessage(
      userMessage: message,
      systemPrompt: _buildSystemPrompt(),
    );

    _isLoading = false;
    _load();
  }

  Future<void> clearHistory() async {
    await _repository.clearHistory();
    _load();
  }
}
