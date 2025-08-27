import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../shared/themes/app_theme.dart';

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  bool hasCoach = false;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Coach'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              _showFindCoachDialog();
            },
          ),
        ],
      ),
      body: hasCoach ? _buildCoachView() : _buildNoCoachView(),
    );
  }

  Widget _buildNoCoachView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 120,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              'No Coach Connected',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              'Connect with a health coach to get personalized guidance and support for your wellness journey.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                _showFindCoachDialog();
              },
              icon: const Icon(Icons.search),
              label: const Text('Find a Coach'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _showBecomeCoachDialog();
              },
              child: const Text('Become a Coach'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoachView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Coach Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryColor,
                    child: const Text(
                      'JD',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. Jane Doe',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Certified Nutritionist & Fitness Coach',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '4.9 (127 reviews)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.message),
                    onPressed: () {
                      _openChat();
                    },
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  'Send Message',
                  Icons.message,
                  () => _openChat(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionCard(
                  'Share Data',
                  Icons.share,
                  () => _showShareDataDialog(),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Recent Messages
          Text(
            'Recent Messages',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _buildMessageTile(
                  'Dr. Jane Doe',
                  'Great progress on your step goal! Keep it up!',
                  '2 hours ago',
                  false,
                ),
                const Divider(height: 1),
                _buildMessageTile(
                  'You',
                  'Thank you for the motivation!',
                  '3 hours ago',
                  true,
                ),
                const Divider(height: 1),
                _buildMessageTile(
                  'Dr. Jane Doe',
                  'How are you feeling about the new workout plan?',
                  '1 day ago',
                  false,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Progress Shared
          Text(
            'Shared Progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildProgressItem('Steps', '8,500 / 10,000', 0.85),
                  const SizedBox(height: 12),
                  _buildProgressItem('Weight', '72.5 kg', null),
                  const SizedBox(height: 12),
                  _buildProgressItem('Sleep', '7.5 hours', null),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageTile(String sender, String message, String time, bool isMe) {
    return ListTile(
      leading: isMe
          ? null
          : CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryColor,
              child: const Text(
                'JD',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
      title: Text(
        sender,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Text(
        message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        time,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  Widget _buildProgressItem(String title, String value, double? progress) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (progress != null) ...[
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _showFindCoachDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Find a Coach'),
        content: const Text(
          'Browse through our certified health coaches and find the perfect match for your wellness goals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to coach search
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coach search coming soon!')),
              );
            },
            child: const Text('Browse Coaches'),
          ),
        ],
      ),
    );
  }

  void _showBecomeCoachDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Become a Coach'),
        content: const Text(
          'Are you a certified health professional? Join our platform to help others achieve their wellness goals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to coach application
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Coach application coming soon!')),
              );
            },
            child: const Text('Apply Now'),
          ),
        ],
      ),
    );
  }

  void _showShareDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Health Data'),
        content: const Text(
          'Choose which health metrics you want to share with your coach.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data sharing preferences updated!')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _openChat() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Chat feature coming soon!')),
    );
  }
}
