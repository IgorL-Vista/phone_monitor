import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  late TabController tabController;

  void setController(TabController controller) {
    tabController = controller;
    update();
  }

  void goTo(int index) {
    tabController.animateTo(index, duration: const Duration(milliseconds: 300));
  }
}
