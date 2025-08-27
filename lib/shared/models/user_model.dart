import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserProfile profile;
  final UserPreferences preferences;
  final List<String> coachIds;
  final String role; // 'user' or 'coach'
  final bool isActive;

  const UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.profile,
    required this.preferences,
    this.coachIds = const [],
    this.role = 'user',
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserProfile? profile,
    UserPreferences? preferences,
    List<String>? coachIds,
    String? role,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profile: profile ?? this.profile,
      preferences: preferences ?? this.preferences,
      coachIds: coachIds ?? this.coachIds,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}

@JsonSerializable()
class UserProfile {
  final String? firstName;
  final String? lastName;
  final DateTime? dateOfBirth;
  final String? gender;
  final double? height; // in cm
  final double? weight; // in kg
  final String? activityLevel;
  final List<String>? healthConditions;
  final List<String>? medications;
  final List<String>? allergies;

  const UserProfile({
    this.firstName,
    this.lastName,
    this.dateOfBirth,
    this.gender,
    this.height,
    this.weight,
    this.activityLevel,
    this.healthConditions,
    this.medications,
    this.allergies,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? gender,
    double? height,
    double? weight,
    String? activityLevel,
    List<String>? healthConditions,
    List<String>? medications,
    List<String>? allergies,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      activityLevel: activityLevel ?? this.activityLevel,
      healthConditions: healthConditions ?? this.healthConditions,
      medications: medications ?? this.medications,
      allergies: allergies ?? this.allergies,
    );
  }
}

@JsonSerializable()
class UserPreferences {
  final int stepGoal;
  final int waterGoal;
  final int sleepGoal;
  final bool notificationsEnabled;
  final bool dataShareWithCoach;
  final List<String> sharedDataTypes;
  final String units; // 'metric' or 'imperial'
  final String theme; // 'light', 'dark', 'system'

  const UserPreferences({
    this.stepGoal = 10000,
    this.waterGoal = 8,
    this.sleepGoal = 8,
    this.notificationsEnabled = true,
    this.dataShareWithCoach = false,
    this.sharedDataTypes = const [],
    this.units = 'metric',
    this.theme = 'system',
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);

  UserPreferences copyWith({
    int? stepGoal,
    int? waterGoal,
    int? sleepGoal,
    bool? notificationsEnabled,
    bool? dataShareWithCoach,
    List<String>? sharedDataTypes,
    String? units,
    String? theme,
  }) {
    return UserPreferences(
      stepGoal: stepGoal ?? this.stepGoal,
      waterGoal: waterGoal ?? this.waterGoal,
      sleepGoal: sleepGoal ?? this.sleepGoal,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dataShareWithCoach: dataShareWithCoach ?? this.dataShareWithCoach,
      sharedDataTypes: sharedDataTypes ?? this.sharedDataTypes,
      units: units ?? this.units,
      theme: theme ?? this.theme,
    );
  }
}
