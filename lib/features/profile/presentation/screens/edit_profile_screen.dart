import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/widgets/auth_error_banner.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../providers/profile_failure.dart';
import '../providers/profile_provider.dart';
import '../widgets/pending_email_banner.dart';
import '../widgets/profile_snack_bar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // Same rule as the backend (E.164 once separators are removed).
  static final _phonePattern = RegExp(r'^\+[1-9]\d{7,14}$');
  static final _phoneSeparators = RegExp(r'[\s.\-()]');

  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final customer = ref.read(currentCustomerProvider);
    _controllers = {
      ProfileField.firstname: TextEditingController(text: customer?.firstname),
      ProfileField.lastname: TextEditingController(text: customer?.lastname),
      ProfileField.email: TextEditingController(text: customer?.email),
      ProfileField.phone: TextEditingController(text: customer?.phone ?? ''),
      ProfileField.currentPassword: TextEditingController(),
    };
    // Editing a field clears the server error shown under it.
    for (final entry in _controllers.entries) {
      entry.value.addListener(() => _onFieldChanged(entry.key));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String _text(String field) => _controllers[field]!.text.trim();

  bool get _isEmailChange {
    final customer = ref.read(currentCustomerProvider);
    return customer != null &&
        isEmailChange(customer, _text(ProfileField.email));
  }

  void _onFieldChanged(String field) {
    if (!mounted) return;
    if (_serverError(field) != null) {
      ref.read(profileUpdateProvider.notifier).clearFieldError(field);
      _formKey.currentState?.validate();
    }
    // The password field appears and disappears with the email change.
    if (field == ProfileField.email) setState(() {});
  }

  /// Phone as the backend stores it: separators and a 00 prefix removed.
  static String normalizePhone(String phone) {
    final compact = phone.replaceAll(_phoneSeparators, '');
    return compact.startsWith('00') ? '+${compact.substring(2)}' : compact;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final notifier = ref.read(profileUpdateProvider.notifier);
    final success = await notifier.updateProfile(
      firstname: _text(ProfileField.firstname),
      lastname: _text(ProfileField.lastname),
      email: _text(ProfileField.email),
      phone: normalizePhone(_text(ProfileField.phone)),
      currentPassword: _isEmailChange
          ? _controllers[ProfileField.currentPassword]!.text
          : null,
    );
    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final state = ref.read(profileUpdateProvider);
    if (success) {
      final pendingEmail = state.pendingEmail;
      showProfileSnackBar(
        context,
        pendingEmail != null
            ? l10n.profileEmailChangePending(pendingEmail)
            : l10n.profileEditSuccess,
      );
      context.go('/profile');
      return;
    }
    // Shows the server errors under their fields.
    _formKey.currentState!.validate();
  }

  String? _serverError(String field) {
    final state = ref.read(profileUpdateProvider);
    final l10n = AppLocalizations.of(context)!;
    if (field == ProfileField.email &&
        state.failure == ProfileFailure.emailTaken) {
      return l10n.profileEmailTaken;
    }
    if (field == ProfileField.currentPassword &&
        state.failure == ProfileFailure.incorrectPassword) {
      return l10n.profileCurrentPasswordIncorrect;
    }
    return state.fieldErrors[field];
  }

  /// Message shown above the button for errors not tied to a field.
  String? _globalError(AppLocalizations l10n, ProfileUpdateState state) {
    if (state.status != ProfileUpdateStatus.error) return null;
    return switch (state.failure) {
      ProfileFailure.emailTaken || ProfileFailure.incorrectPassword => null,
      ProfileFailure.invalidFields =>
        state.errorMessage ??
            (state.hasFieldErrors ? null : l10n.profileEditError),
      ProfileFailure.tooManyAttempts => l10n.profileTooManyAttempts,
      ProfileFailure.network => l10n.profileNetworkError,
      _ => l10n.profileEditError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final updateState = ref.watch(profileUpdateProvider);
    final customer = ref.watch(currentCustomerProvider);
    final globalError = _globalError(l10n, updateState);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profileEdit,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (customer != null && customer.hasPendingEmail) ...[
                      PendingEmailBanner(
                        pendingEmail: customer.pendingEmail!,
                        isLoading: updateState.isLoading,
                        onCancel: () => ref
                            .read(profileUpdateProvider.notifier)
                            .cancelPendingEmail(),
                      ),
                      const SizedBox(height: 16),
                    ],
                    AuthTextField(
                      label: l10n.firstname,
                      controller: _controllers[ProfileField.firstname]!,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.firstnameRequired;
                        }
                        return _serverError(ProfileField.firstname);
                      },
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: l10n.lastname,
                      controller: _controllers[ProfileField.lastname]!,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.lastnameRequired;
                        }
                        return _serverError(ProfileField.lastname);
                      },
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: l10n.phone,
                      controller: _controllers[ProfileField.phone]!,
                      hintText: l10n.profilePhoneHelper,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      validator: (value) {
                        final phone = normalizePhone(value?.trim() ?? '');
                        if (phone.isNotEmpty &&
                            !_phonePattern.hasMatch(phone)) {
                          return l10n.phoneInvalid;
                        }
                        return _serverError(ProfileField.phone);
                      },
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      label: l10n.email,
                      controller: _controllers[ProfileField.email]!,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: _isEmailChange
                          ? TextInputAction.next
                          : TextInputAction.done,
                      autocorrect: false,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.emailRequired;
                        }
                        if (!_emailPattern.hasMatch(value.trim())) {
                          return l10n.emailInvalid;
                        }
                        return _serverError(ProfileField.email);
                      },
                    ),
                    if (_isEmailChange) ...[
                      const SizedBox(height: 12),
                      Text(
                        l10n.profileEmailChangeHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      AuthTextField(
                        key: const Key('currentPasswordField'),
                        label: l10n.profileCurrentPassword,
                        controller: _controllers[ProfileField.currentPassword]!,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? LucideIcons.eyeOff
                                : LucideIcons.eye,
                            size: 20,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.passwordRequired;
                          }
                          return _serverError(ProfileField.currentPassword);
                        },
                        onFieldSubmitted: (_) => _submit(),
                      ),
                    ],
                    if (globalError != null) ...[
                      const SizedBox(height: 16),
                      AuthErrorBanner(message: globalError),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: updateState.isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: updateState.isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : Text(
                          l10n.save,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
