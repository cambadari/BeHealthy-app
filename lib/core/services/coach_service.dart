import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../../shared/models/coach_model.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/health_data_model.dart';
import 'firebase_service.dart';

class CoachService {
  static final CoachService _instance = CoachService._internal();
  factory CoachService() => _instance;
  CoachService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final Uuid _uuid = const Uuid();

  // Link a user to a coach
  Future<bool> linkUserToCoach(String coachId, String userId) async {
    try {
      // Create coach-client relationship
      final relationship = CoachClientRelationship(
        id: _uuid.v4(),
        coachId: coachId,
        clientId: userId,
        startDate: DateTime.now(),
        isActive: true,
        sharedDataTypes: [AppConstants.stepsType], // Default to sharing steps
      );

      await _firebaseService.createDocument(
        AppConstants.coachClientCollection,
        relationship.id,
        relationship.toJson(),
      );

      // Update user's coach list
      await _firebaseService.firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'coachIds': FieldValue.arrayUnion([coachId]),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update coach's client list
      await _firebaseService.firestore
          .collection(AppConstants.coachesCollection)
          .doc(coachId)
          .update({
        'clientIds': FieldValue.arrayUnion([userId]),
        'totalClients': FieldValue.increment(1),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Link user to coach error: $e');
      return false;
    }
  }

  // Unlink a user from a coach
  Future<bool> unlinkUserFromCoach(String coachId, String userId) async {
    try {
      // Find and deactivate the relationship
      final relationshipQuery = await _firebaseService.firestore
          .collection(AppConstants.coachClientCollection)
          .where('coachId', isEqualTo: coachId)
          .where('clientId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .get();

      for (var doc in relationshipQuery.docs) {
        await doc.reference.update({
          'isActive': false,
          'endDate': DateTime.now().toIso8601String(),
        });
      }

      // Update user's coach list
      await _firebaseService.firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'coachIds': FieldValue.arrayRemove([coachId]),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update coach's client list
      await _firebaseService.firestore
          .collection(AppConstants.coachesCollection)
          .doc(coachId)
          .update({
        'clientIds': FieldValue.arrayRemove([userId]),
        'totalClients': FieldValue.increment(-1),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      return true;
    } catch (e) {
      print('Unlink user from coach error: $e');
      return false;
    }
  }

  // Get coach's clients
  Future<List<UserModel>> getCoachClients(String coachId) async {
    try {
      final relationshipQuery = await _firebaseService.firestore
          .collection(AppConstants.coachClientCollection)
          .where('coachId', isEqualTo: coachId)
          .where('isActive', isEqualTo: true)
          .get();

      List<UserModel> clients = [];
      
      for (var doc in relationshipQuery.docs) {
        final relationship = CoachClientRelationship.fromJson(doc.data());
        final userDoc = await _firebaseService.getDocument(
          AppConstants.usersCollection,
          relationship.clientId,
        );
        
        if (userDoc.exists) {
          clients.add(UserModel.fromJson(userDoc.data() as Map<String, dynamic>));
        }
      }

      return clients;
    } catch (e) {
      print('Get coach clients error: $e');
      return [];
    }
  }

  // Get client's shared health data for coach
  Future<List<HealthDataModel>> getClientHealthData(
    String coachId,
    String clientId,
    String dataType,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Check if coach has access to this client's data
      final hasAccess = await _checkCoachAccess(coachId, clientId, dataType);
      if (!hasAccess) {
        throw Exception('Coach does not have access to this client\'s data');
      }

      final querySnapshot = await _firebaseService.firestore
          .collection('shared_health_data')
          .where('coachId', isEqualTo: coachId)
          .where('userId', isEqualTo: clientId)
          .where('dataType', isEqualTo: dataType)
          .where('timestamp', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('timestamp', isLessThanOrEqualTo: endDate.toIso8601String())
          .orderBy('timestamp', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => HealthDataModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      print('Get client health data error: $e');
      return [];
    }
  }

  // Check if coach has access to client's specific data type
  Future<bool> _checkCoachAccess(String coachId, String clientId, String dataType) async {
    try {
      final relationshipQuery = await _firebaseService.firestore
          .collection(AppConstants.coachClientCollection)
          .where('coachId', isEqualTo: coachId)
          .where('clientId', isEqualTo: clientId)
          .where('isActive', isEqualTo: true)
          .get();

      if (relationshipQuery.docs.isEmpty) return false;

      final relationship = CoachClientRelationship.fromJson(
        relationshipQuery.docs.first.data(),
      );

      return relationship.sharedDataTypes.contains(dataType);
    } catch (e) {
      print('Check coach access error: $e');
      return false;
    }
  }

  // Update data sharing preferences
  Future<bool> updateDataSharingPreferences(
    String coachId,
    String clientId,
    List<String> sharedDataTypes,
  ) async {
    try {
      final relationshipQuery = await _firebaseService.firestore
          .collection(AppConstants.coachClientCollection)
          .where('coachId', isEqualTo: coachId)
          .where('clientId', isEqualTo: clientId)
          .where('isActive', isEqualTo: true)
          .get();

      if (relationshipQuery.docs.isEmpty) return false;

      await relationshipQuery.docs.first.reference.update({
        'sharedDataTypes': sharedDataTypes,
      });

      return true;
    } catch (e) {
      print('Update data sharing preferences error: $e');
      return false;
    }
  }

  // Get available coaches (for user to browse and connect)
  Future<List<CoachModel>> getAvailableCoaches({
    String? specialization,
    int limit = 20,
  }) async {
    try {
      Query query = _firebaseService.firestore
          .collection(AppConstants.coachesCollection)
          .where('isVerified', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(limit);

      if (specialization != null) {
        query = query.where('profile.specializations', arrayContains: specialization);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => CoachModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Get available coaches error: $e');
      return [];
    }
  }

  // Get client's step history for coach dashboard
  Future<Map<DateTime, int>> getClientStepHistory(
    String coachId,
    String clientId,
    int days,
  ) async {
    try {
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));

      final stepData = await getClientHealthData(
        coachId,
        clientId,
        AppConstants.stepsType,
        startDate,
        endDate,
      );

      Map<DateTime, int> stepHistory = {};
      
      for (var data in stepData) {
        if (data is StepDataModel) {
          final date = DateTime(
            data.timestamp.year,
            data.timestamp.month,
            data.timestamp.day,
          );
          stepHistory[date] = data.steps;
        }
      }

      return stepHistory;
    } catch (e) {
      print('Get client step history error: $e');
      return {};
    }
  }

  // Send notification to coach about client's progress
  Future<void> notifyCoachAboutProgress(
    String coachId,
    String clientId,
    String message,
  ) async {
    try {
      await _firebaseService.createDocument(
        AppConstants.notificationsCollection,
        _uuid.v4(),
        {
          'id': _uuid.v4(),
          'recipientId': coachId,
          'senderId': clientId,
          'type': 'progress_update',
          'title': 'Client Progress Update',
          'message': message,
          'timestamp': DateTime.now().toIso8601String(),
          'isRead': false,
        },
      );
    } catch (e) {
      print('Notify coach about progress error: $e');
    }
  }
}
