import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Button that sends an emailed link again, then waits [cooldown] before
/// allowing another try (the API sends at most 3 emails per hour).
class ResendLinkButton extends StatefulWidget {
  const ResendLinkButton({
    required this.onResend,
    this.cooldown = defaultCooldown,
    this.startWithCooldown = false,
    this.label,
    super.key,
  });

  static const defaultCooldown = Duration(seconds: 60);

  /// True when the link was sent.
  final Future<bool> Function() onResend;
  final Duration cooldown;

  /// A link was just sent: wait before the first resend.
  final bool startWithCooldown;
  final String? label;

  @override
  State<ResendLinkButton> createState() => _ResendLinkButtonState();
}

class _ResendLinkButtonState extends State<ResendLinkButton> {
  Timer? _timer;
  int _remaining = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    if (widget.startWithCooldown) _startCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    _remaining = widget.cooldown.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) timer.cancel();
    });
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    final sent = await widget.onResend();
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (sent) _startCooldown();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final waiting = _remaining > 0;
    return OutlinedButton(
      onPressed: waiting || _sending ? null : _resend,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: _sending
          ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              waiting
                  ? l10n.resendLinkIn(_remaining)
                  : widget.label ?? l10n.resendLink,
            ),
    );
  }
}
