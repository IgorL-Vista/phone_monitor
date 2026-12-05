import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/controllers/dashboard_controller.dart';

void main() {
  test('calculates memory and disk usage percentages', () async {
    expect(calcMemoryUsage(8000, 3000), 37);
    expect(await calcDiskSpaceUsed(100, 25), 75);
  });

  test('rejects invalid capacity rather than dividing by zero', () async {
    expect(() => calcMemoryUsage(0, 1), throwsArgumentError);
    await expectLater(calcDiskSpaceUsed(0, 1), throwsArgumentError);
  });
}
