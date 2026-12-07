import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/tab_request.dart';
import '../data/guide_progress.dart';
import 'welcome_screen.dart';

/// Shows the welcome pages on the first open, and the app after that.
///
/// Someone who already has brews, beans or teas never sees them, and the rest
/// of the guide is switched off for them too (see [WelcomeDecision]).
class WelcomeGate extends ConsumerStatefulWidget {
  const WelcomeGate({required this.child, super.key});

  /// The app itself.
  final Widget child;

  @override
  ConsumerState<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends ConsumerState<WelcomeGate> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(welcomeDecisionProvider, (_, decision) {
      if (decision == WelcomeDecision.existingUser) {
        ref.read(guideProgressProvider.notifier).markAllSeen();
      }
    }, fireImmediately: true);
  }

  void _finish({required bool openPantry}) {
    // Asked for first: the app is only built once the welcome is marked seen.
    if (openPantry) {
      ref.read(tabRequestProvider.notifier).request(AppTab.pantry);
    }
    ref.read(guideProgressProvider.notifier).markSeen(GuideStep.welcome);
  }

  @override
  Widget build(BuildContext context) {
    return switch (ref.watch(welcomeDecisionProvider)) {
      // A blank page of the app's colour, for the moment it takes to read.
      WelcomeDecision.undecided => const Scaffold(
        key: Key('welcome-loading'),
        body: SizedBox.expand(),
      ),
      WelcomeDecision.show => WelcomeScreen(onFinish: _finish),
      WelcomeDecision.existingUser || WelcomeDecision.seen => widget.child,
    };
  }
}
