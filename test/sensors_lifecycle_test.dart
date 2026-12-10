import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/tabs/sensors/sensors.dart';

void main() {
  testWidgets('does not start listening after disposal', (tester) async {
    const device = MethodChannel('com.twarkapps.phone_monitor/device_info');
    const events = MethodChannel('com.twarkapps.phone_monitor/sensor_stream');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var listenCount = 0;
    messenger.setMockMethodCallHandler(device, (call) async {
      expect(call.method, 'getSensorsList');
      return <String, List<dynamic>>{};
    });
    messenger.setMockMethodCallHandler(events, (call) async {
      if (call.method == 'listen') listenCount++;
      return null;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(device, null);
      messenger.setMockMethodCallHandler(events, null);
    });

    await tester.pumpWidget(const MaterialApp(home: Sensors()));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 600));

    expect(listenCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an error when the platform cannot load sensors', (
    tester,
  ) async {
    const device = MethodChannel('com.twarkapps.phone_monitor/device_info');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(device, (call) async {
      throw PlatformException(code: 'unavailable');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(device, null));

    await tester.pumpWidget(const MaterialApp(home: Sensors()));
    await tester.pump();

    expect(find.text('Sensor information unavailable'), findsOneWidget);
    expect(tester.takeException(), isA<PlatformException>());
    await tester.pumpWidget(const SizedBox());
  });
}
