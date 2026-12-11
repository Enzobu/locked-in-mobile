import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'auth_text_field.dart';

/// Password input with a show / hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.label,
    required this.controller,
    this.enabled = true,
    this.validator,
    this.errorText,
    this.helperText,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.onChanged,
    this.autofillHints,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final String? Function(String?)? validator;
  final String? errorText;
  final String? helperText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: widget.label,
      controller: widget.controller,
      enabled: widget.enabled,
      hintText: '••••••••',
      obscureText: _obscure,
      autocorrect: false,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      onChanged: widget.onChanged,
      validator: widget.validator,
      errorText: widget.errorText,
      helperText: widget.helperText,
      autofillHints: widget.autofillHints,
      suffixIcon: IconButton(
        icon: Icon(
          _obscure ? LucideIcons.eyeOff : LucideIcons.eye,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
  }
}
