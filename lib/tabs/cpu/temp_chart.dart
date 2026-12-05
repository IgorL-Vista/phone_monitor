import 'dart:async';

import 'package:cpu_reader/cpuinfo.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_monitor/controllers/cpu_controller.dart';
import 'package:phone_monitor/widgets/custom_card.dart';
import 'package:phone_monitor/widgets/history_chart.dart';

class TemperatureChart extends StatefulWidget {
  const TemperatureChart({super.key});

  @override
  State<TemperatureChart> createState() => _TemperatureChartState();
}

class _TemperatureChartState extends State<TemperatureChart> {
  late final StreamSubscription<CpuInfo> _streamSubscription;
  var temperature = 0.0;

  @override
  void initState() {
    super.initState();
    _streamSubscription = CpuController.to.stream.listen((cpuData) {
      final currentTemperature = cpuData.cpuTemperature;
      if (currentTemperature == null || !currentTemperature.isFinite) {
        debugPrint('Unable to update CPU chart: invalid temperature data.');
        return;
      }
      while (tempCache.length >= 100) {
        tempCache.removeFirst();
      }
      tempCache.addLast(currentTemperature);
      setState(() {
        temperature = currentTemperature;
      });
    });
  }

  @override
  void dispose() {
    _streamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    'Cpu Temparature',
                    style: Get.theme.textTheme.titleMedium,
                  ),
                  Text(
                    '$temperature °C',
                    style: Get.theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
            const Divider(height: 20),
            SizedBox(
              height: 150,
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                child: HistoryChart(
                  values: tempCache.toList(),
                  minY: 10,
                  maxY: 75,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
