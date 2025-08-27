import 'package:json_annotation/json_annotation.dart';

part 'coach_model.g.dart';

@JsonSerializable()
class CoachModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final CoachProfile profile;
  final List<String> clientIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerified;
  final double rating;
  final int totalClients;

  const CoachModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.profile,
    this.clientIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isVerified = false,
    this.rating = 0.0,
    this.totalClients = 0,
  });

  factory CoachModel.fromJson(Map<String, dynamic> json) =>
      _$CoachModelFromJson(json);

  Map<String, dynamic> toJson() => _$CoachModelToJson(this);

  CoachModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    CoachProfile? profile,
    List<String>? clientIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVerified,
    double? rating,
    int? totalClients,
  }) {
    return CoachModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      profile: profile ?? this.profile,
      clientIds: clientIds ?? this.clientIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      totalClients: totalClients ?? this.totalClients,
    );
  }
}

@JsonSerializable()
class CoachProfile {
  final String? firstName;
  final String? lastName;
  final String? bio;
  final List<String> specializations;
  final List<String> certifications;
  final int yearsOfExperience;
  final String? location;
  final List<String> languages;
  final String? timezone;

  const CoachProfile({
    this.firstName,
    this.lastName,
    this.bio,
    this.specializations = const [],
    this.certifications = const [],
    this.yearsOfExperience = 0,
    this.location,
    this.languages = const [],
    this.timezone,
  });

  factory CoachProfile.fromJson(Map<String, dynamic> json) =>
      _$CoachProfileFromJson(json);

  Map<String, dynamic> toJson() => _$CoachProfileToJson(this);

  CoachProfile copyWith({
    String? firstName,
    String? lastName,
    String? bio,
    List<String>? specializations,
    List<String>? certifications,
    int? yearsOfExperience,
    String? location,
    List<String>? languages,
    String? timezone,
  }) {
    return CoachProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      bio: bio ?? this.bio,
      specializations: specializations ?? this.specializations,
      certifications: certifications ?? this.certifications,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      location: location ?? this.location,
      languages: languages ?? this.languages,
      timezone: timezone ?? this.timezone,
    );
  }
}

@JsonSerializable()
class CoachClientRelationship {
  final String id;
  final String coachId;
  final String clientId;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final List<String> sharedDataTypes;
  final String? notes;
  final Map<String, dynamic>? goals;

  const CoachClientRelationship({
    required this.id,
    required this.coachId,
    required this.clientId,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.sharedDataTypes = const [],
    this.notes,
    this.goals,
  });

  factory CoachClientRelationship.fromJson(Map<String, dynamic> json) =>
      _$CoachClientRelationshipFromJson(json);

  Map<String, dynamic> toJson() => _$CoachClientRelationshipToJson(this);

  CoachClientRelationship copyWith({
    String? id,
    String? coachId,
    String? clientId,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    List<String>? sharedDataTypes,
    String? notes,
    Map<String, dynamic>? goals,
  }) {
    return CoachClientRelationship(
      id: id ?? this.id,
      coachId: coachId ?? this.coachId,
      clientId: clientId ?? this.clientId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      sharedDataTypes: sharedDataTypes ?? this.sharedDataTypes,
      notes: notes ?? this.notes,
      goals: goals ?? this.goals,
    );
  }
}
