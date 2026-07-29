import 'dart:async';

import '../../domain/entities/control_table_models.dart';
import '../../domain/exceptions/control_table_exception.dart';

class ControlTableMemoryDataSource {
  final Map<String, ControlTableSession> _sessions = {};
  final Map<String, StreamController<ControlTableSession?>> _controllers = {};

  Future<ControlTableSession?> getByMatchId(String matchId) async =>
      _sessions[matchId];

  Future<ControlTableSession> createOrGet(ControlTableSession session) async {
    final existing = _sessions[session.matchId];
    if (existing != null) return existing;
    _sessions[session.matchId] = session;
    _controller(session.matchId).add(session);
    return session;
  }

  Future<ControlTableSession> save(ControlTableSession session) async {
    final current = _sessions[session.matchId];
    if (current == null) {
      throw const ControlTableException('La sesión no existe.');
    }
    if (current.isFinished) {
      throw const ControlTableException('La mesa finalizada es inmutable.');
    }
    _sessions[session.matchId] = session;
    _controller(session.matchId).add(session);
    return session;
  }

  Stream<ControlTableSession?> watchByMatchId(String matchId) async* {
    yield _sessions[matchId];
    yield* _controller(matchId).stream;
  }

  StreamController<ControlTableSession?> _controller(String matchId) =>
      _controllers.putIfAbsent(
        matchId,
        () => StreamController<ControlTableSession?>.broadcast(),
      );
}
