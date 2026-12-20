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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _statusMessage;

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
      _statusMessage = null;
    });

    try {
      final response = await ref.read(authProvider.notifier).signUp(
            email: _emailController.text,
            password: _passwordController.text,
          );
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      if (response.session == null) {
        setState(() => _statusMessage = l10n.authEmailConfirmNotice);
        return;
      }

      ref.invalidate(currentProfileProvider);
      context.go('/splash');
    } catch (e, st) {
      ref.reportError('auth.sign_up', e, stack: st, source: DiagSource.auth);
      if (!mounted) return;
      setState(
        () => _statusMessage =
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
                        AppIcons.heart,
                        size: 48,
                        color: context.starry.accent,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.authSignupTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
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
                              autofillHints: const [AutofillHints.newPassword],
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
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 12),
                      InlineErrorBanner(message: _statusMessage!),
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
                          : Text(l10n.authSignupButton),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed:
                          _isLoading ? null : () => context.go('/auth/login'),
                      child: Text(l10n.authSwitchToLogin),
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
