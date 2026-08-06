import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

class Team extends Equatable {
  Team({
    required this.id,
    required String organizationId,
    required this.name,
    this.clubId,
    this.categoryId,
    this.logoUrl,
    this.shortName,
    this.branch,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
  }

  final String id;
  final String name;
  final String? clubId;
  final String? categoryId;
  final String? logoUrl;
  final String? shortName;
  final String? branch;
  final String organizationId;

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      clubId: json['clubId']?.toString(),
      categoryId: json['categoryId']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      shortName: json['shortName']?.toString(),
      branch: json['branch']?.toString(),
      organizationId: organizationIdFromJson(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'clubId': clubId,
      'categoryId': categoryId,
      'logoUrl': logoUrl,
      'shortName': shortName,
      'branch': branch,
      'organizationId': organizationId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    clubId,
    categoryId,
    logoUrl,
    shortName,
    branch,
    organizationId,
  ];
}
