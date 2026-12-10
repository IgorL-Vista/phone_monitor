import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phone_monitor/controllers/cpu_controller.dart';
import 'package:phone_monitor/widgets/custom_card.dart';
import 'package:system_info2/system_info2.dart';
import "package:collection/collection.dart";

class CpuOverview extends StatelessWidget {
  const CpuOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Container(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('CPU Overview', style: Get.theme.textTheme.titleMedium),
                GetX<CpuController>(
                  builder: (controller) => controller.cpuTemperature != -1
                      ? Text(
                          "${controller.overallUsage.overAll}%",
                          style: Get.theme.textTheme.titleMedium,
                        )
                      : const SizedBox(),
                ),
              ],
            ),
            const Divider(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/cpu_hardware.svg',
                      height: 20.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 5),
                    const Text('Cpu Hardware'),
                  ],
                ),
                Text(
                  SysInfo.cores.first.vendor.isEmpty
                      ? 'N/A'
                      : SysInfo.cores.first.vendor,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/cpu_cores.svg',
                      height: 20.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 5),
                    const Text('Cpu Cores'),
                  ],
                ),
                GetX<CpuController>(
                  builder: (controller) => Text(
                    controller.cpuInfo.numberOfCores?.toString() ?? 'N/A',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/architecture.svg',
                      height: 20.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 5),
                    const Text('Architecture'),
                  ],
                ),
                Text(SysInfo.cores.first.architecture.name),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/abi.svg',
                      height: 20.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 5),
                    const Text('ABIs'),
                  ],
                ),
                GetX<CpuController>(
                  builder: (cpuController) => Text(
                    cpuController.deviceInfo?.supportedAbis.join(', ') ?? 'N/A',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/cpu_frequency.svg',
                      height: 20.0,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 5),
                    const Text('Frequencies'),
                  ],
                ),
                GetX<CpuController>(
                  builder: (cpuController) => ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: Get.width * 0.4),
                    child: Text(
                      _getGroupedFreq(cpuController),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getGroupedFreq(CpuController cpuController) {
    final frequencies = cpuController.cpuInfo.minMaxFrequencies;
    if (frequencies == null || frequencies.isEmpty) return 'N/A';
    var groupedByMax = groupBy(frequencies.values, (obj) => obj.max);

    var joined = groupedByMax.entries
        .map((entry) => "${entry.value.length} x ${entry.key} Mhz")
        .join(', ');

    return joined;
  }
}
