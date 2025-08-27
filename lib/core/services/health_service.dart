import 'dart:io';
import 'package:health/health.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';

class HealthService {
  static final HealthService _instance = HealthService._internal();
  factory HealthService() => _instance;
  HealthService._internal();

  Health health = Health();
  Stream<StepCount>? _stepCountStream;
  Stream<PedestrianStatus>? _pedestrianStatusStream;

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
}
