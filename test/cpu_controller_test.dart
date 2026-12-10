import 'package:cpu_reader/cpuinfo.dart';
import 'package:cpu_reader/minMaxFreq.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/controllers/cpu_controller.dart';

void main() {
  test('calculates weighted usage using actual core identifiers', () {
    final usage = calculateOverallUsage(
      CpuInfo(
        currentFrequencies: {0: 500, 2: 1500},
        minMaxFrequencies: {
          0: MinMaxFrequency<int>(0, 1000),
          2: MinMaxFrequency<int>(0, 2000),
        },
      ),
    );

    expect(usage?.overAll, 66);
    expect(usage?.overAllPerCore, {0: 50, 2: 75});
  });

  test('rejects missing and invalid frequency data', () {
    expect(calculateOverallUsage(CpuInfo()), isNull);
    expect(
      calculateOverallUsage(
        CpuInfo(currentFrequencies: {0: 500}, minMaxFrequencies: {}),
      ),
      isNull,
    );
    expect(
      calculateOverallUsage(
        CpuInfo(
          currentFrequencies: {0: 500},
          minMaxFrequencies: {0: MinMaxFrequency<int>(0, 0)},
        ),
      ),
      isNull,
    );
  });

  test('excludes unavailable cores without hiding valid measurements', () {
    final usage = calculateOverallUsage(CpuInfo(
      currentFrequencies: {0: 500, 1: -1},
      minMaxFrequencies: {
        0: MinMaxFrequency<int>(0, 1000),
        1: MinMaxFrequency<int>(0, 1000),
      },
    ));

    expect(usage?.overAll, 50);
    expect(usage?.overAllPerCore, {0: 50});
  });
}
