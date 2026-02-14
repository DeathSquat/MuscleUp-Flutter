import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/activity_provider.dart';
import '../providers/goal_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/activity_ring.dart';
import '../widgets/goal_progress_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildGreeting(context),
              const SizedBox(height: 24),
              _buildActivityRing(context),
              const SizedBox(height: 24),
              _buildQuickStats(context),
              const SizedBox(height: 24),
              _buildTodayGoals(context),
              const SizedBox(height: 24),
              _buildRecentWorkouts(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome Back!',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Consumer<UserProvider>(
              builder: (context, user, _) {
                return Text(
                  user.name,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.notifications_rounded,
            color: AppTheme.primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting;
    IconData icon;

    if (hour < 12) {
      greeting = 'Good Morning';
      icon = Icons.wb_sunny_rounded;
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
      icon = Icons.wb_cloudy_rounded;
    } else {
      greeting = 'Good Evening';
      icon = Icons.nightlight_round;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Let's stay healthy today!",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            icon,
            color: Colors.white,
            size: 60,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRing(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Today's Progress",
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Consumer2<ActivityProvider, UserProvider>(
            builder: (context, activity, user, _) {
              final steps = activity.todayActivity?.steps ?? 0;
              final stepGoal = user.dailyStepGoal;
              final calories = activity.todayActivity?.caloriesBurned ?? 0;
              final calorieGoal = user.dailyCalorieGoal;
              final water = activity.todayActivity?.waterIntakeMl ?? 0;
              final waterGoal = user.dailyWaterGoal;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ActivityRing(
                    progress: (steps / stepGoal).clamp(0.0, 1.0),
                    color: AppTheme.primaryColor,
                    icon: Icons.directions_walk_rounded,
                    value: steps,
                    label: 'Steps',
                  ),
                  ActivityRing(
                    progress: (calories / calorieGoal).clamp(0.0, 1.0),
                    color: AppTheme.secondaryColor,
                    icon: Icons.local_fire_department_rounded,
                    value: calories.toInt(),
                    label: 'Calories',
                  ),
                  ActivityRing(
                    progress: (water / waterGoal).clamp(0.0, 1.0),
                    color: AppTheme.accentColor,
                    icon: Icons.water_drop_rounded,
                    value: water,
                    label: 'Water (ml)',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Consumer<WorkoutProvider>(
            builder: (context, workout, _) {
              return StatCard(
                title: 'Workouts',
                value: '${workout.totalWorkoutsThisWeek}',
                subtitle: 'This week',
                icon: Icons.fitness_center_rounded,
                color: AppTheme.primaryColor,
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Consumer<ActivityProvider>(
            builder: (context, activity, _) {
              return StatCard(
                title: 'Distance',
                value: '${activity.totalDistanceThisWeek.toStringAsFixed(1)}',
                subtitle: 'km this week',
                icon: Icons.directions_run_rounded,
                color: AppTheme.secondaryColor,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodayGoals(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Goals',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Consumer<GoalProvider>(
          builder: (context, goalProvider, _) {
            final activeGoals = goalProvider.activeGoals;
            if (activeGoals.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    'No active goals. Set some goals to stay motivated!',
                    style: TextStyle(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return Column(
              children: activeGoals.take(3).map((goal) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GoalProgressCard(goal: goal),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentWorkouts(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Workouts',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Consumer<WorkoutProvider>(
          builder: (context, workout, _) {
            final recentWorkouts = workout.workouts.take(3).toList();
            if (recentWorkouts.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text(
                    'No workouts yet. Start your first workout!',
                    style: TextStyle(color: AppTheme.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return Column(
              children: recentWorkouts.map((workout) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _getWorkoutIcon(workout.type),
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              workout.typeName,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${workout.durationMinutes} min',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${workout.caloriesBurned.toInt()} kcal',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  IconData _getWorkoutIcon(WorkoutType type) {
    switch (type) {
      case WorkoutType.running:
        return Icons.directions_run_rounded;
      case WorkoutType.cycling:
        return Icons.directions_bike_rounded;
      case WorkoutType.swimming:
        return Icons.pool_rounded;
      case WorkoutType.walking:
        return Icons.directions_walk_rounded;
      case WorkoutType.strength:
        return Icons.fitness_center_rounded;
      case WorkoutType.yoga:
        return Icons.self_improvement_rounded;
      case WorkoutType.hiit:
        return Icons.flash_on_rounded;
      case WorkoutType.stretching:
        return Icons.accessibility_new_rounded;
      case WorkoutType.other:
        return Icons.sports_rounded;
    }
  }
}
