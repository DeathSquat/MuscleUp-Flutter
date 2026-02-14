import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../providers/goal_provider.dart';

class GoalProgressCard extends StatelessWidget {
  final Goal goal;

  const GoalProgressCard({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getGoalColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _getGoalIcon(),
                      color: _getGoalColor(),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${goal.currentValue.toInt()} / ${goal.targetValue.toInt()} ${goal.unit}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getGoalColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${goal.progressPercentage.toInt()}%',
                  style: TextStyle(
                    color: _getGoalColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: goal.progressPercentage / 100,
              backgroundColor: _getGoalColor().withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_getGoalColor()),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${goal.daysRemaining} days remaining',
            style: const TextStyle(
              color: AppTheme.textLight,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Color _getGoalColor() {
    switch (goal.type) {
      case GoalType.steps:
        return AppTheme.primaryColor;
      case GoalType.calories:
        return AppTheme.secondaryColor;
      case GoalType.distance:
        return Colors.blue;
      case GoalType.workout:
        return Colors.orange;
      case GoalType.water:
        return AppTheme.accentColor;
      case GoalType.sleep:
        return Colors.purple;
    }
  }

  IconData _getGoalIcon() {
    switch (goal.type) {
      case GoalType.steps:
        return Icons.directions_walk_rounded;
      case GoalType.calories:
        return Icons.local_fire_department_rounded;
      case GoalType.distance:
        return Icons.directions_run_rounded;
      case GoalType.workout:
        return Icons.fitness_center_rounded;
      case GoalType.water:
        return Icons.water_drop_rounded;
      case GoalType.sleep:
        return Icons.bedtime_rounded;
    }
  }
}
