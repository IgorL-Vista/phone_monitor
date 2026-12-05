import 'dart:async';
import 'dart:collection';

import 'package:cpu_reader/cpuinfo.dart';
import 'package:cpu_reader/minMaxFreq.dart';
import 'package:flutter/material.dart';
import 'package:phone_monitor/controllers/cpu_controller.dart';
import 'package:phone_monitor/widgets/history_chart.dart';

class CpuChart extends StatefulWidget {
  const CpuChart({
    super.key,
    required this.index,
    required this.stream,
    required this.minMax,
    this.cacheCount = 50,
    this.themMode,
  }) : assert(cacheCount > 1);

  final int index;
  final Stream<CpuInfo> stream;
  final MinMaxFrequency minMax;
  final int cacheCount;
  final ThemeMode? themMode;

  @override
  State<CpuChart> createState() => _CpuChartState();
}

class _CpuChartState extends State<CpuChart> {
  late StreamSubscription<CpuInfo> _streamSubscription;
  var utilisation = '0%';
  var currentOutOfMax = 'N/A';

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(CpuChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stream != widget.stream) {
      _streamSubscription.cancel();
      _listen();
    }
  }

  void _listen() {
    _streamSubscription = widget.stream.listen((cpuData) {
      final currentFreq = cpuData.currentFrequencies?[widget.index];
      final max = widget.minMax.max;
      if (currentFreq == null ||
          currentFreq < 0 ||
          max is! num ||
          !max.isFinite ||
          max <= 0) {
        setState(() {
          utilisation = 'N/A';
          currentOutOfMax = 'N/A';
        });
        return;
      }

      final history = cache.putIfAbsent(widget.index, Queue<double>.new);
      while (history.length >= widget.cacheCount) {
        history.removeFirst();
      }
      history.addLast(currentFreq.toDouble());
      setState(() {
        utilisation = '${(currentFreq * 100 / max).truncate()}%';
        currentOutOfMax = '$currentFreq mhz / $max mhz';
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
    final max = widget.minMax.max;
    if (max is! num || !max.isFinite || max <= 0) {
      return const Center(child: Text('CPU frequency unavailable'));
    }

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [Text(utilisation), Text(currentOutOfMax)],
          ),
        ),
        const SizedBox(height: 5),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: HistoryChart(
              values: cache[widget.index]?.toList() ?? const [],
              minY: 0,
              maxY: max.toDouble() + 150,
              visibleCount: widget.cacheCount,
            ),
          ),
        ),
      ],
    );
  }
}
