import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/widgets/custom_progress_indicator.dart';

void main() {
  testWidgets('continues from the displayed value when the target changes', (
    tester,
  ) async {
    Widget indicator(double value) => MaterialApp(
      home: CustomProgressIndicator(
        type: ProgressIndicatorType.circular,
        value: value,
      ),
    );

    await tester.pumpWidget(indicator(1));
    await tester.pump(const Duration(milliseconds: 125));
    final before = tester
        .widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        )
        .value;

    await tester.pumpWidget(indicator(0.5));
    final after = tester
        .widget<CircularProgressIndicator>(
          find.byType(CircularProgressIndicator),
        )
        .value;
    expect(after, closeTo(before!, 0.0001));

    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          )
          .value,
      0.5,
    );
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
