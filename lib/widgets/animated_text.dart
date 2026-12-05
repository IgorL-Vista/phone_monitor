import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AnimatedTextWidget extends StatefulWidget {
  final String animatedText;
  final String staticText;

  @override
  _AnimatedTextWidgetState createState() => _AnimatedTextWidgetState();
  const AnimatedTextWidget({
    super.key,
    required this.staticText,
    required this.animatedText,
  });
}

class _AnimatedTextWidgetState extends State<AnimatedTextWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  late final Animation<String> animation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    animation = TypewriterTween(end: widget.animatedText).animate(controller);
    controller.repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Text(
          '${widget.staticText}${animation.value}',
          style: TextStyle(
            fontSize: 20,
            color: Get.isDarkMode ? Colors.blue : Colors.amber,
          ),
        );
      },
    );
  }
}

class TypewriterTween extends Tween<String> {
  TypewriterTween({String begin = '', required String end})
    : super(begin: begin, end: end);

  @override
  String lerp(double t) {
    final target = end!;
    var cutoff = (target.length * t).round();
    return target.substring(0, cutoff);
  }
}
