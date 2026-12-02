import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Redraws a timer card a few times a second while its timer runs.
///
/// The time itself comes from the stored start, so a missed tick never loses
/// time. Call [syncTicker] from `build` with whether the timer is running.
mixin RunningTicker<T extends StatefulWidget> on State<T> {
  Timer? _ticker;

  void syncTicker(bool running) {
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
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
