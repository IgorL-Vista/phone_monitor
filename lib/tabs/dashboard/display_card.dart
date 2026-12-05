import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:phone_monitor/controllers/dashboard_controller.dart';
import 'package:phone_monitor/controllers/homeController.dart';
import 'package:phone_monitor/widgets/custom_card.dart';

class DisplayCard extends GetView<DashboardController> {
  const DisplayCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.find<HomeController>().goTo(3),
      child: CustomCard(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: SvgPicture.asset(
                      'assets/icons/screen_measure.svg',
                      height: 35,
                    ),
                  ),
                ],
              ),
              SizedBox(width: Get.width * 0.05),
              Flexible(
                child: Obx(
                  () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Screen Height', textScaleFactor: 1.2),
                          Text(
                            "${controller.wrapper.value.display?.heightPixels ?? 'N/A'} px",
                            textScaleFactor: 1.2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Screen Width', textScaleFactor: 1.2),
                          Text(
                            "${controller.wrapper.value.display?.widthPixels ?? 'N/A'} px",
                            textScaleFactor: 1.2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Density', textScaleFactor: 1.2),
                          Text(
                            "${controller.wrapper.value.display?.densityDpi ?? 'N/A'} ppi",
                            textScaleFactor: 1.2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Screen Size', textScaleFactor: 1.2),
                          Text(
                            "${controller.wrapper.value.display?.screenSize ?? 'N/A'} inch",
                            textScaleFactor: 1.2,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
