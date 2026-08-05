import 'package:equatable/equatable.dart';

class Team extends Equatable {
  const Team({
    required this.id,
    required this.organizationId,
    required this.name,
    this.clubId,
    this.categoryId,
    this.logoUrl,
    this.shortName,
    this.branch,
  }) : assert(id != ''),
       assert(organizationId != '');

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
      organizationId: json['organizationId']?.toString() ?? '',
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
