import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class PurchasesController extends GetxController {
  final RxBool paid = false.obs;
  @override
  void onInit() {
    super.onInit();
    Purchases.addCustomerInfoUpdateListener(_updateCustomerInfo);
  }

  void _updateCustomerInfo(CustomerInfo info) {
    paid(info.entitlements.active.isNotEmpty);
  }

  @override
  void onClose() {
    Purchases.removeCustomerInfoUpdateListener(_updateCustomerInfo);
    super.onClose();
  }
}
