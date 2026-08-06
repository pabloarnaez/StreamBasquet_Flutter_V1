import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

class Category extends Equatable {
  Category({
    required this.id,
    required String organizationId,
    required this.clubId,
    required this.name,
    this.gender,
    this.ageMin,
    this.ageMax,
    this.displayOrder,
    this.isActive = true,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
  }

  final String id;
  final String clubId;
  final String name;
  final String? gender;
  final int? ageMin;
  final int? ageMax;
  final int? displayOrder;
  final bool isActive;
  final String organizationId;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id']?.toString() ?? '',
      clubId: json['clubId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      gender: json['gender']?.toString(),
      ageMin: json['ageMin'] as int?,
      ageMax: json['ageMax'] as int?,
      displayOrder: json['displayOrder'] as int?,
      isActive: json['isActive'] as bool? ?? true,
      organizationId: organizationIdFromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clubId': clubId,
      'name': name,
      'gender': gender,
      'ageMin': ageMin,
      'ageMax': ageMax,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'organizationId': organizationId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    clubId,
    name,
    gender,
    ageMin,
    ageMax,
    displayOrder,
    isActive,
    organizationId,
  ];
}
