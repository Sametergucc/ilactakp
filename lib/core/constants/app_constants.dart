class AppConstants {
  AppConstants._();

  // Hive Box Names
  static const String userBox = 'user_box';
  static const String medicationsBox = 'medications_box';
  static const String medicationLogsBox = 'medication_logs_box';
  static const String workoutsBox = 'workouts_box';
  static const String workoutLogsBox = 'workout_logs_box';
  static const String exerciseLibraryBox = 'exercise_library_box';
  static const String bodyMetricsBox = 'body_metrics_box';
  static const String nutritionBox = 'nutrition_box';
  static const String waterBox = 'water_box';
  static const String sleepBox = 'sleep_box';
  static const String healthMetricsBox = 'health_metrics_box';
  static const String moodBox = 'mood_box';
  static const String aiChatBox = 'ai_chat_box';
  static const String settingsBox = 'settings_box';

  // Hive Type IDs
  static const int userTypeId = 0;
  static const int medicationTypeId = 1;
  static const int medicationLogTypeId = 2;
  static const int workoutTypeId = 3;
  static const int workoutLogTypeId = 4;
  static const int exerciseTypeId = 5;
  static const int exerciseSetTypeId = 6;
  static const int bodyMetricTypeId = 7;
  static const int mealTypeId = 8;
  static const int foodEntryTypeId = 9;
  static const int waterEntryTypeId = 10;
  static const int sleepEntryTypeId = 11;
  static const int bloodPressureTypeId = 12;
  static const int heartRateTypeId = 13;
  static const int bloodSugarTypeId = 14;
  static const int moodEntryTypeId = 15;
  static const int aiMessageTypeId = 16;
  static const int waterGoalTypeId = 17;
  static const int nutritionGoalTypeId = 18;
  static const int workoutExerciseTypeId = 19;

  // Notification IDs
  static const int medicationBaseNotificationId = 1000;
  static const int waterReminderNotificationId = 2000;
  static const int checkInNotificationId = 3000;
  static const int workoutStreakNotificationId = 4000;
  static const int restTimerNotificationId = 5000;

  // Notification Channel IDs
  static const String medicationChannelId = 'medication_reminders';
  static const String waterChannelId = 'water_reminders';
  static const String checkInChannelId = 'checkin_reminders';
  static const String workoutChannelId = 'workout_reminders';

  // Shared Preferences Keys
  static const String onboardingCompleted = 'onboarding_completed';
  static const String themeMode = 'theme_mode';
  static const String waterReminderEnabled = 'water_reminder_enabled';
  static const String waterReminderInterval = 'water_reminder_interval';
  static const String checkInReminderEnabled = 'checkin_reminder_enabled';
  static const String checkInReminderTime = 'checkin_reminder_time';

  // AI API
  static const String claudeApiUrl = 'https://api.anthropic.com/v1/messages';
  static const String claudeModel = 'claude-sonnet-4-20250514';
  static const int claudeMaxTokens = 2048;

  // App Defaults
  static const int defaultWaterGoalMl = 2500;
  static const int defaultWaterReminderIntervalHours = 2;
  static const double defaultCalorieGoal = 2000;
  static const double defaultProteinGoal = 150;
  static const double defaultCarbGoal = 250;
  static const double defaultFatGoal = 65;

  // Validation
  static const int maxMedicationNameLength = 100;
  static const int maxWorkoutNameLength = 100;
  static const int maxNoteLength = 500;

  // Chart Periods
  static const int chart7Days = 7;
  static const int chart30Days = 30;
  static const int chartAllTime = -1;
}
