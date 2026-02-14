import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/activity_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/stat_card.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _sleepController = TextEditingController();

  @override
  void dispose() {
    _stepsController.dispose();
    _sleepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Activity'),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTodayActivity(context),
            const SizedBox(height: 24),
            _buildQuickActions(context),
            const SizedBox(height: 24),
            _buildWaterIntake(context),
            const SizedBox(height: 24),
            _buildWeeklyStats(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayActivity(BuildContext context) {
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
            "Today's Activity",
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Consumer2<ActivityProvider, UserProvider>(
            builder: (context, activity, user, _) {
              final today = activity.todayActivity;
              return Column(
                children: [
                  _buildActivityRow(
                    Icons.directions_walk_rounded,
                    'Steps',
                    '${today?.steps ?? 0}',
                    '/ ${user.dailyStepGoal}',
                    AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 16),
                  _buildActivityRow(
                    Icons.local_fire_department_rounded,
                    'Calories',
                    '${today?.caloriesBurned.toInt() ?? 0}',
                    'kcal',
                    AppTheme.secondaryColor,
                  ),
                  const SizedBox(height: 16),
                  _buildActivityRow(
                    Icons.directions_run_rounded,
                    'Distance',
                    '${today?.distanceKm.toStringAsFixed(2) ?? '0.00'}',
                    'km',
                    Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildActivityRow(
                    Icons.bedtime_rounded,
                    'Sleep',
                    '${(today?.sleepMinutes ?? 0) ~/ 60}h ${(today?.sleepMinutes ?? 0) % 60}m',
                    '',
                    Colors.purple,
                  ),
                  const SizedBox(height: 16),
                  _buildActivityRow(
                    Icons.water_drop_rounded,
                    'Water',
                    '${today?.waterIntakeMl ?? 0}',
                    '/ ${user.dailyWaterGoal} ml',
                    AppTheme.accentColor,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActivityRow(IconData icon, String label, String value, String suffix, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    suffix,
                    style: const TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Log Activity',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                context,
                Icons.directions_walk_rounded,
                'Add Steps',
                AppTheme.primaryColor,
                () => _showAddStepsDialog(context),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildActionCard(
                context,
                Icons.bedtime_rounded,
                'Log Sleep',
                Colors.purple,
                () => _showAddSleepDialog(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterIntake(BuildContext context) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Water Intake',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Consumer<ActivityProvider>(
                builder: (context, activity, _) {
                  final water = activity.todayActivity?.waterIntakeMl ?? 0;
                  return Text(
                    '$water ml',
                    style: const TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Consumer<ActivityProvider>(
            builder: (context, activity, _) {
              final water = activity.todayActivity?.waterIntakeMl ?? 0;
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (water / 2000).clamp(0.0, 1.0),
                      backgroundColor: AppTheme.accentColor.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
                      minHeight: 12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWaterButton(context, 100, '100ml'),
                      _buildWaterButton(context, 250, '250ml'),
                      _buildWaterButton(context, 500, '500ml'),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(BuildContext context, int amount, String label) {
    return GestureDetector(
      onTap: () {
        context.read<ActivityProvider>().addWater(amount);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added $label of water'),
            backgroundColor: AppTheme.accentColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.accentColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.accentColor.withOpacity(0.3),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: AppTheme.accentColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'This Week',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Consumer<ActivityProvider>(
                builder: (context, activity, _) {
                  return StatCard(
                    title: 'Total Steps',
                    value: '${activity.totalStepsThisWeek}',
                    subtitle: 'steps',
                    icon: Icons.directions_walk_rounded,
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
                    title: 'Calories',
                    value: '${activity.totalCaloriesThisWeek.toInt()}',
                    subtitle: 'kcal',
                    icon: Icons.local_fire_department_rounded,
                    color: AppTheme.secondaryColor,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showAddStepsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Steps'),
        content: TextField(
          controller: _stepsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter number of steps',
            suffixText: 'steps',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final steps = int.tryParse(_stepsController.text) ?? 0;
              if (steps > 0) {
                context.read<ActivityProvider>().updateSteps(steps);
                Navigator.pop(context);
                _stepsController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Steps updated!'),
                    backgroundColor: AppTheme.primaryColor,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddSleepDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Sleep'),
        content: TextField(
          controller: _sleepController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter hours of sleep',
            suffixText: 'hours',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final hours = int.tryParse(_sleepController.text) ?? 0;
              if (hours > 0) {
                context.read<ActivityProvider>().updateSleep(hours * 60);
                Navigator.pop(context);
                _sleepController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sleep logged!'),
                    backgroundColor: Colors.purple,
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
