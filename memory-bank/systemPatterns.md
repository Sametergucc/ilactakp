# Sistem Desenleri

## Mimari: Clean Architecture

```
lib/
├── core/                          # Paylaşılan altyapı
│   ├── constants/app_constants.dart  # Sabitler, Hive typeId'leri
│   ├── database/hive_service.dart    # Hive başlatma, box yönetimi
│   ├── router/app_router.dart        # GoRouter yapılandırması
│   ├── services/notification_service.dart
│   ├── theme/app_theme.dart          # Material 3, light/dark
│   ├── utils/                        # date_utils, health_utils
│   └── widgets/                      # Paylaşılan widget'lar
│
└── features/{feature}/
    ├── data/
    │   ├── models/                   # HiveObject modelleri + .g.dart
    │   └── repositories/            # Hive CRUD işlemleri
    ├── domain/
    │   ├── entities/                 # Saf Dart sınıfları
    │   └── use_cases/               # İş mantığı
    └── presentation/
        ├── providers/               # Riverpod providers
        ├── screens/                 # Sayfa widget'ları
        └── widgets/                 # Özelliğe özel widget'lar
```

## Provider Deseni

```dart
// Repository
final xRepositoryProvider = Provider<XRepository>((ref) => XRepository());

// StateNotifier
final xProvider = StateNotifierProvider<XNotifier, AsyncValue<List<X>>>(
  (ref) => XNotifier(ref.watch(xRepositoryProvider)),
);

// FutureProvider (özet veriler için)
final todayXProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  // ...
});
```

## Hive Model Deseni

```dart
@HiveType(typeId: AppConstants.xTypeId)
class XModel extends HiveObject {
  @HiveField(0)
  late String id;
  // ...
}
```

## Bildirim Zamanlaması
- `zonedSchedule` ile timezone-aware
- `matchDateTimeComponents: DateTimeComponents.time` - tekrar eden
- Medication: exact alarm (AndroidScheduleMode.exactAllowWhileIdle)

## Renk Sistemi
- `AppTheme.medicationColor` = violet
- `AppTheme.workoutColor` = red
- `AppTheme.nutritionColor` = green
- `AppTheme.waterColor` = blue
- `AppTheme.sleepColor` = indigo
- `AppTheme.healthColor` = rose
- `AppTheme.moodColor` = amber
- `AppTheme.bodyMetricColor` = cyan
- `AppTheme.aiColor` = violet

## Navigasyon Yapısı
```
/                   → DashboardScreen
/medications        → MedicationsScreen (ShellRoute)
  /add              → AddMedicationScreen
  /detail/:id       → MedicationDetailScreen
  /history          → MedicationHistoryScreen
/fitness            → WorkoutScreen
  /session/:id      → WorkoutSessionScreen
  /history          → WorkoutHistoryScreen
  /body-metrics     → BodyMetricsScreen
/nutrition          → NutritionScreen
  /water            → WaterScreen
  /sleep            → SleepScreen
  /health-metrics   → HealthMetricsScreen
  /mood             → MoodScreen
/profile            → ProfileScreen
  /ai-assistant     → AiAssistantScreen
```
