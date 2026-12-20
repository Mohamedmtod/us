import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';

/// In-app password update screen reached after opening a password-recovery
/// deep link (`betweenus://login-callback` -> `AuthChangeEvent.passwordRecovery`).
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .updatePassword(_passwordController.text);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authNewPasswordSaved)),
      );
      context.go('/splash');
    } catch (e, st) {
      ref.reportError('auth.update_password', e, stack: st, source: DiagSource.auth);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = localizedErrorMessage(AppLocalizations.of(context)!, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.authNewPasswordTitle),
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          AppIcons.lock,
                          size: 48,
                          color: tokens.accent,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        l10n.authNewPasswordTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: l10n.authNewPasswordHint,
                          prefixIcon: const ExcludeSemantics(
                            child: Icon(AppIcons.lock),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? AppIcons.visibility
                                  : AppIcons.visibilityOff,
                            ),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? l10n.errorWeakPassword
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.newPassword],
                        onFieldSubmitted: (_) => _saving ? null : _submit(),
                        decoration: InputDecoration(
                          labelText: l10n.authNewPasswordConfirmHint,
                          prefixIcon: const ExcludeSemantics(
                            child: Icon(AppIcons.lock),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? AppIcons.visibility
                                  : AppIcons.visibilityOff,
                            ),
                          ),
                        ),
                        validator: (v) => v != _passwordController.text
                            ? l10n.authNewPasswordMismatch
                            : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: AppSpacing.s12),
                        InlineErrorBanner(message: _error!),
                      ],
                      const SizedBox(height: AppSpacing.s24),
                      FilledButton(
                        onPressed: _saving ? null : _submit,
                        child: _saving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.save),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
