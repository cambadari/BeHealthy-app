import 'dart:io';
import 'package:health/health.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import '../../shared/models/health_data_model.dart';
import 'firebase_service.dart';
import 'offline_sync_service.dart';

class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  Health health = Health();
  Stream<StepCount>? _stepCountStream;
  Stream<PedestrianStatus>? _pedestrianStatusStream;
  final FirebaseService _firebaseService = FirebaseService();
  final OfflineSyncService _offlineSyncService = OfflineSyncService();
  final Uuid _uuid = const Uuid();

  // Health data types we want to access
  static const List<HealthDataType> types = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
    HealthDataType.WEIGHT,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.WATER,
  ];

  // Permissions for iOS HealthKit and Android Health Connect
  static const List<HealthDataAccess> permissions = [
    HealthDataAccess.READ,
    HealthDataAccess.READ,
    HealthDataAccess.READ,
    HealthDataAccess.READ,
    HealthDataAccess.READ_WRITE,
    HealthDataAccess.READ,
    HealthDataAccess.READ_WRITE,
  ];

  // Initialize health service
  Future<bool> initialize() async {
    try {
      // Request permissions
      bool authorized = await requestPermissions();
      if (!authorized) {
        print('Health permissions not granted');
        return false;
      }

      // Initialize step counter stream
      await _initializeStepCounter();
      
      return true;
    } catch (e) {
      print('Health service initialization error: $e');
      return false;
    }
  }

  // Request health permissions
  Future<bool> requestPermissions() async {
    try {
      // Request activity recognition permission first
      if (Platform.isAndroid) {
        var status = await Permission.activityRecognition.request();
        if (!status.isGranted) {
          return false;
        }
      }

      // Request health data permissions
      bool authorized = await health.requestAuthorization(types, permissions: permissions);
      return authorized;
    } catch (e) {
      print('Permission request error: $e');
      return false;
    }
  }

  // Initialize step counter
  Future<void> _initializeStepCounter() async {
    try {
      _stepCountStream = Pedometer.stepCountStream;
      _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    } catch (e) {
      print('Step counter initialization error: $e');
    }
  }

  // Get step count stream
  Stream<StepCount>? get stepCountStream => _stepCountStream;

  // Get pedestrian status stream
  Stream<PedestrianStatus>? get pedestrianStatusStream => _pedestrianStatusStream;

  // Get health data for a specific type and date range
  Future<List<HealthDataPoint>> getHealthData(
    HealthDataType type,
    DateTime startTime,
    DateTime endTime,
  ) async {
    try {
      List<HealthDataPoint> healthData = await health.getHealthDataFromTypes(
        types: [type],
        startTime: startTime,
        endTime: endTime,
      );
      return healthData;
    } catch (e) {
      print('Get health data error: $e');
      return [];
    }
  }

  // Get steps for a specific date
  Future<int> getStepsForDate(DateTime date) async {
    try {
      DateTime startOfDay = DateTime(date.year, date.month, date.day);
      DateTime endOfDay = startOfDay.add(const Duration(days: 1));

      List<HealthDataPoint> healthData = await getHealthData(
        HealthDataType.STEPS,
        startOfDay,
        endOfDay,
      );

      int totalSteps = 0;
      for (var point in healthData) {
        if (point.value is NumericHealthValue) {
          totalSteps += (point.value as NumericHealthValue).numericValue.toInt();
        }
      }

      return totalSteps;
    } catch (e) {
      print('Get steps error: $e');
      return 0;
    }
  }

  // Get heart rate data
  Future<List<double>> getHeartRateData(DateTime startTime, DateTime endTime) async {
    try {
      List<HealthDataPoint> healthData = await getHealthData(
        HealthDataType.HEART_RATE,
        startTime,
        endTime,
      );

      List<double> heartRates = [];
      for (var point in healthData) {
        if (point.value is NumericHealthValue) {
          heartRates.add((point.value as NumericHealthValue).numericValue.toDouble());
        }
      }

      return heartRates;
    } catch (e) {
      print('Get heart rate error: $e');
      return [];
    }
  }

  // Write weight data
  Future<bool> writeWeightData(double weight, DateTime timestamp) async {
    try {
      bool success = await health.writeHealthData(
        value: weight,
        type: HealthDataType.WEIGHT,
        startTime: timestamp,
        endTime: timestamp,
      );
      return success;
    } catch (e) {
      print('Write weight data error: $e');
      return false;
    }
  }

  // Write water intake data
  Future<bool> writeWaterIntakeData(double amount, DateTime timestamp) async {
    try {
      bool success = await health.writeHealthData(
        value: amount,
        type: HealthDataType.WATER,
        startTime: timestamp,
        endTime: timestamp,
      );
      return success;
    } catch (e) {
      print('Write water intake error: $e');
      return false;
    }
  }

  // Get sleep data
  Future<List<HealthDataPoint>> getSleepData(DateTime startTime, DateTime endTime) async {
    try {
      List<HealthDataPoint> healthData = await getHealthData(
        HealthDataType.SLEEP_ASLEEP,
        startTime,
        endTime,
      );
      return healthData;
    } catch (e) {
      print('Get sleep data error: $e');
      return [];
    }
  }

  // Get blood pressure data
  Future<Map<String, List<double>>> getBloodPressureData(DateTime startTime, DateTime endTime) async {
    try {
      List<HealthDataPoint> systolicData = await getHealthData(
        HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
        startTime,
        endTime,
      );

      List<HealthDataPoint> diastolicData = await getHealthData(
        HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
        startTime,
        endTime,
      );

      List<double> systolic = [];
      List<double> diastolic = [];

      for (var point in systolicData) {
        if (point.value is NumericHealthValue) {
          systolic.add((point.value as NumericHealthValue).numericValue.toDouble());
        }
      }

      for (var point in diastolicData) {
        if (point.value is NumericHealthValue) {
          diastolic.add((point.value as NumericHealthValue).numericValue.toDouble());
        }
      }

      return {
        'systolic': systolic,
        'diastolic': diastolic,
      };
    } catch (e) {
      print('Get blood pressure error: $e');
      return {'systolic': [], 'diastolic': []};
    }
  }

  // Check if health data is available
  Future<bool> isHealthDataAvailable() async {
    try {
      return await health.isDataTypeAvailable(HealthDataType.STEPS);
    } catch (e) {
      print('Health data availability check error: $e');
      return false;
    }
  }

  // Sync step data to Firestore with offline support
  Future<void> syncStepDataToFirestore(int steps, DateTime date) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final stepData = StepDataModel(
        id: _uuid.v4(),
        userId: user.uid,
        timestamp: date,
        steps: steps,
        source: Platform.isIOS ? 'HealthKit' : 'Google Fit',
      );

      // Use offline sync service for automatic online/offline handling
      await _offlineSyncService.storeHealthDataWithSync(stepData);

      // Share with coaches if enabled (only if online)
      if (await _offlineSyncService.isOnline()) {
        await _shareStepDataWithCoaches(stepData);
      }
    } catch (e) {
      print('Sync step data error: $e');
    }
  }

  // Share step data with linked coaches
  Future<void> _shareStepDataWithCoaches(StepDataModel stepData) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Get user preferences to check if coach sharing is enabled
      final userDoc = await _firebaseService.getDocument(
        AppConstants.usersCollection,
        user.uid,
      );

      if (!userDoc.exists) return;

      final userData = userDoc.data() as Map<String, dynamic>;
      final preferences = userData['preferences'] as Map<String, dynamic>?;
      final shareWithCoach = preferences?['dataShareWithCoach'] ?? false;
      final sharedDataTypes = List<String>.from(preferences?['sharedDataTypes'] ?? []);

      if (!shareWithCoach || !sharedDataTypes.contains(AppConstants.stepsType)) {
        return;
      }

      // Get linked coaches
      final coachIds = List<String>.from(userData['coachIds'] ?? []);

      for (String coachId in coachIds) {
        // Create a shared data entry for each coach
        await _firebaseService.createDocument(
          'shared_health_data',
          '${stepData.id}_$coachId',
          {
            ...stepData.toJson(),
            'coachId': coachId,
            'sharedAt': DateTime.now().toIso8601String(),
            'dataType': AppConstants.stepsType,
          },
        );
      }
    } catch (e) {
      print('Share step data with coaches error: $e');
    }
  }

  // Get step data from Firestore for a date range
  Future<List<StepDataModel>> getStepDataFromFirestore(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return [];

      final querySnapshot = await _firebaseService.firestore
          .collection(AppConstants.healthDataCollection)
          .where('userId', isEqualTo: user.uid)
          .where('type', isEqualTo: AppConstants.stepsType)
          .where('timestamp', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('timestamp', isLessThanOrEqualTo: endDate.toIso8601String())
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => StepDataModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      print('Get step data from Firestore error: $e');
      return [];
    }
  }

  // Sync today's steps automatically
  Future<void> syncTodaysSteps() async {
    try {
      final today = DateTime.now();
      final todaySteps = await getStepsForDate(today);

      if (todaySteps > 0) {
        await syncStepDataToFirestore(todaySteps, today);
      }
    } catch (e) {
      print('Sync today\'s steps error: $e');
    }
  }

  // Start automatic step sync (call this when app starts)
  void startAutomaticSync() {
    // Start offline sync service
    _offlineSyncService.startAutoSync();

    // Sync steps every hour
    Stream.periodic(const Duration(hours: 1)).listen((_) {
      syncTodaysSteps();
    });

    // Listen to step count changes and sync immediately
    _stepCountStream?.listen((stepCount) {
      final today = DateTime.now();
      syncStepDataToFirestore(stepCount.steps, today);
    });
  }

  // Get offline cached step data
  Future<List<StepDataModel>> getOfflineStepData() async {
    try {
      final offlineData = await _offlineSyncService.getOfflineHealthData();
      return offlineData.whereType<StepDataModel>().toList();
    } catch (e) {
      print('Error getting offline step data: $e');
      return [];
    }
  }

  // Sync offline data when back online
  Future<bool> syncOfflineData() async {
    try {
      return await _offlineSyncService.syncOfflineData();
    } catch (e) {
      print('Sync offline data error: $e');
      return false;
    }
  }

  // Get sync status
  Future<Map<String, dynamic>> getSyncStatus() async {
    return await _offlineSyncService.getSyncStatus();
  }

  // Force sync offline data
  Future<bool> forceSyncOfflineData() async {
    try {
      return await _offlineSyncService.forceSyncOfflineData();
    } catch (e) {
      print('Force sync error: $e');
      return false;
    }
  }
}
