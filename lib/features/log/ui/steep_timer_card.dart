import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock/clock_provider.dart';
import '../data/steep_timer.dart';
import '../domain/shot_timer_zone.dart';
import '../domain/steep_target.dart';
import 'running_ticker.dart';

/// The words a [SteepTimerCard] uses for what it times.
class TimerWords {
  const TimerWords(this.idle, this.running, this.done);

  /// "Steep 2:00", before it starts.
  final String idle;

  /// "Steeping · 2:00", while it counts down.
  final String running;

  /// "Steeped · target 2:00", once stopped.
  final String done;

  static const steep = TimerWords('Steep', 'Steeping', 'Steeped');
  static const brew = TimerWords('Brew', 'Brewing', 'Brewed');
}

/// A countdown for steeping tea or coffee: Start when the water goes on. At
/// 0:00 it alerts and keeps counting in red, so an over-steep shows. The form
/// picks up the stopped time as the steep time (see [BrewForm]).
class SteepTimerCard extends ConsumerStatefulWidget {
  const SteepTimerCard({
    required this.targetSeconds,
    this.basis,
    this.provider,
    this.words = TimerWords.steep,
    super.key,
  });

  /// Which timer this card shows and starts: the tea steep timer unless told
  /// otherwise.
  final NotifierProvider<SteepTimer, SteepTimerState>? provider;

  /// What it calls the time: "Steep" for tea, "Brew" for coffee.
  final TimerWords words;

  /// What Start counts down from, in seconds.
  final int targetSeconds;

  /// Where [targetSeconds] came from when it wasn't typed in, like
  /// "usual for green tea". Shown before the timer starts.
  final String? basis;

  @override
  ConsumerState<SteepTimerCard> createState() => _SteepTimerCardState();
}

class _SteepTimerCardState extends ConsumerState<SteepTimerCard>
    with RunningTicker {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timer = widget.provider ?? steepTimerProvider;
    final state = ref.watch(timer);
    final notifier = ref.read(timer.notifier);
    syncTicker(state.isRunning);

    final now = ref.read(nowProvider)();
    final elapsed = state.elapsedAt(now);
    final remaining = state.remainingAt(now);
    // Whole seconds past the target; zero until then.
    final overS = remaining == null || !remaining.isNegative
        ? 0
        : (-remaining).inSeconds;
    final over = overS > 0;
    final target = formatTimer(
      Duration(seconds: state.targetS ?? widget.targetSeconds),
    );
    final overBy = formatTimer(Duration(seconds: overS));

    final display = switch (state) {
      SteepTimerState(isRunning: true) => formatCountdown(remaining!),
      SteepTimerState(isStopped: true) => formatTimer(elapsed),
      _ => target,
    };
    final note = switch (state) {
      SteepTimerState(isRunning: true) when over => 'Over by $overBy',
      SteepTimerState(isRunning: true) when remaining! <= Duration.zero =>
        'Ready',
      SteepTimerState(isRunning: true) => '${widget.words.running} · $target',
      SteepTimerState(isStopped: true) when over =>
        'Over by $overBy · target $target',
      SteepTimerState(isStopped: true) =>
        '${widget.words.done} · target $target',
      _ =>
        widget.basis == null
            ? '${widget.words.idle} $target'
            : '${widget.words.idle} $target · ${widget.basis}',
    };

    return Card.outlined(
      key: const Key('steep-timer'),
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
                    display,
                    key: const Key('timer-display'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: over
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    note,
                    key: const Key('timer-note'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: over
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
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
                onPressed: () => notifier.start(widget.targetSeconds),
                child: Text(state.isStopped ? 'Start again' : 'Start'),
              ),
          ],
        ),
      ),
    );
  }
}
