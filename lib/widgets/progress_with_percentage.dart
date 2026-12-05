import 'package:flutter/material.dart';
import 'custom_progress_indicator.dart';

class ProgressWithPercentage extends StatelessWidget {
  final double value;
  final String title;
  final double height;
  const ProgressWithPercentage({
    super.key,
    required this.value,
    required this.title,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontSize: height)),
            Text('$value%', style: TextStyle(fontSize: height)),
          ],
        ),
        const SizedBox(height: 10),
        CustomProgressIndicator(
          type: ProgressIndicatorType.linear,
          value: value / 100,
        ),
      ],
    );
  }
}
