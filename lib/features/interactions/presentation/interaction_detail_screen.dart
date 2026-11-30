import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/colors.dart';
import '../../../providers/interactions_provider.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import 'interactions_section.dart';

class InteractionDetailScreen extends ConsumerWidget {
  const InteractionDetailScreen({super.key, required this.interactionId});

  final String interactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final list = ref.watch(interactionsProvider).valueOrNull ?? const [];
    final item = list.where((i) => i.id == interactionId).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.interactionDetailTitle)),
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const ExcludeSemantics(
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 56,
                          color: AppColors.primaryLavender,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        item != null
                            ? localizedInteraction(l10n, item.interactionType)
                            : l10n.interactionDetailTitle,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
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
