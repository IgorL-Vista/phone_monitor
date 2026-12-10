import 'dart:async';
import 'package:battery_info_v2/battery_info_plugin.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:disk_space_plus/disk_space_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:phone_monitor/models/dashboard_wrapper.dart';
import 'package:phone_monitor/utils/native_comms.dart';

class DashboardController extends GetxController {
  static DashboardController get to => Get.find();
  final deviceInfoPlugin = DeviceInfoPlugin().androidInfo;
  final _diskSpace = DiskSpacePlus();
  final Rx<AndroidDeviceInfo?> _deviceInfo = Rx<AndroidDeviceInfo?>(null);
  AndroidDeviceInfo? get deviceInfo => _deviceInfo.value;
  set deviceInfo(AndroidDeviceInfo? value) {
    _deviceInfo.value = value;
  }

  Timer? _timer;
  double totalPhysicalMemory = 0;
  double totalDiskSpace = 0;

  // Dashboard wrapper observable
  final wrapper = DashboardInfoWrapper().obs
    ..value.totalRamUsage = 100
    ..value.display
    ..value.battery
    ..value.diskSpaceUsedInPersent = 100
    ..value.totalDiskSpaceAvailable = 0.0;

  @override
  void onInit() async {
    super.onInit();
    deviceInfo = await deviceInfoPlugin;
    totalPhysicalMemory = await NativeComms.getTotalMemory();
    final totalDiskSpaceMb = await _diskSpace.getTotalDiskSpace;
    if (totalDiskSpaceMb == null) {
      debugPrint('Unable to retrieve total disk space.');
      return;
    }
    totalDiskSpace = (totalDiskSpaceMb / 1024).toPrecision(2);
    var display = await NativeComms.getDisplayData();
    var battery = await BatteryInfoPlugin().androidBatteryInfo;
    if (isClosed) return;
    wrapper.update((value) {
      if (value == null) return;
      value.display = display;
      if (battery != null) {
        value.battery = battery;
      } else {
        debugPrint('Unable to retrieve battery information.');
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), dashboardHandler);
  }

  /// This handles the retrieval of the Dashboard relevant information,
  /// such as RAM memory, storage and battery life
  void dashboardHandler(Timer timer) async {
    if (totalPhysicalMemory <= 0 || totalDiskSpace <= 0) {
      debugPrint('Unable to calculate usage: invalid device capacity.');
      return;
    }
    var totalVirtualAvailable = await NativeComms.getAvailableMemory();
    if (totalVirtualAvailable < 0 || !totalVirtualAvailable.isFinite) {
      debugPrint('Unable to retrieve available memory.');
      return;
    }
    var totalMemoryUsedInPersent = calcMemoryUsage(
      totalPhysicalMemory,
      (totalPhysicalMemory - totalVirtualAvailable),
    );
    final freeDiskSpaceMb = await _diskSpace.getFreeDiskSpace;
    if (freeDiskSpaceMb == null || freeDiskSpaceMb < 0) {
      debugPrint('Unable to retrieve free disk space.');
      return;
    }
    final totalDiskSpaceAvailable = (freeDiskSpaceMb / 1024).toPrecision(2);
    var diskSpaceUsedInPersent = await calcDiskSpaceUsed(
      totalDiskSpace,
      totalDiskSpaceAvailable,
    );
    var battery = await BatteryInfoPlugin().androidBatteryInfo;
    if (isClosed) return;

    /// Runs an update on the [DashboardWrapper.obs]
    wrapper.update((value) {
      if (value == null) return;
      // RAM memory
      value.totalRamUsage = totalMemoryUsedInPersent;
      value.totalSpaceAvailable = totalPhysicalMemory;

      // Disk space
      value.diskSpaceUsed = (totalDiskSpace - totalDiskSpaceAvailable)
          .toPrecision(2);
      value.diskSpaceUsedInPersent = diskSpaceUsedInPersent;
      value.totalDiskSpaceAvailable = totalDiskSpaceAvailable;
      if (battery != null) {
        value.battery = battery;
      } else {
        debugPrint('Unable to retrieve battery information.');
      }
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}

/// Calculate disk space used from [total] and [free]
Future<int> calcDiskSpaceUsed(double total, double free) async {
  if (!total.isFinite || total <= 0 || !free.isFinite) {
    throw ArgumentError('Disk capacity must be positive and finite.');
  }
  final used = total - free;
  return used * 100 ~/ total;
}

/// Calculate current memory usagr from [totalPhysicalMemory] and [virtualMemory]
int calcMemoryUsage(double totalPhysicalMemory, double virtualMemory) {
  if (!totalPhysicalMemory.isFinite ||
      totalPhysicalMemory <= 0 ||
      !virtualMemory.isFinite) {
    throw ArgumentError('Memory capacity must be positive and finite.');
  }
  return virtualMemory * 100 ~/ totalPhysicalMemory;
}
