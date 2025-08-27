import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../shared/themes/app_theme.dart';

class StepCounterScreen extends ConsumerStatefulWidget {
  const StepCounterScreen({super.key});

  @override
  ConsumerState<StepCounterScreen> createState() => _StepCounterScreenState();
}

class _StepCounterScreenState extends ConsumerState<StepCounterScreen> {
  int todaySteps = 0;
  int stepGoal = 10000;
  
  // Mock data for the week
  final List<int> weeklySteps = [8500, 9200, 7800, 10500, 9800, 11200, 0];
  final List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    double progress = todaySteps / stepGoal;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Step Counter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              _showGoalDialog();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Today's Steps Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Text(
                      'Today\'s Steps',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    
                    // Circular Progress
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: progress > 1.0 ? 1.0 : progress,
                            strokeWidth: 12,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 1.0 ? AppTheme.successColor : AppTheme.stepsColor,
                            ),
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                todaySteps.toString(),
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  color: AppTheme.stepsColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'steps',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${(progress * 100).toInt()}% of goal',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Goal and Distance Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          context,
                          'Goal',
                          stepGoal.toString(),
                          Icons.flag,
                        ),
                        _buildStatItem(
                          context,
                          'Distance',
                          '${(todaySteps * 0.0008).toStringAsFixed(1)} km',
                          Icons.straighten,
                        ),
                        _buildStatItem(
                          context,
                          'Calories',
                          '${(todaySteps * 0.04).toInt()}',
                          Icons.local_fire_department,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Weekly Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This Week',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    
                    SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 15000,
                          barTouchData: BarTouchData(enabled: false),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    weekDays[value.toInt()],
                                    style: Theme.of(context).textTheme.bodySmall,
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${(value / 1000).toInt()}k',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  );
                                },
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: weeklySteps.asMap().entries.map((entry) {
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value.toDouble(),
                                  color: entry.value >= stepGoal 
                                      ? AppTheme.successColor 
                                      : AppTheme.stepsColor,
                                  width: 20,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(4),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Achievements
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievements',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    
                    _buildAchievementItem(
                      context,
                      'First Steps',
                      'Complete your first 1,000 steps',
                      Icons.directions_walk,
                      true,
                    ),
                    _buildAchievementItem(
                      context,
                      'Step Walker',
                      'Reach 5,000 steps in a day',
                      Icons.emoji_events,
                      false,
                    ),
                    _buildAchievementItem(
                      context,
                      'Step Runner',
                      'Reach 10,000 steps in a day',
                      Icons.emoji_events,
                      false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Simulate step counting
          setState(() {
            todaySteps += 100;
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildAchievementItem(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    bool isCompleted,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isCompleted ? AppTheme.successColor : Colors.grey[300],
        child: Icon(
          icon,
          color: isCompleted ? Colors.white : Colors.grey[600],
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isCompleted ? null : Colors.grey[600],
          fontWeight: isCompleted ? FontWeight.bold : null,
        ),
      ),
      subtitle: Text(
        description,
        style: TextStyle(
          color: isCompleted ? null : Colors.grey[500],
        ),
      ),
      trailing: isCompleted
          ? const Icon(Icons.check_circle, color: AppTheme.successColor)
          : null,
    );
  }

  void _showGoalDialog() {
    final goalController = TextEditingController(text: stepGoal.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Step Goal'),
        content: TextFormField(
          controller: goalController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Daily Step Goal',
            suffixText: 'steps',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                stepGoal = int.tryParse(goalController.text) ?? 10000;
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Step goal updated!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
