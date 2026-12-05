import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phone_monitor/controllers/themeController.dart';
import 'package:settings_ui/settings_ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool lockInBackground = Get.isDarkMode;
  String theme = Get.isDarkMode ? 'Dark Theme' : 'Light Theme';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings UI')),
      body: SettingsList(
        sections: [
          SettingsSection(
            title: const Text('Theme'),
            tiles: [
              SettingsTile.switchTile(
                title: Text(theme),
                leading: const Icon(Icons.phonelink_lock),
                initialValue: lockInBackground,
                onToggle: (bool value) {
                  setState(() {
                    lockInBackground = !lockInBackground;
                    theme = Get.isDarkMode ? 'Light Theme' : 'Dark Theme';
                    ThemeController.to.setThemeMode(
                        Get.isDarkMode ? ThemeMode.light : ThemeMode.dark);
                  });
                },
              ),
            ],
          ),
          SettingsSection(
            title: const Text('Misc'),
            tiles: [
              SettingsTile(
                  title: const Text('Rate'),
                  leading: const Icon(Icons.star),
                  onPressed: (context) async {
                    try {
                      await InAppReview.instance.openStoreListing();
                    } on PlatformException catch (error) {
                      debugPrint('Unable to open app store: $error');
                      if (context.mounted) {
                        Get.snackbar('Store unavailable', 'Could not open the app store.');
                      }
                    }
                  },
                  description: const Text("Please rate the app on Play Store")),
              // SettingsTile(
              //     title: 'Remove Ads',
              //     leading: const Icon(Icons.star),
              //     onPressed: (context) async {
              //       await PurchaseApi.init(
              //           id: "843736f5bc494f0caf9293b7b431f397");
              //       final packages =
              //           await PurchaseApi.fetchOffersByIds(PurchaseApi.allIds);
              //       Get.bottomSheet(
              //         PaywallWidget(
              //           packages: packages
              //               .map((offer) => offer.availablePackages)
              //               .expand((pair) => pair)
              //               .toList(),
              //           title: "Remove ads",
              //           description: "Remove ads and support developer ",
              //           onClickedPackage: (package) async {
              //             await PurchaseApi.purchasePackage(package);
              //             Get.back();
              //           },
              //         ),
              //       );
              //     },
              //     subtitle: "Remove ads and support the developer")
            ],
          ),
          CustomSettingsSection(
            child: Column(
              children: [
                const Padding(
                    padding: EdgeInsets.only(top: 22, bottom: 8),
                    child: Icon(
                      Icons.settings,
                      color: Color(0xFF777777),
                      size: 40,
                    )),
                FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          'Version: ${snapshot.requireData.version}',
                          style: const TextStyle(color: Color(0xFF777777)),
                        );
                      }
                      return const Text(
                        'Version: N/A',
                        style: TextStyle(color: Color(0xFF777777)),
                      );
                    }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
