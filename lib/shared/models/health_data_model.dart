import 'package:json_annotation/json_annotation.dart';

part 'health_data_model.g.dart';

@JsonSerializable()
class HealthDataModel {
  final String id;
  final String userId;
  final String type;
  final double value;
  final String? unit;
  final DateTime timestamp;
  final String? source;
  final Map<String, dynamic>? metadata;

  const HealthDataModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.value,
    this.unit,
    required this.timestamp,
    this.source,
    this.metadata,
  });

  factory HealthDataModel.fromJson(Map<String, dynamic> json) =>
      _$HealthDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$HealthDataModelToJson(this);

  HealthDataModel copyWith({
    String? id,
    String? userId,
    String? type,
    double? value,
    String? unit,
    DateTime? timestamp,
    String? source,
    Map<String, dynamic>? metadata,
  }) {
    return HealthDataModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      timestamp: timestamp ?? this.timestamp,
      source: source ?? this.source,
      metadata: metadata ?? this.metadata,
    );
  }
}

@JsonSerializable()
class StepDataModel extends HealthDataModel {
  final int steps;

  const StepDataModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.steps,
    String? source,
  }) : super(
          id: id,
          userId: userId,
          type: 'steps',
          value: steps.toDouble(),
          unit: 'count',
          timestamp: timestamp,
          source: source,
        );

  factory StepDataModel.fromJson(Map<String, dynamic> json) =>
      _$StepDataModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$StepDataModelToJson(this);
}

@JsonSerializable()
class WeightDataModel extends HealthDataModel {
  final double weight;

  const WeightDataModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.weight,
    String? source,
  }) : super(
          id: id,
          userId: userId,
          type: 'weight',
          value: weight,
          unit: 'kg',
          timestamp: timestamp,
          source: source,
        );

  factory WeightDataModel.fromJson(Map<String, dynamic> json) =>
      _$WeightDataModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$WeightDataModelToJson(this);
}

@JsonSerializable()
class BloodPressureDataModel extends HealthDataModel {
  final int systolic;
  final int diastolic;

  const BloodPressureDataModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.systolic,
    required this.diastolic,
    String? source,
  }) : super(
          id: id,
          userId: userId,
          type: 'blood_pressure',
          value: systolic.toDouble(),
          unit: 'mmHg',
          timestamp: timestamp,
          source: source,
          metadata: {'diastolic': diastolic},
        );

  factory BloodPressureDataModel.fromJson(Map<String, dynamic> json) =>
      _$BloodPressureDataModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$BloodPressureDataModelToJson(this);
}

@JsonSerializable()
class SleepDataModel extends HealthDataModel {
  final double hours;
  final String? quality;

  const SleepDataModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.hours,
    this.quality,
    String? source,
  }) : super(
          id: id,
          userId: userId,
          type: 'sleep',
          value: hours,
          unit: 'hours',
          timestamp: timestamp,
          source: source,
          metadata: quality != null ? {'quality': quality} : null,
        );

  factory SleepDataModel.fromJson(Map<String, dynamic> json) =>
      _$SleepDataModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$SleepDataModelToJson(this);
}

@JsonSerializable()
class MoodDataModel extends HealthDataModel {
  final int moodScore; // 1-10 scale
  final String? notes;

  const MoodDataModel({
    required String id,
    required String userId,
    required DateTime timestamp,
    required this.moodScore,
    this.notes,
  }) : super(
          id: id,
          userId: userId,
          type: 'mood',
          value: moodScore.toDouble(),
          unit: 'score',
          timestamp: timestamp,
          metadata: notes != null ? {'notes': notes} : null,
        );

  factory MoodDataModel.fromJson(Map<String, dynamic> json) =>
      _$MoodDataModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$MoodDataModelToJson(this);
}
