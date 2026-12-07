import 'package:material_ui/material_ui.dart';

/// One welcome page: an icon, a title and a few lines.
class WelcomePage {
  const WelcomePage({
    required this.icons,
    required this.title,
    required this.body,
  });

  final List<IconData> icons;
  final String title;
  final String body;
}

/// What the three welcome pages say. Coffee and tea both appear.
const welcomePages = [
  WelcomePage(
    icons: [Icons.coffee, Icons.emoji_food_beverage_outlined],
    title: 'Log every brew',
    body:
        'Espresso, pour-over, drip, French press, AeroPress, cold brew '
        'and tea. Each method asks for what matters to it, and works out '
        'the ratio for you.',
  ),
  WelcomePage(
    icons: [Icons.kitchen_outlined],
    title: 'Keep your beans and teas in the Pantry',
    body:
        'Add the coffee beans and teas you buy, then pick one when you '
        'log. Your bags keep track of how much coffee is left.',
  ),
  WelcomePage(
    icons: [Icons.repeat],
    title: 'Repeat it, then change one thing',
    body:
        'Open any brew in your Diary and tap Repeat. Everything is filled '
        'in again, so you can change one thing and see how it tastes.',
  ),
];

/// The welcome pages: swipe through, or Skip. The last page offers the
/// Pantry, the natural first step, or to start looking around.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({required this.onFinish, super.key});

  /// Called once when the person is done, with whether they asked for the
  /// Pantry.
  final void Function({required bool openPantry}) onFinish;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  bool get _last => _page == welcomePages.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() => _pages.nextPage(
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      key: const Key('welcome-screen'),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                // Always there, so the welcome never traps anyone.
                child: TextButton(
                  key: const Key('welcome-skip'),
                  onPressed: () => widget.onFinish(openPantry: false),
                  child: const Text('Skip'),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  for (final (i, page) in welcomePages.indexed)
                    _PageView(
                      key: Key('welcome-page-$i'),
                      page: page,
                      theme: theme,
                    ),
                ],
              ),
            ),
            Semantics(
              label: 'Page ${_page + 1} of ${welcomePages.length}',
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < welcomePages.length; i++)
                      AnimatedContainer(
                        key: Key('welcome-dot-$i'),
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == _page
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: _last
                  ? Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const Key('welcome-pantry'),
                            onPressed: () => widget.onFinish(openPantry: true),
                            child: const Text('Open the Pantry'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          key: const Key('welcome-done'),
                          onPressed: () => widget.onFinish(openPantry: false),
                          child: const Text('Not now'),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const Key('welcome-next'),
                            onPressed: _next,
                            child: const Text('Next'),
                          ),
                        ),
                        // The last page has a second button here; keeping its
                        // room stops the dots jumping between pages.
                        const SizedBox(height: 8 + kMinInteractiveDimension),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageView extends StatelessWidget {
  const _PageView({required this.page, required this.theme, super.key});

  final WelcomePage page;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final icon in page.icons)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(icon, size: 72, color: theme.colorScheme.primary),
                ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
