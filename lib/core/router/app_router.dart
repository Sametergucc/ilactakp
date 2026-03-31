import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/medications/presentation/screens/medications_screen.dart';
import '../../features/medications/presentation/screens/add_medication_screen.dart';
import '../../features/medications/presentation/screens/medication_detail_screen.dart';
import '../../features/medications/presentation/screens/medication_history_screen.dart';
import '../../features/workout/presentation/screens/workout_screen.dart';
import '../../features/workout/presentation/screens/add_workout_screen.dart';
import '../../features/workout/presentation/screens/workout_session_screen.dart';
import '../../features/workout/presentation/screens/workout_history_screen.dart';
import '../../features/workout/presentation/screens/exercise_library_screen.dart';
import '../../features/body_metrics/presentation/screens/body_metrics_screen.dart';
import '../../features/nutrition/presentation/screens/nutrition_screen.dart';
import '../../features/nutrition/presentation/screens/add_meal_screen.dart';
import '../../features/water/presentation/screens/water_screen.dart';
import '../../features/sleep/presentation/screens/sleep_screen.dart';
import '../../features/health_metrics/presentation/screens/health_metrics_screen.dart';
import '../../features/mood/presentation/screens/mood_screen.dart';
import '../../features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../widgets/main_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final prefs = await SharedPreferences.getInstance();
      final onboardingDone = prefs.getBool('onboarding_completed') ?? false;
      if (!onboardingDone && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/medications',
            builder: (context, state) => const MedicationsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) => const AddMedicationScreen(),
              ),
              GoRoute(
                path: 'detail/:id',
                builder: (context, state) => MedicationDetailScreen(
                  medicationId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'history',
                builder: (context, state) => const MedicationHistoryScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/fitness',
            builder: (context, state) => const WorkoutScreen(),
            routes: [
              GoRoute(
                path: 'add-workout',
                builder: (context, state) => const AddWorkoutScreen(),
              ),
              GoRoute(
                path: 'session/:id',
                builder: (context, state) => WorkoutSessionScreen(
                  workoutId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'history',
                builder: (context, state) => const WorkoutHistoryScreen(),
              ),
              GoRoute(
                path: 'exercises',
                builder: (context, state) => const ExerciseLibraryScreen(),
              ),
              GoRoute(
                path: 'body-metrics',
                builder: (context, state) => const BodyMetricsScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/nutrition',
            builder: (context, state) => const NutritionScreen(),
            routes: [
              GoRoute(
                path: 'add-meal',
                builder: (context, state) => AddMealScreen(
                  mealType: state.uri.queryParameters['type'] ?? 'breakfast',
                ),
              ),
              GoRoute(
                path: 'water',
                builder: (context, state) => const WaterScreen(),
              ),
              GoRoute(
                path: 'sleep',
                builder: (context, state) => const SleepScreen(),
              ),
              GoRoute(
                path: 'health-metrics',
                builder: (context, state) => const HealthMetricsScreen(),
              ),
              GoRoute(
                path: 'mood',
                builder: (context, state) => const MoodScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'ai-assistant',
                builder: (context, state) => const AiAssistantScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Sayfa bulunamadı: ${state.error}'),
      ),
    ),
  );
});
