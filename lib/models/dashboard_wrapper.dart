import 'package:battery_info_v2/model/android_battery_info.dart';
import 'package:phone_monitor/models/display_info.dart';

class DashboardInfoWrapper {
  int totalRamUsage = 100;
  DisplayInfo? display;
  AndroidBatteryInfo battery = AndroidBatteryInfo()
    ..batteryLevel = 0
    ..voltage = -1;
  int diskSpaceUsedInPersent = 100;
  double diskSpaceUsed = 0;
  double totalSpaceAvailable = 0;
  double totalDiskSpaceAvailable = 0;
}
