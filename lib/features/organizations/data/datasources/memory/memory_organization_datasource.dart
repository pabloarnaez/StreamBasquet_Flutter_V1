import 'dart:collection';

import '../../../domain/entities/organization.dart';

/// Datasource en memoria de organizaciones (testable, con copias defensivas).
class MemoryOrganizationDatasource {
  final List<Organization> _organizations = [];

  UnmodifiableListView<Organization> getAll() {
    return UnmodifiableListView(_organizations.toList());
  }

  Organization? getById(String id) {
    for (final organization in _organizations) {
      if (organization.id == id) return organization;
    }
    return null;
  }

  Organization? getBySlug(String slug) {
    final normalized = slug.trim().toLowerCase();
    for (final organization in _organizations) {
      if (organization.slug.toLowerCase() == normalized) return organization;
    }
    return null;
  }

  void save(Organization organization) {
    final index = _organizations.indexWhere((o) => o.id == organization.id);
    if (index >= 0) {
      _organizations[index] = organization;
    } else {
      _organizations.add(organization);
    }
  }

  void seed(List<Organization> organizations) {
    for (final organization in organizations) {
      if (getById(organization.id) == null) {
        _organizations.add(organization);
      }
    }
  }

  void clear() => _organizations.clear();

  List<Organization> snapshot() => List.of(_organizations);

  void restore(List<Organization> snapshot) {
    _organizations
      ..clear()
      ..addAll(snapshot);
  }
}
