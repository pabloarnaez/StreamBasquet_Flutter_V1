import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/match_memory_data_source.dart';
import '../../data/repositories/match_repository_impl.dart';
import '../../domain/entities/match.dart';
import '../../domain/repositories/match_repository.dart';

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepositoryImpl(dataSource: MatchMemoryDataSource());
});

final matchesProvider = FutureProvider<List<Match>>((ref) async {
  return ref.watch(matchRepositoryProvider).getAll();
});
