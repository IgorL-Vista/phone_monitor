import 'dart:async';

import 'package:cpu_reader/cpuinfo.dart';
import 'package:cpu_reader/minMaxFreq.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/controllers/cpu_controller.dart';
import 'package:phone_monitor/widgets/cpu_chart.dart';

void main() {
  testWidgets('plots recent CPU samples and unsubscribes on disposal', (
    tester,
  ) async {
    cache.clear();
    addTearDown(cache.clear);
    final stream = StreamController<CpuInfo>.broadcast();
    addTearDown(stream.close);

    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          height: 200,
          width: 400,
          child: CpuChart(
            index: 2,
            stream: stream.stream,
            minMax: MinMaxFrequency<int>(0, 2000),
            cacheCount: 2,
          ),
        ),
      ),
    );

    for (final frequency in [500, 1000, 1500]) {
      stream.add(CpuInfo(currentFrequencies: {2: frequency}));
      await tester.pump();
    }

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('1500 mhz / 2000 mhz'), findsOneWidget);
    expect(cache[2]?.toList(), [1000, 1500]);
    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData.single.spots, [
      const FlSpot(0, 1000),
      const FlSpot(1, 1500),
    ]);

    stream.add(CpuInfo(currentFrequencies: {2: -1}));
    await tester.pump();
    await tester.pump();
    expect(find.text('N/A'), findsNWidgets(2));
    expect(cache[2]?.toList(), [1000, 1500]);

    await tester.pumpWidget(const SizedBox());
    expect(stream.hasListener, isFalse);
    expect(tester.takeException(), isNull);
  });
}
