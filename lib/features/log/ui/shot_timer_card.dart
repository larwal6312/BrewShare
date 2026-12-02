import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../data/shot_timer.dart';
import '../domain/shot_timer_zone.dart';

/// A stopwatch for pulling a shot: Start when the pump starts, Stop when you
/// take the cup away. The form picks up the stopped time (see [BrewForm]).
class ShotTimerCard extends ConsumerStatefulWidget {
  const ShotTimerCard({super.key});

  @override
  ConsumerState<ShotTimerCard> createState() => _ShotTimerCardState();
}

class _ShotTimerCardState extends ConsumerState<ShotTimerCard> {
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // Redraws a few times a second while running. The time itself comes from the
  // stored start, so a missed tick never loses time.
  void _syncTicker(bool running) {
    if (running && _ticker == null) {
      _ticker = Timer.periodic(
        const Duration(milliseconds: 200),
        (_) => setState(() {}),
      );
    } else if (!running && _ticker != null) {
      _ticker!.cancel();
      _ticker = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(shotTimerProvider);
    final notifier = ref.read(shotTimerProvider.notifier);
    _syncTicker(state.isRunning);

    final elapsed = state.elapsedAt(ref.read(nowProvider)());
    final zone = timerZone(elapsed);
    final good = const Color(0xFF4C8C5A);
    final accent = theme.colorScheme.secondary;
    final color = switch ((state.isStopped, zone)) {
      (_, TimerZone.inRange) => good,
      (true, _) => accent,
      (false, TimerZone.over) => accent,
      _ => theme.colorScheme.onSurface,
    };
    final verdict = !state.isStopped
        ? null
        : switch (zone) {
            TimerZone.under => 'Under target',
            TimerZone.inRange => 'On target',
            TimerZone.over => 'Over target',
          };

    return Card.outlined(
      key: const Key('shot-timer'),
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
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    verdict == null
                        ? 'Target ${targetShotSeconds.min}–${targetShotSeconds.max} s'
                        : '$verdict · ${targetShotSeconds.min}–${targetShotSeconds.max} s',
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
