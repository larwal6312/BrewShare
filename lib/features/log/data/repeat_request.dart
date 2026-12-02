import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../brews/domain/espresso_brew.dart';

/// "Make this shot again": the shot to repeat, waiting for the Log tab to pick
/// it up. Null when nothing is waiting.
///
/// The screens that offer a repeat call [RepeatRequest.request]; the app shell
/// switches to the Log tab, and the log form fills itself in and then calls
/// [RepeatRequest.clear].
class RepeatRequest extends Notifier<EspressoBrew?> {
  @override
  EspressoBrew? build() => null;

  /// Ask for [brew] to be repeated.
  void request(EspressoBrew brew) => state = brew;

  /// The request has been handled.
  void clear() => state = null;
}

final repeatRequestProvider = NotifierProvider<RepeatRequest, EspressoBrew?>(
  RepeatRequest.new,
);
