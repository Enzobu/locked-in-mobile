import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../auth/presentation/widgets/auth_text_field.dart';

/// Password input with a show/hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.label,
    required this.controller,
    super.key,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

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
      obscureText: _obscure,
      textInputAction: widget.textInputAction,
      autocorrect: false,
      suffixIcon: IconButton(
        icon: Icon(_obscure ? LucideIcons.eyeOff : LucideIcons.eye, size: 20),
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
    );
  }
}
