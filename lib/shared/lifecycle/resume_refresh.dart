import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/couple_provider.dart';
import '../../providers/diagnostics_provider.dart';
import '../../providers/interactions_provider.dart';
import '../../providers/messages_provider.dart';
import '../../providers/partner_status_provider.dart';
import '../../providers/user_status_provider.dart';

/// Re-fetches the live couple data (same set the Home pull-to-refresh uses)
/// and flushes any status updates saved while offline.
///
/// Realtime sockets are suspended while the app is backgrounded, so anything
/// the partner sent in the meantime would otherwise stay invisible until the
/// user pulled to refresh by hand.
void refreshLiveData(WidgetRef ref) {
  if (ref.read(currentUserIdProvider) == null) return;
  try {
    // Send any diagnostics queued while offline / before sign-in.
    ref.read(appDiagnosticsProvider).flush();
  } catch (_) {}
  ref.invalidate(partnerStatusProvider);
  ref.invalidate(partnerProfileProvider);
  ref.invalidate(interactionsProvider);
  ref.invalidate(messagesProvider);
  if (ref.exists(userStatusProvider)) {
    unawaited(
      ref.read(userStatusProvider.notifier).syncFromServerOrFlushPending(),
    );
  }
}

/// Calls [refreshLiveData] whenever the app returns to the foreground.
class ResumeRefresh extends ConsumerStatefulWidget {
  const ResumeRefresh({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ResumeRefresh> createState() => _ResumeRefreshState();
}

class _ResumeRefreshState extends ConsumerState<ResumeRefresh>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshLiveData(ref);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
