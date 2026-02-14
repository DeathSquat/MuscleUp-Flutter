import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/user_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/workout_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppTheme.backgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildStats(context),
            const SizedBox(height: 24),
            _buildBodyMetrics(context),
            const SizedBox(height: 24),
            _buildSettings(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, user, _) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  user.bmiCategory,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStats(BuildContext context) {
    return Consumer3<UserProvider, GoalProvider, WorkoutProvider>(
      builder: (context, user, goals, workouts, _) {
        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                '${user.bmi.toStringAsFixed(1)}',
                'BMI',
                Icons.monitor_weight_rounded,
                AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '${goals.activeGoalsCount}',
                'Active Goals',
                Icons.flag_rounded,
                AppTheme.secondaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                '${workouts.totalWorkoutsThisWeek}',
                'This Week',
                Icons.fitness_center_rounded,
                AppTheme.accentColor,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBodyMetrics(BuildContext context) {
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
                'Body Metrics',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => _showEditMetricsDialog(context),
                child: const Text('Edit'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Consumer<UserProvider>(
            builder: (context, user, _) {
              return Column(
                children: [
                  _buildMetricRow('Weight', '${user.weight} kg', Icons.monitor_weight_rounded),
                  const Divider(),
                  _buildMetricRow('Height', '${user.height.toInt()} cm', Icons.height_rounded),
                  const Divider(),
                  _buildMetricRow('Age', '${user.age} years', Icons.cake_rounded),
                  const Divider(),
                  _buildMetricRow('Gender', user.gender, Icons.person_rounded),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings(BuildContext context) {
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
            'Daily Goals',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Consumer<UserProvider>(
            builder: (context, user, _) {
              return Column(
                children: [
                  _buildGoalSettingRow(
                    'Step Goal',
                    '${user.dailyStepGoal} steps',
                    Icons.directions_walk_rounded,
                    AppTheme.primaryColor,
                  ),
                  const Divider(),
                  _buildGoalSettingRow(
                    'Calorie Goal',
                    '${user.dailyCalorieGoal} kcal',
                    Icons.local_fire_department_rounded,
                    AppTheme.secondaryColor,
                  ),
                  const Divider(),
                  _buildGoalSettingRow(
                    'Water Goal',
                    '${user.dailyWaterGoal} ml',
                    Icons.water_drop_rounded,
                    AppTheme.accentColor,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showEditGoalsDialog(context),
              child: const Text('Edit Daily Goals'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalSettingRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditMetricsDialog(BuildContext context) {
    final user = context.read<UserProvider>();
    final nameController = TextEditingController(text: user.name);
    final weightController = TextEditingController(text: user.weight.toString());
    final heightController = TextEditingController(text: user.height.toString());
    final ageController = TextEditingController(text: user.age.toString());
    String selectedGender = user.gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.textLight,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Name', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                TextField(controller: nameController, decoration: const InputDecoration()),
                const SizedBox(height: 16),
                const Text('Weight (kg)', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                TextField(controller: weightController, keyboardType: TextInputType.number, decoration: const InputDecoration()),
                const SizedBox(height: 16),
                const Text('Height (cm)', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                TextField(controller: heightController, keyboardType: TextInputType.number, decoration: const InputDecoration()),
                const SizedBox(height: 16),
                const Text('Age', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                TextField(controller: ageController, keyboardType: TextInputType.number, decoration: const InputDecoration()),
                const SizedBox(height: 16),
                const Text('Gender', style: TextStyle(color: AppTheme.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildGenderChip('Male', selectedGender, (val) => setModalState(() => selectedGender = val!)),
                    const SizedBox(width: 8),
                    _buildGenderChip('Female', selectedGender, (val) => setModalState(() => selectedGender = val!)),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      user.updateUserData(
                        name: nameController.text,
                        weight: double.tryParse(weightController.text),
                        height: double.tryParse(heightController.text),
                        age: int.tryParse(ageController.text),
                        gender: selectedGender,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile updated!'),
                          backgroundColor: AppTheme.primaryColor,
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text('Save Changes'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderChip(String label, String selected, Function(String?) onSelected) {
    final isSelected = label == selected;
    return GestureDetector(
      onTap: () => onSelected(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _showEditGoalsDialog(BuildContext context) {
    final user = context.read<UserProvider>();
    final stepsController = TextEditingController(text: user.dailyStepGoal.toString());
    final caloriesController = TextEditingController(text: user.dailyCalorieGoal.toString());
    final waterController = TextEditingController(text: user.dailyWaterGoal.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Edit Daily Goals',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Step Goal', style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              TextField(controller: stepsController, keyboardType: TextInputType.number, decoration: const InputDecoration(suffixText: 'steps')),
              const SizedBox(height: 16),
              const Text('Calorie Goal', style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              TextField(controller: caloriesController, keyboardType: TextInputType.number, decoration: const InputDecoration(suffixText: 'kcal')),
              const SizedBox(height: 16),
              const Text('Water Goal', style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              TextField(controller: waterController, keyboardType: TextInputType.number, decoration: const InputDecoration(suffixText: 'ml')),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    user.updateUserData(
                      dailyStepGoal: int.tryParse(stepsController.text),
                      dailyCalorieGoal: int.tryParse(caloriesController.text),
                      dailyWaterGoal: int.tryParse(waterController.text),
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Goals updated!'),
                        backgroundColor: AppTheme.primaryColor,
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text('Save Changes'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
