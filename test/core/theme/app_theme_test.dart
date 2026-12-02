import 'package:brewshare/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  paletteTests();
  group('AppTheme', () {
    test('light theme uses a light color scheme', () {
      expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    });

    test('dark theme uses a dark color scheme', () {
      expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    });

    test('both themes use Material 3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.dark.useMaterial3, isTrue);
    });

    test('scaffold background follows the scheme surface', () {
      expect(
        AppTheme.light.scaffoldBackgroundColor,
        AppTheme.light.colorScheme.surface,
      );
      expect(
        AppTheme.dark.scaffoldBackgroundColor,
        AppTheme.dark.colorScheme.surface,
      );
    });
  });
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void paletteTests() {
  group('AppTheme palette', () {
    for (final entry in {
      'light': AppTheme.light,
      'dark': AppTheme.dark,
    }.entries) {
      final scheme = entry.value.colorScheme;
      test('${entry.key}: main text is readable on the surface (AA)', () {
        expect(
          _contrast(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
      test('${entry.key}: secondary text is readable on the surface (AA)', () {
        expect(
          _contrast(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
      test('${entry.key}: text on primary is readable (AA)', () {
        expect(
          _contrast(scheme.onPrimary, scheme.primary),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    test('light surface stays the approved cream', () {
      expect(AppTheme.light.colorScheme.surface, const Color(0xFFF5F4EE));
    });
  });
}
