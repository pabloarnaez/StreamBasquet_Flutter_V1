import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

class Person extends Equatable {
  Person({
    required this.id,
    required String organizationId,
    required this.firstName,
    required this.lastName,
    this.birthDate,
    this.document,
    this.nationality,
    this.gender,
    this.photoUrl,
    this.isActive = true,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
  }

  final String id;
  final String firstName;
  final String lastName;
  final DateTime? birthDate;
  final String? document;
  final String? nationality;
  final String? gender;
  final String? photoUrl;
  final bool isActive;
  final String organizationId;

  String get fullName => '$firstName $lastName';

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      birthDate:
          json['birthDate'] != null
              ? DateTime.tryParse(json['birthDate'].toString())
              : null,
      document: json['document']?.toString(),
      nationality: json['nationality']?.toString(),
      gender: json['gender']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
      organizationId: organizationIdFromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'birthDate': birthDate?.toIso8601String(),
      'document': document,
      'nationality': nationality,
      'gender': gender,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'organizationId': organizationId,
    };
  }

  Person copyWith({
    String? id,
    String? firstName,
    String? lastName,
    DateTime? birthDate,
    String? document,
    String? nationality,
    String? gender,
    String? photoUrl,
    bool? isActive,
  }) {
    return Person(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      birthDate: birthDate ?? this.birthDate,
      document: document ?? this.document,
      nationality: nationality ?? this.nationality,
      gender: gender ?? this.gender,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      organizationId: organizationId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    birthDate,
    document,
    nationality,
    gender,
    photoUrl,
    isActive,
    organizationId,
  ];
}
