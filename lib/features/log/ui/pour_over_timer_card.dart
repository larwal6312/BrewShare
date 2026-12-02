import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../data/shot_timer.dart';
import '../domain/pour_over_phase.dart';
import '../domain/shot_timer_zone.dart';
import 'running_ticker.dart';

/// A stopwatch for a pour-over: Start with the first pour of bloom water,
/// Stop when the bed has drained. It marks the end of the bloom, and the form
/// picks up the stopped time as the total time (see [BrewForm]).
class PourOverTimerCard extends ConsumerStatefulWidget {
  const PourOverTimerCard({required this.bloomSeconds, super.key});

  /// When the bloom ends, in seconds from the start.
  final int bloomSeconds;

  @override
  ConsumerState<PourOverTimerCard> createState() => _PourOverTimerCardState();
}

class _PourOverTimerCardState extends ConsumerState<PourOverTimerCard>
    with RunningTicker {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(pourOverTimerProvider);
    final notifier = ref.read(pourOverTimerProvider.notifier);
    syncTicker(state.isRunning);

    final elapsed = state.elapsedAt(ref.read(nowProvider)());
    final bloomEnd = formatTimer(Duration(seconds: widget.bloomSeconds));
    final phase = pourOverPhase(elapsed, widget.bloomSeconds);
    final blooming = state.isRunning && phase == PourOverPhase.bloom;
    final note = switch ((state.isStopped, state.isRunning, phase)) {
      (true, _, _) => 'Total time · bloom until $bloomEnd',
      (_, true, PourOverPhase.pouring) => 'Bloom done at $bloomEnd · pour',
      _ => 'Bloom until $bloomEnd',
    };

    return Card.outlined(
      key: const Key('pour-over-timer'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatTimer(elapsed),
                    key: const Key('timer-display'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      // The accent colour while blooming, so a glance shows
                      // it isn't time to pour yet.
                      color: blooming
                          ? theme.colorScheme.secondary
                          : theme.colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    note,
                    key: const Key('timer-note'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (state.isStopped)
              TextButton(
                key: const Key('timer-reset-button'),
                onPressed: notifier.reset,
                child: const Text('Reset'),
              ),
            if (state.isRunning)
              FilledButton(
                key: const Key('timer-stop-button'),
                onPressed: notifier.stop,
                child: const Text('Stop'),
              )
            else
              FilledButton.tonal(
                key: const Key('timer-start-button'),
                onPressed: notifier.start,
                child: Text(state.isStopped ? 'Start again' : 'Start'),
              ),
          ],
        ),
      ),
    );
  }
}
