import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation/app_shell.dart';
import 'core/theme/app_theme.dart';
import 'features/beans/data/bean_providers.dart';
import 'features/brews/data/brew_providers.dart';
import 'features/guide/ui/welcome_gate.dart';
import 'features/teas/data/tea_providers.dart';

class BrewshareApp extends ConsumerWidget {
  const BrewshareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start the clean-ups of long-deleted brews, beans and teas, and of bags
    // that have been used up for a while. Listened to, not just read: a job
    // nobody listens to can be stopped part-way, and these have to finish.
    // Nothing on screen depends on them, so the listener does nothing with
    // the result.
    ref.listen(brewCleanupProvider, (_, _) {});
    ref.listen(beanCleanupProvider, (_, _) {});
    ref.listen(bagCleanupProvider, (_, _) {});
    ref.listen(teaCleanupProvider, (_, _) {});

    return MaterialApp(
      title: 'Brewshare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const WelcomeGate(child: AppShell()),
    );
  }
}
