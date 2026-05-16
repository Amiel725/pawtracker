import 'package:equatable/equatable.dart';

class Pet extends Equatable {
  final String id;
  final String name;
  final String type;
  final String breed;
  final String gender;
  final int ageYears;
  final int ageMonths;
  final double weightKg;
  final String? imageUrl;
  final String? notes;
  final List<VetVisit> vetVisits;
  final List<FeedingSchedule> feedingSchedules;
  final DateTime createdAt;

  const Pet({
    required this.id,
    required this.name,
    required this.type,
    required this.breed,
    required this.gender,
    required this.ageYears,
    required this.ageMonths,
    required this.weightKg,
    this.imageUrl,
    this.notes,
    required this.vetVisits,
    required this.feedingSchedules,
    required this.createdAt,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      breed: json['breed'] as String,
      gender: json['gender'] as String,
      ageYears: json['ageYears'] as int,
      ageMonths: json['ageMonths'] as int,
      weightKg: (json['weightKg'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String?,
      notes: json['notes'] as String?,
      vetVisits: (json['vetVisits'] as List<dynamic>? ?? [])
          .map((e) => VetVisit.fromJson(e as Map<String, dynamic>))
          .toList(),
      feedingSchedules: (json['feedingSchedules'] as List<dynamic>? ?? [])
          .map((e) => FeedingSchedule.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'breed': breed,
        'gender': gender,
        'ageYears': ageYears,
        'ageMonths': ageMonths,
        'weightKg': weightKg,
        'imageUrl': imageUrl,
        'notes': notes,
        'vetVisits': vetVisits.map((v) => v.toJson()).toList(),
        'feedingSchedules': feedingSchedules.map((f) => f.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  Pet copyWith({
    String? id, String? name, String? type, String? breed,
    String? gender, int? ageYears, int? ageMonths, double? weightKg,
    String? imageUrl, String? notes,
    List<VetVisit>? vetVisits,
    List<FeedingSchedule>? feedingSchedules,
    DateTime? createdAt,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      ageYears: ageYears ?? this.ageYears,
      ageMonths: ageMonths ?? this.ageMonths,
      weightKg: weightKg ?? this.weightKg,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      vetVisits: vetVisits ?? this.vetVisits,
      feedingSchedules: feedingSchedules ?? this.feedingSchedules,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get ageDisplay {
    if (ageYears == 0) return '$ageMonths months';
    if (ageMonths == 0) return '$ageYears years';
    return '$ageYears yr $ageMonths mo';
  }

  @override
  List<Object?> get props => [id, name, type, breed, gender, ageYears, ageMonths, weightKg, imageUrl, notes, vetVisits, feedingSchedules, createdAt];
}

class VetVisit extends Equatable {
  final String id;
  final String reason;
  final DateTime date;
  final String? notes;
  final String? vetName;

  const VetVisit({
    required this.id,
    required this.reason,
    required this.date,
    this.notes,
    this.vetName,
  });

  factory VetVisit.fromJson(Map<String, dynamic> json) => VetVisit(
        id: json['id'] as String,
        reason: json['reason'] as String,
        date: DateTime.parse(json['date'] as String),
        notes: json['notes'] as String?,
        vetName: json['vetName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reason': reason,
        'date': date.toIso8601String(),
        'notes': notes,
        'vetName': vetName,
      };

  @override
  List<Object?> get props => [id, reason, date, notes, vetName];
}

class FeedingSchedule extends Equatable {
  final String id;
  final String foodType;
  final String time;
  final String amount;

  const FeedingSchedule({
    required this.id,
    required this.foodType,
    required this.time,
    required this.amount,
  });

  factory FeedingSchedule.fromJson(Map<String, dynamic> json) => FeedingSchedule(
        id: json['id'] as String,
        foodType: json['foodType'] as String,
        time: json['time'] as String,
        amount: json['amount'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'foodType': foodType,
        'time': time,
        'amount': amount,
      };

  @override
  List<Object?> get props => [id, foodType, time, amount];
}