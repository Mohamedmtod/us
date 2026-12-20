import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import 'onboarding_state.dart';
import 'widgets/birth_date_card.dart';

class DisplayNameScreen extends ConsumerStatefulWidget {
  const DisplayNameScreen({super.key});

  @override
  ConsumerState<DisplayNameScreen> createState() => _DisplayNameScreenState();
}

class _DisplayNameScreenState extends ConsumerState<DisplayNameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _birthDate;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(onboardingDraftProvider);
    _nameController.text = draft.displayName;
    _birthDate = draft.birthDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 22, 1, 1),
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _birthDate = picked);
    }
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(onboardingDraftProvider.notifier).state = OnboardingDraft(
      displayName: _nameController.text.trim(),
      birthDate: _birthDate,
    );
    context.go('/onboarding/character_select');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.onboardingNameTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _next(),
                        decoration: InputDecoration(
                          labelText: l10n.onboardingNameHint,
                          prefixIcon: const ExcludeSemantics(
                            child: Icon(AppIcons.person),
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? l10n.onboardingNameHint
                            : null,
                      ),
                      const SizedBox(height: 16),
                      BirthDateCard(
                        birthDate: _birthDate,
                        onPick: _pickBirthDate,
                        onClear: () => setState(() => _birthDate = null),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _next,
                        child: Text(l10n.onboardingContinue),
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
