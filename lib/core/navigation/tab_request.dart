import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tabs of the app, in bar order.
enum AppTab { diary, log, pantry }

/// "Go to this tab": waiting for the app shell to pick it up. Null when
/// nothing is waiting.
///
/// The shell reads it when it is built, and when it changes, and then clears
/// it.
class TabRequest extends Notifier<AppTab?> {
  @override
  AppTab? build() => null;

  void request(AppTab tab) => state = tab;

  void clear() => state = null;
}

final tabRequestProvider = NotifierProvider<TabRequest, AppTab?>(
  TabRequest.new,
);
