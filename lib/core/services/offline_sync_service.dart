import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../../shared/models/health_data_model.dart';
import 'firebase_service.dart';

class OfflineSyncService {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final Connectivity _connectivity = Connectivity();
  final Uuid _uuid = const Uuid();

  static const String _offlineDataKey = 'offline_health_data';
  static const String _pendingSyncKey = 'pending_sync_data';
  static const String _lastSyncKey = 'last_sync_timestamp';

  // Check if device is online
  Future<bool> isOnline() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return false;
      }
      
      // Additional check by trying to reach a reliable server
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Store health data offline
  Future<void> storeOfflineHealthData(HealthDataModel healthData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final offlineDataJson = prefs.getString(_offlineDataKey) ?? '[]';
      final offlineData = List<Map<String, dynamic>>.from(
        json.decode(offlineDataJson),
      );

      offlineData.add({
        ...healthData.toJson(),
        'offline_timestamp': DateTime.now().toIso8601String(),
        'sync_status': 'pending',
      });

      await prefs.setString(_offlineDataKey, json.encode(offlineData));
      print('Health data stored offline: ${healthData.id}');
    } catch (e) {
      print('Error storing offline health data: $e');
    }
  }

  // Get offline stored health data
  Future<List<HealthDataModel>> getOfflineHealthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final offlineDataJson = prefs.getString(_offlineDataKey) ?? '[]';
      final offlineData = List<Map<String, dynamic>>.from(
        json.decode(offlineDataJson),
      );

      return offlineData
          .map((data) => HealthDataModel.fromJson(data))
          .toList();
    } catch (e) {
      print('Error getting offline health data: $e');
      return [];
    }
  }

  // Store step data offline (specific for steps)
  Future<void> storeOfflineStepData(int steps, DateTime date) async {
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

      await storeOfflineHealthData(stepData);
    } catch (e) {
      print('Error storing offline step data: $e');
    }
  }

  // Sync all offline data to Firestore
  Future<bool> syncOfflineData() async {
    try {
      if (!await isOnline()) {
        print('Device is offline, cannot sync data');
        return false;
      }

      final offlineData = await getOfflineHealthData();
      if (offlineData.isEmpty) {
        print('No offline data to sync');
        return true;
      }

      int successCount = 0;
      int failureCount = 0;

      for (final healthData in offlineData) {
        try {
          // Determine the correct collection based on data type
          String collection = AppConstants.healthDataCollection;
          if (healthData is StepDataModel) {
            // Steps data goes to health_data collection
            collection = AppConstants.healthDataCollection;
          }

          await _firebaseService.createDocument(
            collection,
            healthData.id,
            healthData.toJson(),
          );

          successCount++;
          print('Synced offline data: ${healthData.id}');
        } catch (e) {
          failureCount++;
          print('Failed to sync offline data ${healthData.id}: $e');
        }
      }

      // Clear successfully synced data
      if (successCount > 0) {
        await _clearSyncedOfflineData(successCount);
        await _updateLastSyncTimestamp();
      }

      print('Sync completed: $successCount success, $failureCount failures');
      return failureCount == 0;
    } catch (e) {
      print('Error syncing offline data: $e');
      return false;
    }
  }

  // Clear synced offline data
  Future<void> _clearSyncedOfflineData(int syncedCount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final offlineDataJson = prefs.getString(_offlineDataKey) ?? '[]';
      final offlineData = List<Map<String, dynamic>>.from(
        json.decode(offlineDataJson),
      );

      // Remove the first 'syncedCount' items (assuming they were synced in order)
      if (syncedCount >= offlineData.length) {
        await prefs.remove(_offlineDataKey);
      } else {
        final remainingData = offlineData.sublist(syncedCount);
        await prefs.setString(_offlineDataKey, json.encode(remainingData));
      }
    } catch (e) {
      print('Error clearing synced offline data: $e');
    }
  }

  // Update last sync timestamp
  Future<void> _updateLastSyncTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastSyncKey, DateTime.now().toIso8601String());
    } catch (e) {
      print('Error updating last sync timestamp: $e');
    }
  }

  // Get last sync timestamp
  Future<DateTime?> getLastSyncTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncString = prefs.getString(_lastSyncKey);
      return lastSyncString != null ? DateTime.parse(lastSyncString) : null;
    } catch (e) {
      print('Error getting last sync timestamp: $e');
      return null;
    }
  }

  // Start automatic sync when online
  void startAutoSync() {
    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
      if (result != ConnectivityResult.none) {
        // Device came online, attempt to sync
        Future.delayed(const Duration(seconds: 2), () {
          syncOfflineData();
        });
      }
    });

    // Periodic sync every 5 minutes when online
    Stream.periodic(const Duration(minutes: 5)).listen((_) async {
      if (await isOnline()) {
        syncOfflineData();
      }
    });
  }

  // Get offline data count
  Future<int> getOfflineDataCount() async {
    try {
      final offlineData = await getOfflineHealthData();
      return offlineData.length;
    } catch (e) {
      return 0;
    }
  }

  // Force sync (for manual sync button)
  Future<bool> forceSyncOfflineData() async {
    try {
      if (!await isOnline()) {
        throw Exception('Device is offline');
      }

      return await syncOfflineData();
    } catch (e) {
      print('Force sync error: $e');
      rethrow;
    }
  }

  // Clear all offline data (for debugging or reset)
  Future<void> clearAllOfflineData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_offlineDataKey);
      await prefs.remove(_pendingSyncKey);
      print('All offline data cleared');
    } catch (e) {
      print('Error clearing offline data: $e');
    }
  }

  // Get sync status summary
  Future<Map<String, dynamic>> getSyncStatus() async {
    try {
      final isDeviceOnline = await isOnline();
      final offlineDataCount = await getOfflineDataCount();
      final lastSync = await getLastSyncTimestamp();

      return {
        'isOnline': isDeviceOnline,
        'offlineDataCount': offlineDataCount,
        'lastSyncTimestamp': lastSync?.toIso8601String(),
        'needsSync': offlineDataCount > 0,
      };
    } catch (e) {
      return {
        'isOnline': false,
        'offlineDataCount': 0,
        'lastSyncTimestamp': null,
        'needsSync': false,
        'error': e.toString(),
      };
    }
  }

  // Store data with automatic online/offline handling
  Future<void> storeHealthDataWithSync(HealthDataModel healthData) async {
    try {
      if (await isOnline()) {
        // Try to store online first
        try {
          await _firebaseService.createDocument(
            AppConstants.healthDataCollection,
            healthData.id,
            healthData.toJson(),
          );
          print('Health data stored online: ${healthData.id}');
        } catch (e) {
          // If online storage fails, store offline
          print('Online storage failed, storing offline: $e');
          await storeOfflineHealthData(healthData);
        }
      } else {
        // Store offline if device is offline
        await storeOfflineHealthData(healthData);
      }
    } catch (e) {
      print('Error storing health data with sync: $e');
    }
  }
}
