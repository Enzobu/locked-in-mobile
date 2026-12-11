import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/providers/auth_provider.dart';

/// True once the app restarted after the end of a session: the router then
/// ignores the link the app was launched with, already handled.
final sessionRestartedProvider = Provider<bool>((ref) => false);

/// Holds every provider of the app, and throws them all away when a session
/// ends (logout, expiry) or another account takes over.
///
/// Rebuilding the whole [ProviderScope] guarantees that nothing cached for
/// the previous user (reservations, profile, search, payment…) is shown to
/// the next one, including the providers added later by any feature,
/// without listing them.
class SessionScope extends StatefulWidget {
  const SessionScope({
    required this.child,
    this.overrides = const [],
    super.key,
  });

  final Widget child;
  final List<Override> overrides;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  int _generation = 0;
  AuthNotice? _notice;

  void _restart(AuthNotice? notice) {
    if (!mounted) return;
    setState(() {
      _generation++;
      _notice = notice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        ...widget.overrides,
        initialAuthNoticeProvider.overrideWithValue(_notice),
        sessionRestartedProvider.overrideWithValue(_generation > 0),
      ],
      child: _SessionWatcher(onSessionEnded: _restart, child: widget.child),
    );
  }
}

class _SessionWatcher extends ConsumerWidget {
  const _SessionWatcher({required this.onSessionEnded, required this.child});

  final ValueChanged<AuthNotice?> onSessionEnded;
  final Widget child;

  /// A session ends when it is left or replaced by another one.
  static bool sessionEnded(AuthState previous, AuthState next) {
    return previous.isAuthenticated &&
        (!next.isAuthenticated || next.sessionId != previous.sessionId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (previous == null || !sessionEnded(previous, next)) return;
      // Not during the notification: restart once the frame is done.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => onSessionEnded(next.notice))
        ..scheduleFrame();
    });
    return child;
  }
}
