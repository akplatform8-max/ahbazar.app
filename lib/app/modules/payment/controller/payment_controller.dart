import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/coupon/controller/coupon_controller.dart';
import 'package:shopperz/app/modules/navbar/controller/navbar_controller.dart';
import 'package:shopperz/app/modules/navbar/views/navbar_view.dart';
import 'package:shopperz/app/modules/order/views/order_details_screen.dart';
import 'package:shopperz/app/modules/payment/model/paymet_method.dart';
import 'package:shopperz/app/modules/payment/views/payment_gateway_screen.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:shopperz/data/remote_services/remote_services.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/utils/svg_icon.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/primary_button.dart';
import 'package:shopperz/widgets/textwidget.dart';

class PaymentControllr extends GetxController {
  final paymentModel = PaymentMethodModel().obs;
  final paymentList = <Datum>[].obs;
  final paymentMethodIndex = RxInt(-1);
  final paymentMethodId = 1.obs;

  final isLoading = false.obs;
  final manualTrxController = TextEditingController();

  final authController = Get.put(AuthController());

  Datum? get selectedPayment {
    final list = paymentModel.value.data;
    final idx = paymentMethodIndex.value;
    if (list == null || idx < 0 || idx >= list.length) return null;
    return list[idx];
  }

  Future<void> fetchPaymentMethods() async {
    final result = await RemoteServices().fetchPaymentMethods();

    result.fold((error) => error, (payment) {
      final allGateways = payment.data ?? <Datum>[];
      final allowCod = authController.cashOnDelivery != '10';
      final allowOnline = authController.onlinePayment != '10';

      final filtered = <Datum>[];
      for (final gw in allGateways) {
        final slug = (gw.slug ?? '').toLowerCase();
        if (slug == 'cashondelivery') {
          if (allowCod) filtered.add(gw);
        } else if (gw.isManual || slug == 'manual') {
          // Manual payment methods enabled by Admin always show beside Cash On Delivery
          filtered.add(gw);
        } else if (slug == 'credit') {
          filtered.add(gw);
        } else {
          if (allowOnline) filtered.add(gw);
        }
      }

      paymentList.assignAll(filtered);
      paymentModel.value = PaymentMethodModel(data: List<Datum>.from(filtered));
      paymentModel.refresh();
    });
  }

  confirmOrder({
    required String slug,
    required double subTotal,
    required double shippingCharge,
    required double tax,
    required double total,
    required int shippingId,
    required int billingId,
    required int outletId,
    required int couponId,
    required int orderType,
    required int source,
    required int paymentMethod,
    required String products,
    required double discount,
    String? manualMethodName,
    String? manualAccountNumber,
    String? manualTrxId,
  }) async {
    isLoading(true);
    try {
      final response = await RemoteServices().confirmOrder(
        subTotal: subTotal,
        shippingCharge: shippingCharge,
        tax: tax,
        total: total,
        shippingId: shippingId,
        billingId: billingId,
        outletId: outletId,
        couponId: couponId,
        orderType: orderType,
        source: source,
        discount: discount,
        paymentMethod: paymentMethod,
        products: products,
        manualMethodName: manualMethodName,
        manualAccountNumber: manualAccountNumber,
        manualTrxId: manualTrxId,
      );

      if (response != null && response.statusCode == 201) {
        isLoading(false);
        final int orderId = response.data['data']['id'];
        final isManualDirect =
            manualTrxId != null && manualTrxId.trim().isNotEmpty;

        if (isManualDirect) {
          manualTrxController.clear();
          if (Get.isRegistered<CartController>()) {
            Get.find<CartController>().cartItems.clear();
          }
          box.write("applyCoupon", false);
          if (Get.isRegistered<CouponController>()) {
            Get.find<CouponController>().applyCouponStatus.value = false;
          }

          final navController = Get.put(NavbarController());
          Get.offAll(() => const NavBarView());
          navController.selectPage(0);

          Get.dialog(
            barrierDismissible: false,
            Dialog(
              insetPadding: EdgeInsets.all(10.r),
              backgroundColor: Colors.transparent,
              child: Stack(
                children: [
                  Container(
                    height: 318.h,
                    width: 328.w,
                    decoration: BoxDecoration(
                      color: AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.r),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          TextWidget(
                            text: 'Thank you for your order!'.tr,
                            color: AppColor.textColor,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          Image.asset(
                            AppImages.oderConfirm,
                            height: 120.h,
                            width: 120.w,
                          ),
                          TextWidget(
                            text: 'Your order is confirmed.'.tr,
                            color: AppColor.textColor,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          InkWell(
                            onTap: () {
                              Get.off(
                                () => OrderDetailsScreen(id: orderId.toString()),
                              );
                            },
                            child: PrimaryButton(
                              text: 'Go to order details'.tr,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16.h,
                    right: 16.w,
                    child: InkWell(
                      onTap: () {
                        Get.back();
                      },
                      child: SvgPicture.asset(
                        SvgIcon.close,
                        height: 24.h,
                        width: 24.w,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );

          customSnackbar(
            "SUCCESS".tr,
            "Order placed successfully! Trx ID submitted.".tr,
            AppColor.success,
          );
        } else {
          Get.to(() => PaymentView(orderId: orderId, slug: slug));
        }
      } else {
        isLoading(false);
        customSnackbar("ERROR".tr, "SOMETHING_WRONG".tr, AppColor.error);
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, "SOMETHING_WRONG".tr, AppColor.error);
    }
  }

  @override
  void onInit() {
    fetchPaymentMethods();
    authController.getSetting();
    super.onInit();
  }
}
