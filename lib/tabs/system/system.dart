import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:phone_monitor/tabs/system/system_overview.dart';
import 'package:phone_monitor/utils/ad_manager.dart';
import 'hardware_description.dart';

class System extends StatefulWidget {
  const System({super.key});

  @override
  _SystemState createState() => _SystemState();
}

class _SystemState extends State<System> {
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
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        child: Column(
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
            const SystemOverview(),
            const HardwareDescription(),
            // DismissableAdBanner()
          ],
        ),
      ),
    );
  }
}
