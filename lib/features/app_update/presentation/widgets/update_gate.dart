import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/update_status.dart';
import '../providers/app_update_provider.dart';
import '../screens/force_update_screen.dart';

/// Replaces the whole app with [ForceUpdateScreen] when the running version
/// is no longer supported (#145). The check runs at startup and every time
/// the app comes back to foreground.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () => ref.read(updateStatusProvider.notifier).recheck(),
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(updateStatusProvider).valueOrNull;
    if (status is UpdateRequired) {
      return ForceUpdateScreen(storeUrl: status.storeUrl);
    }
    return widget.child;
  }
}
