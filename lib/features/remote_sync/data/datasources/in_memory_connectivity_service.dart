import 'dart:async';

import '../../domain/entities/remote_sync_models.dart';
import '../../domain/services/sync_services.dart';

class InMemoryConnectivityService implements ConnectivityService {
  InMemoryConnectivityService([this._current = RemoteConnectionState.online]);
  RemoteConnectionState _current;
  final _controller = StreamController<RemoteConnectionState>.broadcast();

  @override
  RemoteConnectionState get current => _current;

  void setState(RemoteConnectionState value) {
    _current = value;
    _controller.add(value);
  }

  @override
  Stream<RemoteConnectionState> watch() async* {
    yield _current;
    yield* _controller.stream;
  }
}
