import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authorization/application/providers/authorization_providers.dart';
import '../../../organizations/domain/enums/organization_module.dart';

import '../../data/datasources/category_memory_data_source.dart';
import '../../data/datasources/club_memory_data_source.dart';
import '../../data/datasources/team_memory_data_source.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/club_repository_impl.dart';
import '../../data/repositories/team_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/team.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/club_repository.dart';
import '../../domain/repositories/team_repository.dart';

final clubRepositoryProvider = Provider<ClubRepository>((ref) {
  return ClubRepositoryImpl(dataSource: ClubMemoryDataSource());
});

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepositoryImpl(dataSource: TeamMemoryDataSource());
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(dataSource: CategoryMemoryDataSource());
});

class ClubListNotifier extends AsyncNotifier<List<Club>> {
  @override
  Future<List<Club>> build() async {
    requireActiveModule(ref, OrganizationModule.clubs);
    final organizationId = ref.watch(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    return ref
        .watch(clubRepositoryProvider)
        .getAllByOrganization(organizationId);
  }

  Future<Club> createClub(Club club) async {
    final repo = ref.read(clubRepositoryProvider);
    final created = await repo.create(_activeOrganizationId(), club);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateClub(Club club) async {
    final repo = ref.read(clubRepositoryProvider);
    await repo.update(_activeOrganizationId(), club);
    ref.invalidateSelf();
  }

  Future<void> deleteClub(String id) async {
    final repo = ref.read(clubRepositoryProvider);
    await repo.delete(_activeOrganizationId(), id);
    ref.invalidateSelf();
  }

  String _activeOrganizationId() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final clubListProvider = AsyncNotifierProvider<ClubListNotifier, List<Club>>(
  ClubListNotifier.new,
);

class TeamListNotifier extends AsyncNotifier<List<Team>> {
  @override
  Future<List<Team>> build() async {
    requireActiveModule(ref, OrganizationModule.teams);
    final organizationId = ref.watch(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    return ref
        .watch(teamRepositoryProvider)
        .getAllByOrganization(organizationId);
  }

  Future<Team> createTeam(Team team) async {
    final repo = ref.read(teamRepositoryProvider);
    final created = await repo.create(_activeOrganizationId(), team);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateTeam(Team team) async {
    final repo = ref.read(teamRepositoryProvider);
    await repo.update(_activeOrganizationId(), team);
    ref.invalidateSelf();
  }

  Future<void> deleteTeam(String id) async {
    final repo = ref.read(teamRepositoryProvider);
    await repo.delete(_activeOrganizationId(), id);
    ref.invalidateSelf();
  }

  String _activeOrganizationId() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final teamListProvider = AsyncNotifierProvider<TeamListNotifier, List<Team>>(
  TeamListNotifier.new,
);

class CategoryListNotifier extends AsyncNotifier<List<Category>> {
  @override
  Future<List<Category>> build() async {
    requireActiveModule(ref, OrganizationModule.clubs);
    final organizationId = ref.watch(activeOrganizationIdProvider);
    if (organizationId == null) throw StateError('Tenant activo requerido.');
    return ref
        .watch(categoryRepositoryProvider)
        .getAllByOrganization(organizationId);
  }

  Future<Category> createCategory(Category category) async {
    final repo = ref.read(categoryRepositoryProvider);
    final created = await repo.create(_activeOrganizationId(), category);
    ref.invalidateSelf();
    return created;
  }

  Future<void> updateCategory(Category category) async {
    final repo = ref.read(categoryRepositoryProvider);
    await repo.update(_activeOrganizationId(), category);
    ref.invalidateSelf();
  }

  Future<void> deleteCategory(String id) async {
    final repo = ref.read(categoryRepositoryProvider);
    await repo.delete(_activeOrganizationId(), id);
    ref.invalidateSelf();
  }

  String _activeOrganizationId() =>
      ref.read(activeOrganizationIdProvider) ??
      (throw StateError('Tenant activo requerido.'));
}

final categoryListProvider =
    AsyncNotifierProvider<CategoryListNotifier, List<Category>>(
      CategoryListNotifier.new,
    );
