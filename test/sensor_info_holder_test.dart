import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/tabs/sensors/sensor_info_holder.dart';

void main() {
  Map<String, String> sensorData() => {
    'name': 'Sensor',
    'type': '1',
    'vendorName': 'Vendor',
    'version': '1',
    'power': '1',
    'resolution': '1',
    'maxRange': '1',
    'maxDelay': '1',
    'minDelay': '1',
    'reportingMode': '0',
    'isWakeup': 'false',
    'isDynamic': 'false',
    'highestDirectReportRateValue': '0',
    'fifoMaxEventCount': '0',
    'fifoReservedEventCount': '0',
  };

  test('parses sensor data and names unknown types', () {
    final data = sensorData();
    expect(SensorInfoHolder.fromMap(data).type, 'Accelerometer (1)');
    data['type'] = '999';
    expect(SensorInfoHolder.fromMap(data).type, 'Unknown (999)');
  });

  test('reports missing sensor fields', () {
    final data = sensorData()..remove('name');
    expect(() => SensorInfoHolder.fromMap(data), throwsFormatException);
  });
}
