import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../shared/models/coach_model.dart';
import '../../../core/services/coach_service.dart';
import '../../../shared/themes/app_theme.dart';
import '../../../shared/widgets/custom_app_bar.dart';
import '../../../shared/widgets/loading_widget.dart';

class FindCoachScreen extends ConsumerStatefulWidget {
  const FindCoachScreen({super.key});

  @override
  ConsumerState<FindCoachScreen> createState() => _FindCoachScreenState();
}

class _FindCoachScreenState extends ConsumerState<FindCoachScreen> {
  final CoachService _coachService = CoachService();
  final TextEditingController _searchController = TextEditingController();
  
  List<CoachModel> _coaches = [];
  List<CoachModel> _filteredCoaches = [];
  bool _isLoading = true;
  String? _selectedSpecialization;

  @override
  void initState() {
    super.initState();
    _loadCoaches();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCoaches() async {
    setState(() => _isLoading = true);
    
    try {
      final coaches = await _coachService.getAvailableCoaches(
        specialization: _selectedSpecialization,
      );
      
      setState(() {
        _coaches = coaches;
        _filteredCoaches = coaches;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading coaches: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterCoaches(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCoaches = _coaches;
      } else {
        _filteredCoaches = _coaches.where((coach) {
          final name = '${coach.profile.firstName} ${coach.profile.lastName}'.toLowerCase();
          final specializations = coach.profile.specializations.join(' ').toLowerCase();
          final searchQuery = query.toLowerCase();
          
          return name.contains(searchQuery) || specializations.contains(searchQuery);
        }).toList();
      }
    });
  }

  Future<void> _connectWithCoach(CoachModel coach) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final success = await _coachService.linkUserToCoach(coach.id, user.uid);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully connected with ${coach.profile.firstName}!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to connect with coach. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error connecting with coach: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Find a Coach',
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _filteredCoaches.isEmpty
                    ? _buildEmptyState()
                    : _buildCoachList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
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
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search coaches by name or specialization...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
            ),
            onChanged: _filterCoaches,
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSpecializationChip('All', null),
                const SizedBox(width: 8),
                ...CoachSpecializations.all.map((spec) =>
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildSpecializationChip(
                      CoachSpecializations.getDisplayName(spec),
                      spec,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecializationChip(String label, String? specialization) {
    final isSelected = _selectedSpecialization == specialization;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedSpecialization = selected ? specialization : null;
        });
        _loadCoaches();
      },
      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryColor,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Coaches Found',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredCoaches.length,
      itemBuilder: (context, index) {
        final coach = _filteredCoaches[index];
        return _buildCoachCard(coach);
      },
    );
  }

  Widget _buildCoachCard(CoachModel coach) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: coach.photoUrl != null
                      ? NetworkImage(coach.photoUrl!)
                      : null,
                  child: coach.photoUrl == null
                      ? Text(
                          coach.displayName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            coach.displayName,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (coach.isVerified) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.verified,
                              color: Colors.blue,
                              size: 20,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${coach.rating.toStringAsFixed(1)} (${coach.totalClients} clients)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${coach.profile.yearsOfExperience} years experience',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (coach.profile.bio != null) ...[
              const SizedBox(height: 12),
              Text(
                coach.profile.bio!,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (coach.profile.specializations.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: coach.profile.specializations.take(3).map((spec) {
                  return Chip(
                    label: Text(
                      CoachSpecializations.getDisplayName(spec),
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _showCoachDetails(coach);
                    },
                    child: const Text('View Profile'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _connectWithCoach(coach),
                    child: const Text('Connect'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCoachDetails(CoachModel coach) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: coach.photoUrl != null
                          ? NetworkImage(coach.photoUrl!)
                          : null,
                      child: coach.photoUrl == null
                          ? Text(
                              coach.displayName.substring(0, 1).toUpperCase(),
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coach.displayName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text('${coach.rating.toStringAsFixed(1)} rating'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (coach.profile.bio != null) ...[
                          Text(
                            'About',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(coach.profile.bio!),
                          const SizedBox(height: 16),
                        ],
                        Text(
                          'Specializations',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: coach.profile.specializations.map((spec) {
                            return Chip(
                              label: Text(CoachSpecializations.getDisplayName(spec)),
                              backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Experience',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text('${coach.profile.yearsOfExperience} years of experience'),
                        const SizedBox(height: 16),
                        if (coach.profile.certifications.isNotEmpty) ...[
                          Text(
                            'Certifications',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ...coach.profile.certifications.map((cert) => 
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  Icon(Icons.verified, size: 16, color: Colors.green),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(cert)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _connectWithCoach(coach);
                    },
                    child: const Text('Connect with Coach'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Add this to coach_model.dart if not already present
class CoachSpecializations {
  static const String weightLoss = 'weight_loss';
  static const String muscleGain = 'muscle_gain';
  static const String cardioFitness = 'cardio_fitness';
  static const String nutrition = 'nutrition';
  static const String mentalHealth = 'mental_health';
  static const String rehabilitation = 'rehabilitation';
  static const String sportsPerformance = 'sports_performance';
  static const String seniorFitness = 'senior_fitness';
  static const String prenatalFitness = 'prenatal_fitness';
  static const String chronicDisease = 'chronic_disease';

  static const List<String> all = [
    weightLoss,
    muscleGain,
    cardioFitness,
    nutrition,
    mentalHealth,
    rehabilitation,
    sportsPerformance,
    seniorFitness,
    prenatalFitness,
    chronicDisease,
  ];

  static String getDisplayName(String specialization) {
    switch (specialization) {
      case weightLoss:
        return 'Weight Loss';
      case muscleGain:
        return 'Muscle Gain';
      case cardioFitness:
        return 'Cardio Fitness';
      case nutrition:
        return 'Nutrition';
      case mentalHealth:
        return 'Mental Health';
      case rehabilitation:
        return 'Rehabilitation';
      case sportsPerformance:
        return 'Sports Performance';
      case seniorFitness:
        return 'Senior Fitness';
      case prenatalFitness:
        return 'Prenatal Fitness';
      case chronicDisease:
        return 'Chronic Disease Management';
      default:
        return specialization;
    }
  }
}
