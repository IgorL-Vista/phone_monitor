import 'dart:async';
import 'dart:collection';

import 'package:cpu_reader/cpu_reader.dart';
import 'package:cpu_reader/cpuinfo.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

final androidInfo = DeviceInfoPlugin().androidInfo;
final cache = <int, Queue<double>>{};
final tempCache = Queue<double>();

class CpuController extends GetxController {
  static CpuController get to => Get.find();

  // Device info getter/setter
  final Rx<AndroidDeviceInfo?> _deviceInfo = Rx<AndroidDeviceInfo?>(null);
  AndroidDeviceInfo? get deviceInfo => _deviceInfo.value;
  set deviceInfo(AndroidDeviceInfo? value) {
    _deviceInfo.value = value;
  }

  // CPU information object
  final Rx<CpuInfo> _cpuInfo = CpuInfo().obs..value.numberOfCores = 0;
  CpuInfo get cpuInfo => _cpuInfo.value;

  // Overall CPU usage in percentage
  final _overallUsage = Rx<OverallUsage>(
    OverallUsage(overAll: 0, overAllPerCore: <int, double>{}),
  );
  OverallUsage get overallUsage => _overallUsage.value;
  set overallUsage(OverallUsage value) {
    _overallUsage.value = value;
  }

  // Overall CPU temperature
  final RxDouble? _cpuTemperature = 0.0.obs;
  double? get cpuTemperature => _cpuTemperature?.value;
  set cpuTemperature(double? value) {
    _cpuTemperature?.value = value ?? 0.0;
  }

  Stream<CpuInfo> stream = CpuReader.cpuStream(1000).asBroadcastStream(
    onCancel: (subscription) => subscription.cancel(),
  );
  StreamSubscription<CpuInfo>? _subscription;

  @override
  onInit() async {
    super.onInit();
    _cpuInfo.value = await CpuReader.cpuInfo;
    deviceInfo = await androidInfo;
    if (isClosed) return;
    _subscription = stream.listen((cpuInfo) {
      final usage = calculateOverallUsage(cpuInfo);
      if (usage == null) {
        debugPrint('Unable to calculate CPU usage: invalid frequency data.');
        return;
      }
      _cpuInfo.value = cpuInfo;
      overallUsage = usage;
      cpuTemperature = cpuInfo.cpuTemperature;
      update();
    });
    update();
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}

@visibleForTesting
OverallUsage? calculateOverallUsage(CpuInfo info) {
  final frequencies = info.currentFrequencies;
  final minMax = info.minMaxFrequencies;
  if (frequencies == null || frequencies.isEmpty || minMax == null) {
    return null;
  }

  final overAllPerCore = <int, double>{};
  var totalCurrentUsage = 0.0;
  var totalMax = 0.0;
  for (final entry in frequencies.entries) {
    final max = minMax[entry.key]?.max;
    if (entry.value < 0 || max is! num || !max.isFinite || max <= 0) {
      continue;
    }
    totalCurrentUsage += entry.value;
    totalMax += max;
    overAllPerCore[entry.key] = (entry.value * 100 / max).truncateToDouble();
  }
  if (overAllPerCore.isEmpty) return null;

  return OverallUsage(
    overAll: (totalCurrentUsage * 100 / totalMax).truncateToDouble(),
    overAllPerCore: overAllPerCore,
  );
}

class OverallUsage {
  final double overAll;
  final Map<int, double> overAllPerCore;

  OverallUsage({required this.overAll, required this.overAllPerCore});
}
