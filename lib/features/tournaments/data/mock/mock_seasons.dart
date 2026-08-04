import '../../domain/enums/season_status.dart';
import '../../domain/entities/season.dart';

final List<Season> mockSeasons = [
  Season(
    id: 'season-1',
    name: 'Temporada 2026',
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    status: SeasonStatus.active,
    isActive: true,
    organizationId: 'org-a',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  ),
  Season(
    id: 'season-2',
    name: 'Temporada 2025',
    startDate: DateTime(2025, 1, 1),
    endDate: DateTime(2025, 12, 31),
    status: SeasonStatus.completed,
    isActive: false,
    organizationId: 'org-b',
    createdAt: DateTime(2025, 1, 1),
    updatedAt: DateTime(2025, 12, 31),
  ),
];
