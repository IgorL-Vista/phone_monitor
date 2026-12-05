import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:phone_monitor/controllers/dashboard_controller.dart';
import 'package:phone_monitor/models/display_info.dart';
import 'package:phone_monitor/utils/ad_manager.dart';
import 'package:phone_monitor/widgets/custom_card.dart';

class Display extends StatefulWidget {
  const Display({super.key});

  @override
  _DisplayState createState() => _DisplayState();
}

class _DisplayState extends State<Display> {
  late final BannerAd _bannerAd;
  bool _isBannerAdReady = false;
  bool _adDisposed = false;
  @override
  void initState() {
    super.initState();
    _bannerAd = AdManager.loadSmallBanner(
      () {
        if (!mounted) return;
        setState(() {
          _isBannerAdReady = true;
        });
      },
      (ad, err) {
        if (!mounted) return;
        _isBannerAdReady = false;
        _adDisposed = true;
        ad.dispose();
      },
    );
    _bannerAd.load();
  }

  @override
  void dispose() {
    if (!_adDisposed) _bannerAd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: CustomCard(
        child: GetX<DashboardController>(
          builder: (dbController) {
            final display = dbController.wrapper.value.display;
            if (display == null) {
              return const Center(
                child: Text('Display information unavailable'),
              );
            }
            final displayItems = _buildDisplayList(display);
            return Padding(
              padding: const EdgeInsets.all(22.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isBannerAdReady)
                    Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: _bannerAd.size.width.toDouble(),
                        height: _bannerAd.size.height.toDouble(),
                        child: AdWidget(ad: _bannerAd),
                      ),
                    ),
                  Text("Display", style: Get.theme.textTheme.titleMedium),
                  const Divider(height: 20),
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: displayItems.length,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (_, index) {
                      String dispKey = displayItems.keys.elementAt(index);
                      return Column(
                        children: [
                          Row(
                            children: [
                              Text(dispKey, textScaleFactor: 1.2),
                              SizedBox(
                                width: Get.width * 0.35,
                                child: Text(
                                  displayItems[dispKey]!,
                                  textAlign: TextAlign.left,
                                  textScaleFactor: 1.2,
                                ),
                              ),
                            ],
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          ),
                          const SizedBox(height: 15),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Map<String, String> _buildDisplayList(DisplayInfo info) {
  return <String, String>{
    'Name': info.name,
    'Density': info.density.toString(),
    'Density DPI': info.densityDpi.toString(),
    'Scaled Density': info.scaledDensity.toString(),
    'Height': '${info.heightPixels.toString()} px',
    'Width': '${info.widthPixels.toString()} px',
    'xDpi': '${info.xdpi.toInt().toString()} px',
    'yDpi': '${info.ydpi.toInt().toString()} px',
    'Refresh Rate': '${info.refreshRate.toInt().toString()} fps',
    'HDR': info.isHrd ? 'Yes' : 'No',
  };
}
