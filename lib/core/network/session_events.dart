import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

/// Tells the auth layer that the network layer ended the session: the
/// refresh token was refused, the user must log in again. The tokens are
/// already erased when the event is sent.
class SessionEvents {
  final _expired = StreamController<void>.broadcast();

  Stream<void> get onSessionExpired => _expired.stream;

  void notifySessionExpired() {
    if (!_expired.isClosed) _expired.add(null);
  }

  void dispose() => _expired.close();
}
