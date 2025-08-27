class AppConstants {
  // App Information
  static const String appName = 'beHealthy';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Your comprehensive health companion';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String healthDataCollection = 'health_data';
  static const String coachesCollection = 'coaches';
  static const String messagesCollection = 'messages';
  static const String notificationsCollection = 'notifications';
  static const String coachClientCollection = 'coach_client_relationships';
  static const String sharedHealthDataCollection = 'shared_health_data';

  // Health Data Types
  static const String stepsType = 'steps';
  static const String weightType = 'weight';
  static const String bloodPressureType = 'blood_pressure';
  static const String sleepType = 'sleep';
  static const String waterIntakeType = 'water_intake';
  static const String moodType = 'mood';
  static const String heartRateType = 'heart_rate';
  static const String spo2Type = 'spo2';

  // Default Values
  static const int defaultStepGoal = 10000;
  static const int defaultWaterGoal = 8; // glasses
  static const int defaultSleepGoal = 8; // hours

  // Gamification
  static const Map<String, int> badgeThresholds = {
    'step_walker': 5000,
    'step_runner': 10000,
    'step_marathon': 20000,
    'health_champion': 30, // days of complete tracking
    'coach_connected': 1, // connected to a coach
  };

  // User Roles
  static const String userRole = 'user';
  static const String coachRole = 'coach';

  // Permissions
  static const List<String> requiredPermissions = [
    'activity_recognition',
    'location',
    'notification',
  ];

  // Notification Channels
  static const String generalNotificationChannel = 'general';
  static const String healthReminderChannel = 'health_reminders';
  static const String coachMessageChannel = 'coach_messages';

  // Privacy and Security
  static const int sessionTimeoutMinutes = 30;
  static const int maxLoginAttempts = 5;
  static const int passwordMinLength = 8;

  // Chart Colors
  static const List<String> chartColors = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
    '#DDA0DD', '#98D8C8', '#F7DC6F', '#BB8FCE', '#85C1E9'
  ];

  // Health Data Sharing Types
  static const List<String> shareableDataTypes = [
    stepsType,
    weightType,
    bloodPressureType,
    sleepType,
    waterIntakeType,
    moodType,
    heartRateType,
    spo2Type,
  ];
}
