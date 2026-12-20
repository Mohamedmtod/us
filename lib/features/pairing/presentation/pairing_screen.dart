import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/couple_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import 'welcome_envelope_screen.dart';

class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key, this.initialJoinTab = false});

  final bool initialJoinTab;

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _welcomeController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isBusy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialJoinTab ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _welcomeController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _createCouple() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await ref.read(coupleRepositoryProvider).createCouple(
            welcomeMessage: _welcomeController.text,
          );
      ref.invalidate(currentCoupleProvider);
    } catch (e, st) {
      _showError(e, 'pairing.create', st);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showError(Object e, String operation, StackTrace st) {
    ref.reportError(operation, e, stack: st);
    if (!mounted) return;
    final isGirl =
        ref.read(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;
    setState(
      () => _error = localizedErrorMessage(
        AppLocalizations.of(context)!,
        e,
        isGirl: isGirl,
      ),
    );
  }

  Future<void> _regenerateCode(Couple couple) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await ref.read(coupleRepositoryProvider).generateInviteCode(couple.id);
      ref.invalidate(currentCoupleProvider);
    } catch (e, st) {
      _showError(e, 'pairing.regenerate_code', st);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _refreshStatus() async {
    ref.invalidate(currentCoupleProvider);
    final updated = await ref.read(currentCoupleProvider.future);
    if (!mounted) return;
    if (updated != null && updated.isPaired) {
      context.go('/home');
    }
  }

  Future<void> _redeemCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final joined =
          await ref.read(coupleRepositoryProvider).redeemInviteCode(code);
      ref.invalidate(currentCoupleProvider);
      final userId = ref.read(authProvider)?.id;
      if (!mounted) return;
      if (shouldShowFirstOpenEnvelope(couple: joined, currentUserId: userId)) {
        context.go('/welcome_envelope');
      } else {
        context.go('/home');
      }
    } catch (e, st) {
      _showError(e, 'pairing.redeem_code', st);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final coupleAsync = ref.watch(currentCoupleProvider);
    final isGirl =
        ref.watch(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(
        title: l10n.pairingTitle,
        actions: [
          IconButton(
            tooltip: l10n.settingsSignOut,
            icon: const Icon(AppIcons.signOut),
            onPressed: () async {
              await ref.read(authProvider.notifier).signOut();
              if (context.mounted) context.go('/auth/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.pairingCreateTab),
            Tab(text: l10n.pairingJoinTab),
          ],
        ),
      ),
      body: StarryBackdrop(
        child: SafeArea(
          child: coupleAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(l10n.error_sync_failed)),
            data: (couple) {
              if (couple != null && couple.isPaired) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) context.go('/home');
                });
              }

              return TabBarView(
                controller: _tabController,
                children: [
                  _buildCreateTab(l10n, couple, isGirl: isGirl),
                  _buildJoinTab(l10n),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCreateTab(
    AppLocalizations l10n,
    Couple? couple, {
    required bool isGirl,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: couple == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _welcomeController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: l10n.pairingWelcomeHint,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    InlineErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _isBusy ? null : _createCouple,
                    child: Text(l10n.pairingCreateButton),
                  ),
                ],
              )
            : Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.pairingCodeLabel,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        couple.inviteCode ?? '--------',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              letterSpacing: 4,
                              fontWeight: FontWeight.bold,
                              color: context.starry.accentOnSurface,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.pairingCodeHint,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: couple.inviteCode == null
                                  ? null
                                  : () async {
                                      await Clipboard.setData(
                                        ClipboardData(
                                          text: couple.inviteCode!,
                                        ),
                                      );
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.pairingCodeCopied),
                                        ),
                                      );
                                    },
                              icon: const ExcludeSemantics(
                                child: Icon(AppIcons.copy, size: 18),
                              ),
                              label: Text(l10n.pairingCopyCode),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  _isBusy ? null : () => _regenerateCode(couple),
                              icon: const ExcludeSemantics(
                                child: Icon(AppIcons.refresh, size: 18),
                              ),
                              label: Text(l10n.pairingRegenerateCode),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isGirl
                            ? l10n.pairingWaitingPartner_girl
                            : l10n.pairingWaitingPartner,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _isBusy ? null : _refreshStatus,
                        child: Text(l10n.pairingRefreshStatus),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildJoinTab(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: l10n.pairingEnterCodeHint,
                hintMaxLines: 2,
                prefixIcon: const ExcludeSemantics(
                  child: Icon(AppIcons.key),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              InlineErrorBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isBusy ? null : _redeemCode,
              child: Text(l10n.pairingJoinButton),
            ),
          ],
        ),
      ),
    );
  }
}
