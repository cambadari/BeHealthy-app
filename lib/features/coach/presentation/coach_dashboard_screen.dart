import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../shared/models/user_model.dart';
import '../../../shared/models/health_data_model.dart';
import '../../../core/services/coach_service.dart';
import '../../../shared/themes/app_theme.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/loading_widget.dart';

class CoachDashboardScreen extends ConsumerStatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  ConsumerState<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends ConsumerState<CoachDashboardScreen> {
  final CoachService _coachService = CoachService();
  List<UserModel> _clients = [];
  UserModel? _selectedClient;
  Map<DateTime, int> _stepHistory = {};
  bool _isLoading = true;
  String _selectedPeriod = '7'; // days

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoading = true);
    
    try {
      // Get current coach ID (you'd get this from auth or state management)
      const coachId = 'current_coach_id'; // Replace with actual coach ID
      
      final clients = await _coachService.getCoachClients(coachId);
      setState(() {
        _clients = clients;
        if (clients.isNotEmpty) {
          _selectedClient = clients.first;
          _loadClientStepHistory();
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading clients: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadClientStepHistory() async {
    if (_selectedClient == null) return;

    try {
      const coachId = 'current_coach_id'; // Replace with actual coach ID
      final stepHistory = await _coachService.getClientStepHistory(
        coachId,
        _selectedClient!.id,
        int.parse(_selectedPeriod),
      );
      
      setState(() {
        _stepHistory = stepHistory;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading step history: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Coach Dashboard',
        showBackButton: false,
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _clients.isEmpty
              ? _buildEmptyState()
              : _buildDashboard(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Clients Yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your clients will appear here once they connect with you',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard() {
    return Column(
      children: [
        _buildClientSelector(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedClient != null) ...[
                  _buildClientOverview(),
                  const SizedBox(height: 24),
                  _buildStepChart(),
                  const SizedBox(height: 24),
                  _buildQuickStats(),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClientSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            'Client:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<UserModel>(
              value: _selectedClient,
              isExpanded: true,
              items: _clients.map((client) {
                return DropdownMenuItem<UserModel>(
                  value: client,
                  child: Text(client.profile?.fullName ?? client.email),
                );
              }).toList(),
              onChanged: (client) {
                setState(() {
                  _selectedClient = client;
                });
                _loadClientStepHistory();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientOverview() {
    final client = _selectedClient!;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: client.profile?.profilePicture != null
                      ? NetworkImage(client.profile!.profilePicture!)
                      : null,
                  child: client.profile?.profilePicture == null
                      ? Text(
                          client.profile?.firstName?.substring(0, 1).toUpperCase() ?? 
                          client.email.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.profile?.fullName ?? client.email,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        client.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildPeriodSelector(),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    // Navigate to detailed client view
                  },
                  icon: const Icon(Icons.visibility),
                  label: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: '7', label: Text('7D')),
        ButtonSegment(value: '30', label: Text('30D')),
        ButtonSegment(value: '90', label: Text('90D')),
      ],
      selected: {_selectedPeriod},
      onSelectionChanged: (Set<String> selection) {
        setState(() {
          _selectedPeriod = selection.first;
        });
        _loadClientStepHistory();
      },
    );
  }

  Widget _buildStepChart() {
    if (_stepHistory.isEmpty) {
      return Card(
        child: Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          child: const Center(
            child: Text('No step data available'),
          ),
        ),
      );
    }

    final sortedEntries = _stepHistory.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Steps',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${(value / 1000).toInt()}k',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < sortedEntries.length) {
                            final date = sortedEntries[value.toInt()].key;
                            return Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: sortedEntries.asMap().entries.map((entry) {
                        return FlSpot(entry.key.toDouble(), entry.value.value.toDouble());
                      }).toList(),
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    if (_stepHistory.isEmpty) return const SizedBox.shrink();

    final totalSteps = _stepHistory.values.fold(0, (sum, steps) => sum + steps);
    final avgSteps = totalSteps / _stepHistory.length;
    final maxSteps = _stepHistory.values.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Stats (${_selectedPeriod} days)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Steps',
                    totalSteps.toString(),
                    Icons.directions_walk,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Daily Average',
                    avgSteps.toInt().toString(),
                    Icons.trending_up,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Best Day',
                    maxSteps.toString(),
                    Icons.star,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
