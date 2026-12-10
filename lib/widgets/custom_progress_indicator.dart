import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum ProgressIndicatorType { circular, linear }

class CustomProgressIndicator extends StatefulWidget {
  const CustomProgressIndicator({
    super.key,
    required this.type,
    required this.value,
  });

  final ProgressIndicatorType type;
  final double value;

  @override
  _CustomProgressIndicatorState createState() =>
      _CustomProgressIndicatorState();
}

class _CustomProgressIndicatorState extends State<CustomProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Tween<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    )..forward();

    _animation = Tween<double>(begin: 0, end: widget.value);
  }

  @override
  void didUpdateWidget(CustomProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    final beginValue = _animation.evaluate(_controller);

    _animation = Tween<double>(begin: beginValue, end: widget.value);
    _controller
      ..value = 0
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildIndicator(BuildContext context, Widget? child) {
    switch (widget.type) {
      case ProgressIndicatorType.circular:
        return CircularProgressIndicator(
          value: _animation.evaluate(_controller),
        );
      case ProgressIndicatorType.linear:
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            minHeight: 10,
            backgroundColor: Get.isDarkMode
                ? Get.theme.scaffoldBackgroundColor
                : Colors.blue[50],
            value: _animation.evaluate(_controller),
            valueColor: AlwaysStoppedAnimation<Color>(Get.theme.primaryColor),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _controller, builder: _buildIndicator);
  }
}
