import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchaseApi {
  static const _apiKey = 'PyVDfkGBthsQNbsDGHqfEaaDEVcKaJiD';

  static const adsRemoval = 'Ads removal';
  static const adsRemovalAndSupport = 'Ads removal and support';

  static const allIds = [adsRemoval, adsRemovalAndSupport];

  static Future<void> init({required String id}) async {
    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);
    await Purchases.configure(PurchasesConfiguration(_apiKey)..appUserID = id);
  }

  static Future<List<Offering>> fetchOffersByIds(List<String> ids) async {
    final offers = await fetchOffers();
    return offers.where((offer) => ids.contains(offer.identifier)).toList();
  }

  static Future<List<Offering>> fetchOffers({bool all = true}) async {
    final offerings = await Purchases.getOfferings();

    if (!all) {
      final current = offerings.current;
      return current == null ? [] : [current];
    }
    return offerings.all.values.toList();
  }

  static Future<bool> purchasePackage(Package package) async {
    try {
      await Purchases.purchase(PurchaseParams.package(package));
      return true;
    } on PlatformException catch (error) {
      if (PurchasesErrorHelper.getErrorCode(error) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      rethrow;
    }
  }
}
