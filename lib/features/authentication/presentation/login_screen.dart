import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_backdrop.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _openResetPasswordDialog() async {
    final l10n = AppLocalizations.of(context)!;
    final resetController =
        TextEditingController(text: _emailController.text.trim());
    var sending = false;
    String? dialogError;

    final sent = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.authResetPasswordTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.authResetPasswordHint,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      color: ctx.starry.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.s12),
              TextField(
                controller: resetController,
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.authEmailLabel,
                  prefixIcon: const ExcludeSemantics(
                    child: Icon(AppIcons.email),
                  ),
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: AppSpacing.s12),
                InlineErrorBanner(message: dialogError!),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.of(ctx).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, kMinTouchTarget),
              ),
              onPressed: sending
                  ? null
                  : () async {
                      final email = resetController.text.trim();
                      if (email.isEmpty || !email.contains('@')) {
                        setDialogState(
                          () => dialogError = l10n.errorInvalidEmail,
                        );
                        return;
                      }
                      setDialogState(() {
                        sending = true;
                        dialogError = null;
                      });
                      try {
                        await ref
                            .read(authProvider.notifier)
                            .resetPasswordForEmail(email);
                        if (ctx.mounted) Navigator.of(ctx).pop(true);
                      } catch (e, st) {
                        ref.reportError('auth.reset_password', e, stack: st);
                        setDialogState(() {
                          sending = false;
                          dialogError = localizedErrorMessage(l10n, e);
                        });
                      }
                    },
              child: sending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.authResetPasswordSend),
            ),
          ],
        ),
      ),
    );
    resetController.dispose();
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authResetPasswordSent)),
      );
    }
  }
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authProvider.notifier).signIn(
            email: _emailController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;
      ref.invalidate(currentProfileProvider);
      context.go('/splash');
    } catch (e, st) {
      ref.reportError('auth.sign_in', e, stack: st, source: DiagSource.auth);
      if (!mounted) return;
      setState(
        () => _errorMessage =
            localizedErrorMessage(AppLocalizations.of(context)!, e),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: () {
                          ref.read(localeProvider.notifier).state =
                              locale.languageCode == 'ar'
                                  ? const Locale('en')
                                  : const Locale('ar');
                        },
                        icon: const ExcludeSemantics(
                          child: Icon(AppIcons.language, size: 20),
                        ),
                        label: Text(
                          locale.languageCode == 'ar' ? 'English' : 'العربية',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ExcludeSemantics(
                      child: Icon(
                        AppIcons.moonFill,
                        size: 48,
                        color: context.starry.accent,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.authLoginTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.appSubtitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    AutofillGroup(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              decoration: InputDecoration(
                                labelText: l10n.authEmailLabel,
                                prefixIcon: const ExcludeSemantics(
                                  child: Icon(AppIcons.email),
                                ),
                              ),
                              validator: (v) =>
                                  (v == null || !v.contains('@'))
                                      ? l10n.authEmailLabel
                                      : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onFieldSubmitted: (_) =>
                                  _isLoading ? null : _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.authPasswordLabel,
                                prefixIcon: const ExcludeSemantics(
                                  child: Icon(AppIcons.lock),
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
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
                                  ? '${l10n.authPasswordLabel} (6+)'
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _isLoading ? null : _openResetPasswordDialog,
                        child: Text(l10n.authForgotPassword),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 12),
                      InlineErrorBanner(message: _errorMessage!),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.authLoginButton),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed:
                          _isLoading ? null : () => context.go('/auth/signup'),
                      child: Text(l10n.authSwitchToSignup),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
