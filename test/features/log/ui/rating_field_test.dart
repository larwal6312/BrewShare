import 'package:brewshare/features/log/ui/rating_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  double? value,
  ValueChanged<double?>? onChanged,
}) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: RatingField(value: value, onChanged: onChanged ?? (_) {}),
    ),
  ),
);

void main() {
  testWidgets('says "Not rated" and hides Clear when there is no rating', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Rating'), findsOneWidget);
    expect(find.text('Not rated'), findsOneWidget);
    expect(find.text('Clear'), findsNothing);
  });

  testWidgets('shows the rating out of 10 and a Clear button', (tester) async {
    await _pump(tester, value: 8.5);

    expect(find.text('8.5 / 10'), findsOneWidget);
    expect(find.text('Not rated'), findsNothing);
    expect(find.text('Clear'), findsOneWidget);
  });

  testWidgets('shows a whole rating without a decimal', (tester) async {
    await _pump(tester, value: 9);
    expect(find.text('9 / 10'), findsOneWidget);
  });

  testWidgets('slider runs 1 to 10 in half points', (tester) async {
    await _pump(tester);

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 1);
    expect(slider.max, 10);
    expect(slider.divisions, 18);
  });

  testWidgets('slider thumb shows the current rating', (tester) async {
    await _pump(tester, value: 7.5);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 7.5);
  });

  testWidgets('touching the unrated slider reports its resting value', (
    tester,
  ) async {
    double? reported;
    await _pump(tester, onChanged: (v) => reported = v);

    await tester.tap(find.byType(Slider));

    expect(reported, 5.5);
  });

  testWidgets('touching an already-rated slider does not reset it', (
    tester,
  ) async {
    final reported = <double?>[];
    await _pump(tester, value: 8, onChanged: reported.add);

    await tester.tap(find.byType(Slider));

    expect(reported.where((v) => v == null), isEmpty);
    expect(reported.length, lessThanOrEqualTo(1));
  });

  testWidgets('keeps the same height with and without a rating', (
    tester,
  ) async {
    await _pump(tester);
    final unrated = tester.getSize(find.byType(RatingField)).height;

    await _pump(tester, value: 8);
    final rated = tester.getSize(find.byType(RatingField)).height;

    expect(rated, unrated);
  });

  testWidgets('Clear reports null', (tester) async {
    double? reported = 8;
    await _pump(tester, value: 8, onChanged: (v) => reported = v);

    await tester.tap(find.text('Clear'));

    expect(reported, isNull);
  });

  testWidgets('screen readers hear the rating out of 10', (tester) async {
    await _pump(tester);

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.semanticFormatterCallback!(7.5), 'Rated 7.5 out of 10');
    expect(slider.semanticFormatterCallback!(9), 'Rated 9 out of 10');
  });
}
