import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/coupon/controller/coupon_controller.dart';
import 'package:shopperz/app/modules/order/views/order_details_screen.dart';
import 'package:shopperz/app/modules/order/views/order_history_screen.dart';
import 'package:shopperz/app/modules/payment/views/payment_failed_screen.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/api_list.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/utils/svg_icon.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/primary_button.dart';
import 'package:shopperz/widgets/textwidget.dart';
import '../../navbar/controller/navbar_controller.dart';
import '../../navbar/views/navbar_view.dart';

class PaymentView extends StatefulWidget {
  final int? orderId;
  final String? slug;
  const PaymentView({super.key, this.orderId, this.slug});
  @override
  _PaymentViewState createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  String? selectedUrl;
  bool isLoading = true;
  MyInAppBrowser? browser;

  @override
  void initState() {
    super.initState();
    final rawToken = (box.read('justToken') ??
            (box.read('token')?.toString().replaceFirst('Bearer ', '') ?? ''))
        .toString();
    final tokenParam =
        rawToken.isNotEmpty ? '?token=${Uri.encodeQueryComponent(rawToken)}' : '';
    selectedUrl =
        "${ApiList.baseUrl}/payment/${widget.slug}/pay/${widget.orderId}$tokenParam";
    _initData(rawToken);
  }

  void _initData(String rawToken) async {
    browser = MyInAppBrowser(orderId: widget.orderId);

    if (Platform.isAndroid) {
      await InAppWebViewController.setWebContentsDebuggingEnabled(true);
    }

    final reqHeaders = <String, String>{};
    if (rawToken.isNotEmpty) {
      reqHeaders['Authorization'] = 'Bearer $rawToken';
    }

    await browser?.openUrlRequest(
      urlRequest: URLRequest(
        url: WebUri(selectedUrl!),
        headers: reqHeaders,
      ),
      settings: InAppBrowserClassSettings(
        browserSettings: InAppBrowserSettings(
          hideUrlBar: true,
          hideToolbarTop: true,
        ),
        webViewSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
          useShouldOverrideUrlLoading: true,
          allowsInlineMediaPlayback: true,
          allowsBackForwardNavigationGestures:
              true, // Enables navigation gestures for iOS
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColor.whiteColor,
        body: Center(
          child: Stack(
            children: [
              isLoading
                  ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColor.primaryColor,
                      ),
                    ),
                  )
                  : const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

class MyInAppBrowser extends InAppBrowser {
  final int? orderId;
  MyInAppBrowser({this.orderId});

  bool _canRedirect = true;

  @override
  Future onBrowserCreated() async {}

  @override
  Future onLoadStart(url) async {
    if (url != null) _pageRedirect(url.toString());
  }

  @override
  Future onLoadStop(url) async {
    if (url != null) _pageRedirect(url.toString());
  }

  @override
  void onLoadError(url, code, message) {}

  @override
  void onUpdateVisitedHistory(Uri? url, bool? isReload) async {
    if (url != null) _pageRedirect(url.toString());
  }

  @override
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(
    navigationAction,
  ) async {
    final uri = navigationAction.request.url;
    if (uri != null) _pageRedirect(uri.toString());
    return NavigationActionPolicy.ALLOW;
  }

  @override
  void onExit() {
    if (_canRedirect) {
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (_, dynamic) async => false,
            child: AlertDialog(
              contentPadding: EdgeInsets.all(10.r),
              content: const PaymentFailedView(),
            ),
          );
        },
      );
    }
  }

  void _pageRedirect(String url) async {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (_canRedirect) {
        final baseHost = Uri.tryParse(ApiList.baseUrl)?.host ?? '';
        final urlHost = Uri.tryParse(url)?.host ?? '';
        final onSite = url.contains(ApiList.baseUrl) ||
            (baseHost.isNotEmpty && urlHost == baseHost);
        // Wait for server-side verification redirect (/payment/successful/ or ?status=success)
        // instead of closing early on /payment/{gateway}/{order}/success before verification runs!
        bool isSuccess = onSite &&
            (url.contains('/payment/successful/') ||
                url.contains('status=success'));
        bool isFailed = onSite &&
            (url.contains('status=fail') || url.contains('/payment/fail'));
        bool isCancel = onSite &&
            (url.contains('status=cancel') || url.contains('/payment/cancel'));
        bool isBack = onSite && url.contains('checkout/payment');

        if (isSuccess || isFailed || isCancel || isBack) {
          _canRedirect = false;
          close();
        }

        if (isSuccess) {
          _canRedirect = false;
          close();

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
                              if (orderId != null) {
                                Get.off(
                                  () => OrderDetailsScreen(
                                    id: orderId.toString(),
                                  ),
                                );
                              } else {
                                Get.off(() => const OrderHistoryScreen());
                              }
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
            "YOUR_PAYMENT_HAS_BEEN_CONFIRMED".tr,
            AppColor.success,
          );
        } else if (isFailed || isCancel || isBack) {
          Get.back();
          customSnackbar("ERROR".tr, "PAYMENT_FAILED".tr, AppColor.error);
        }
      }
    });
  }
}
