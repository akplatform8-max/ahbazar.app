import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/payment/controller/payment_controller.dart';
import 'package:shopperz/app/modules/payment/widgets/payment.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/app/modules/shipping/controller/show_address_controller.dart';
import 'package:shopperz/widgets/appbar3.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/devider.dart';
import 'package:shopperz/widgets/loader/loader.dart';
import 'package:shopperz/widgets/textwidget.dart';
import '../../../../config/theme/app_color.dart';
import '../../../../main.dart';
import '../../../../utils/helper.dart/currency_formatter.dart';
import '../../../../utils/svg_icon.dart';
import '../../../../widgets/textwidget_with_currency.dart';
import '../../cart/controller/cart_controller.dart';
import '../../coupon/controller/coupon_controller.dart';
import '../../coupon/views/apply_coupon_screen.dart';
import '../../shipping/widgets/order_summary.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen(this.isDelivery, {super.key});
  final bool? isDelivery;
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool paymentSelected = false;

  final cartController = Get.find<CartController>();
  final couponController = Get.put(CouponController());
  final paymentController = Get.put(PaymentControllr());
  final showAddressController = Get.find<ShowAddressController>();
  final authController = Get.put(AuthController());
  final profileController = Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    paymentController.fetchPaymentMethods();
    profileController.getProfile();
    paymentController.paymentMethodIndex.value = -1;
    paymentController.manualTrxController.clear();
  }

  openCoupon() {
    return showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isDismissible: true,
      isScrollControlled: true,
      context: context,
      builder:
          (context) => Padding(
            padding: MediaQuery.of(context).viewInsets,
            child: const ApplyCouponScreen(),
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
      child: Stack(
        alignment: Alignment.center,
        children: [
          Scaffold(
            backgroundColor: AppColor.primaryBackgroundColor,
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(48.h),
              child: AppBarWidget3(text: 'Payment Information'.tr),
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(top: 26.h, left: 16.w, right: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      text: 'Select Payment Method'.tr,
                      color: AppColor.textColor,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: 16.h),
                    Obx(
                      () =>
                          paymentController.paymentModel.value.data == null
                              ? const SizedBox()
                              : StaggeredGrid.count(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16.h,
                                crossAxisSpacing: 16.w,
                                children: [
                                  for (
                                    int i = 0;
                                    i <
                                        paymentController
                                            .paymentModel
                                            .value
                                            .data!
                                            .length;
                                    i++
                                  )
                                    if (paymentController
                                                .paymentModel
                                                .value
                                                .data![i]
                                                .name!
                                                .toLowerCase() !=
                                            'credit' ||
                                        (double.tryParse(
                                              profileController
                                                      .profileModel
                                                      ?.data
                                                      ?.balance
                                                      ?.toString() ??
                                                  '0',
                                            ) ??
                                            0.0) >=
                                            (cartController.totalPrice > 0 &&
                                                    couponController
                                                            .applyCouponStatus
                                                            .value ==
                                                        true
                                                ? ((cartController.totalPrice +
                                                        cartController
                                                            .totalTax +
                                                        (widget.isDelivery ==
                                                                false
                                                            ? 0
                                                            : (cartController
                                                                    .productShippingCharge +
                                                                cartController
                                                                    .shippingAreaCost
                                                                    .value))) -
                                                    (double.parse(
                                                      couponController
                                                          .applyCouponModel
                                                          .value
                                                          .data!
                                                          .convertDiscount
                                                          .toString(),
                                                    )))
                                                : (cartController.totalPrice +
                                                        cartController
                                                            .totalTax) +
                                                    (widget.isDelivery == false
                                                        ? 0
                                                        : (cartController
                                                                .productShippingCharge +
                                                            cartController
                                                                .shippingAreaCost
                                                                .value))))
                                      GestureDetector(
                                        onTap: () {
                                          paymentController
                                              .paymentMethodIndex
                                              .value = i;
                                          paymentController
                                              .paymentMethodId
                                              .value = paymentController
                                                  .paymentModel
                                                  .value
                                                  .data![i]
                                                  .id!;
                                        },
                                        child: Obx(
                                          () => PaymentWidget(
                                            name:
                                                paymentController
                                                    .paymentModel
                                                    .value
                                                    .data![i]
                                                    .name,
                                            image:
                                                paymentController
                                                    .paymentModel
                                                    .value
                                                    .data![i]
                                                    .image,
                                            selected:
                                                paymentController
                                                    .paymentMethodIndex
                                                    .value ==
                                                i,
                                          ),
                                        ),
                                      ),
                                ],
                              ),
                    ),
                    Obx(() {
                      final selected = paymentController.selectedPayment;
                      if (selected == null || !selected.isManual) {
                        return const SizedBox.shrink();
                      }
                      final acctNum = (selected.accountNumber ?? '').trim();
                      final acctType = (selected.accountType ?? '').trim();
                      final instr = (selected.instruction ?? '').trim();
                      return Container(
                        margin: EdgeInsets.only(top: 16.h),
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8F6),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColor.primaryColor.withOpacity(0.35),
                            width: 1.r,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  height: 36.h,
                                  width: 58.w,
                                  padding: EdgeInsets.all(4.r),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: selected.image ?? '',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      TextWidget(
                                        text: acctType.isNotEmpty
                                            ? '${selected.name ?? ""} ($acctType)'
                                            : (selected.name ?? ''),
                                        color: AppColor.textColor,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      SizedBox(height: 2.h),
                                      TextWidget(
                                        text: 'Manual Payment'.tr,
                                        color: AppColor.textColor1,
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (acctNum.isNotEmpty) ...[
                              SizedBox(height: 12.h),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 9.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: AppColor.primaryColor.withOpacity(
                                      0.25,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: SelectableText(
                                        acctNum,
                                        style: TextStyle(
                                          fontFamily: 'Urbanist',
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColor.textColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Clipboard.setData(
                                          ClipboardData(text: acctNum),
                                        );
                                        customSnackbar(
                                          'Copied'.tr,
                                          acctNum,
                                          AppColor.success,
                                        );
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 5.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColor.primaryColor
                                              .withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                        ),
                                        child: TextWidget(
                                          text: 'Copy'.tr,
                                          color: AppColor.primaryColor,
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (instr.isNotEmpty) ...[
                              SizedBox(height: 10.h),
                              TextWidget(
                                text: instr,
                                color: AppColor.textColor1,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                            SizedBox(height: 12.h),
                            TextWidget(
                              text: 'Transaction ID (Trx ID) *'.tr,
                              color: AppColor.textColor,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: 6.h),
                            TextFormField(
                              controller: paymentController.manualTrxController,
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColor.textColor,
                              ),
                              decoration: InputDecoration(
                                hintText:
                                    'Enter your Trx ID (e.g. 9AB12CD34E)'.tr,
                                hintStyle: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 13.sp,
                                  color: Colors.grey.shade500,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 12.h,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: AppColor.primaryColor,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    SizedBox(height: 24.h),
                    const DeviderWidget(),
                    SizedBox(height: 24.h),
                    InkWell(
                      onTap: () {
                        openCoupon();
                      },
                      child: Obx(
                        () => Container(
                          height: 67.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColor.whiteColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color:
                                  couponController.applyCouponStatus.value ==
                                          true
                                      ? AppColor.greenColor
                                      : AppColor.blueBorderColor,
                              width: 1.r,
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12.r),
                            child: Center(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        SvgIcon.coupon,
                                        color:
                                            couponController
                                                        .applyCouponStatus
                                                        .value ==
                                                    true
                                                ? AppColor.greenColor
                                                : null,
                                        height: 24.h,
                                        width: 24.h,
                                      ),
                                      SizedBox(width: 12.w),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          couponController
                                                      .applyCouponStatus
                                                      .value ==
                                                  false
                                              ? TextWidget(
                                                text:
                                                    'Apply Promo, Coupon or Voucher'
                                                        .tr,
                                                color: AppColor.blueBorderColor,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              )
                                              : TextWidget(
                                                text: 'Coupon Applied'.tr,
                                                color: AppColor.greenColor,
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w600,
                                              ),
                                          SizedBox(height: 4.h),
                                          couponController
                                                      .applyCouponStatus
                                                      .value ==
                                                  false
                                              ? TextWidget(
                                                text:
                                                    'Get discount with your order'
                                                        .tr,
                                                color: AppColor.textColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w400,
                                              )
                                              : TextWidgetWithCurrency(
                                                text:
                                                    '${'You saved'.tr} ${formatPriceWithCurrency(double.tryParse(couponController.applyCouponModel.value.data?.convertDiscount?.toString() ?? "0") ?? 0.0)}',
                                                color: AppColor.textColor,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w400,
                                              ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  couponController.applyCouponStatus.value ==
                                          false
                                      ? SvgPicture.asset(
                                        SvgIcon.forwardCoupon,
                                        height: 24.h,
                                        width: 24.h,
                                      )
                                      : InkWell(
                                        onTap: () {
                                          box.write("applyCoupon", false);
                                          couponController
                                              .applyCouponStatus
                                              .value = box.read("applyCoupon");
                                        },
                                        child: SvgPicture.asset(
                                          SvgIcon.remove,
                                          height: 24.h,
                                          width: 24.h,
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    Obx(
                      () => OrderSummay(
                        subTotal: cartController.totalPrice,
                        tax: cartController.totalTax,
                        shippingCharge:
                            widget.isDelivery == false
                                ? "0"
                                : (cartController.productShippingCharge +
                                        cartController.shippingAreaCost.value)
                                    .toString(),
                        discount:
                            couponController.applyCouponStatus.value == false
                                ? 0
                                : couponController
                                        .applyCouponModel
                                        .value
                                        .data
                                        ?.convertDiscount ??
                                    "0",
                        total:
                            cartController.totalPrice > 0 &&
                                    couponController.applyCouponStatus.value ==
                                        true
                                ? ((cartController.totalPrice +
                                        cartController.totalTax +
                                        (widget.isDelivery == false
                                            ? 0
                                            : (cartController
                                                    .productShippingCharge +
                                                cartController
                                                    .shippingAreaCost
                                                    .value))) -
                                    (double.parse(
                                      couponController
                                          .applyCouponModel
                                          .value
                                          .data!
                                          .convertDiscount
                                          .toString(),
                                    )))
                                : (cartController.totalPrice +
                                        cartController.totalTax) +
                                    (widget.isDelivery == false
                                        ? 0
                                        : (cartController
                                                .productShippingCharge +
                                            cartController
                                                .shippingAreaCost
                                                .value)),
                        buttonText: "Confirm Order".tr,
                        onTap: () async {
                          if (paymentController.paymentMethodIndex.value ==
                              -1) {
                            customSnackbar(
                              "ERROR".tr,
                              "Please select payment method.".tr,
                              AppColor.error,
                            );
                          } else {
                            var confirmJsonData =
                                cartController.cartItems.map((e) {
                                  return {
                                    "name": e.product.data!.name,
                                    "product_id": e.product.data!.id!.toInt(),
                                    "image": e.product.data!.image,
                                    "variation_names": e.finalVariationString,
                                    "variation_id": e.variationId.toInt(),
                                    "sku": e.sku,
                                    "stock": e.stock,
                                    "taxes": e.taxObject,
                                    "shipping": e.shippingObject,
                                    "quantity": e.quantity.value,
                                    "discount": e.product.data!.discount,
                                    "price": e.variationPrice,
                                    "old_price": e.variationOldPrice,
                                    "total_tax": e.totalProductTax,
                                    "subtotal":
                                        ((double.parse(
                                              e.variationPrice.toString(),
                                            ) *
                                            int.parse(
                                              e.quantity.value.toString(),
                                            ))),
                                    "total":
                                        double.parse(
                                          e.variationPrice.toString(),
                                        ) *
                                        double.parse(
                                          e.quantity.value.toString(),
                                        ),
                                    "total_price":
                                        ((double.parse(
                                                      e.variationPrice
                                                          .toString(),
                                                    ) *
                                                    int.parse(
                                                      e.quantity.value
                                                          .toString(),
                                                    )) +
                                                double.parse(
                                                  e.totalProductTax.toString(),
                                                ) +
                                                double.parse(e.shippingCharge))
                                            .toDouble() -
                                        double.parse(
                                          e.product.data!.discount.toString(),
                                        ),
                                  };
                                }).toList();

                            var data = jsonEncode(confirmJsonData);

                            if (paymentController
                                    .paymentModel
                                    .value
                                    .data![paymentController
                                        .paymentMethodIndex
                                        .value]
                                    .id!
                                    .toInt() ==
                                2) {
                              if (profileController.accountBalance.value >=
                                  (cartController.totalPrice > 0 &&
                                          couponController
                                                  .applyCouponStatus
                                                  .value ==
                                              true
                                      ? ((cartController.totalPrice +
                                                  cartController.totalTax +
                                                  (widget.isDelivery == false
                                                      ? 0
                                                      : (cartController
                                                              .productShippingCharge +
                                                          cartController
                                                              .shippingAreaCost
                                                              .value)))
                                              .toDouble() -
                                          (double.parse(
                                            couponController
                                                .applyCouponModel
                                                .value
                                                .data!
                                                .convertDiscount
                                                .toString(),
                                          )))
                                      : ((cartController.totalPrice +
                                              cartController.totalTax) +
                                          (widget.isDelivery == false
                                              ? 0
                                              : (cartController
                                                      .productShippingCharge +
                                                  cartController
                                                      .shippingAreaCost
                                                      .value))))) {
                                paymentController.confirmOrder(
                                  discount:
                                      couponController
                                                  .applyCouponStatus
                                                  .value ==
                                              false
                                          ? 0.toDouble()
                                          : double.parse(
                                            couponController
                                                .applyCouponModel
                                                .value
                                                .data!
                                                .convertDiscount
                                                .toString(),
                                          ),
                                  subTotal:
                                      cartController.totalPrice.toDouble(),
                                  shippingCharge:
                                      widget.isDelivery == false
                                          ? 0
                                          : (cartController
                                                      .productShippingCharge +
                                                  cartController
                                                      .shippingAreaCost
                                                      .value)
                                              .toDouble(),
                                  tax: cartController.totalTax,
                                  total:
                                      cartController.totalPrice > 0 &&
                                              couponController
                                                      .applyCouponStatus
                                                      .value ==
                                                  true
                                          ? ((cartController.totalPrice +
                                                      cartController.totalTax +
                                                      (widget.isDelivery ==
                                                              false
                                                          ? 0
                                                          : (cartController
                                                                  .productShippingCharge +
                                                              cartController
                                                                  .shippingAreaCost
                                                                  .value)))
                                                  .toDouble() -
                                              (double.parse(
                                                couponController
                                                    .applyCouponModel
                                                    .value
                                                    .data!
                                                    .convertDiscount
                                                    .toString(),
                                              )))
                                          : ((cartController.totalPrice +
                                                  cartController.totalTax) +
                                              (widget.isDelivery == false
                                                  ? 0
                                                  : (cartController
                                                          .productShippingCharge +
                                                      cartController
                                                          .shippingAreaCost
                                                          .value))),
                                  shippingId:
                                      widget.isDelivery == true
                                          ? showAddressController
                                              .addressList
                                              .value
                                              .data![showAddressController
                                                  .selectedAddressIndex
                                                  .value]
                                              .id!
                                              .toInt()
                                          : 0,
                                  billingId:
                                      widget.isDelivery == true
                                          ? showAddressController
                                                      .billingAddressSelected
                                                      .value ==
                                                  true
                                              ? showAddressController
                                                  .addressList
                                                  .value
                                                  .data![showAddressController
                                                      .selectedAddressIndex
                                                      .value]
                                                  .id!
                                                  .toInt()
                                              : showAddressController
                                                  .addressList
                                                  .value
                                                  .data![showAddressController
                                                      .selectedBillingAddressIndex
                                                      .value]
                                                  .id!
                                                  .toInt()
                                          : 0,
                                  outletId:
                                      widget.isDelivery == false
                                          ? showAddressController
                                              .outlestModel
                                              .value
                                              .data![showAddressController
                                                  .selectedOutletIndex
                                                  .value]
                                              .id!
                                              .toInt()
                                          : 0,
                                  couponId:
                                      couponController
                                          .applyCouponModel
                                          .value
                                          .data
                                          ?.id
                                          ?.toInt() ??
                                      0,
                                  orderType:
                                      widget.isDelivery == false ? 10 : 5,
                                  source: 10.toInt(),
                                  paymentMethod:
                                      paymentController
                                          .paymentModel
                                          .value
                                          .data![paymentController
                                              .paymentMethodIndex
                                              .value]
                                          .id!
                                          .toInt(),
                                  slug:
                                      paymentController
                                          .paymentModel
                                          .value
                                          .data![paymentController
                                              .paymentMethodIndex
                                              .value]
                                          .slug
                                          .toString(),
                                  products: data.toString(),
                                );
                              } else {
                                customSnackbar(
                                  'ERROR'.tr,
                                  'Insufficient balance',
                                  AppColor.error,
                                );
                              }
                            } else {
                              final selectedGw = paymentController
                                  .paymentModel
                                  .value
                                  .data![paymentController
                                      .paymentMethodIndex
                                      .value];
                              final isManual = selectedGw.isManual ||
                                  (selectedGw.slug ?? '').toLowerCase() ==
                                      'manual';
                              final trxId = paymentController
                                  .manualTrxController
                                  .text
                                  .trim();
                              if (isManual && trxId.isEmpty) {
                                customSnackbar(
                                  "ERROR".tr,
                                  "Please enter your Transaction ID (Trx ID)."
                                      .tr,
                                  AppColor.error,
                                );
                                return;
                              }
                              paymentController.confirmOrder(
                                discount:
                                    couponController.applyCouponStatus.value ==
                                            false
                                        ? 0.toDouble()
                                        : double.parse(
                                          couponController
                                              .applyCouponModel
                                              .value
                                              .data!
                                              .convertDiscount
                                              .toString(),
                                        ),
                                subTotal: cartController.totalPrice.toDouble(),
                                shippingCharge:
                                    widget.isDelivery == false
                                        ? 0
                                        : (cartController
                                                    .productShippingCharge +
                                                cartController
                                                    .shippingAreaCost
                                                    .value)
                                            .toDouble(),
                                tax: cartController.totalTax,
                                total:
                                    cartController.totalPrice > 0 &&
                                            couponController
                                                    .applyCouponStatus
                                                    .value ==
                                                true
                                        ? ((cartController.totalPrice +
                                                    cartController.totalTax +
                                                    (widget.isDelivery == false
                                                        ? 0
                                                        : (cartController
                                                                .productShippingCharge +
                                                            cartController
                                                                .shippingAreaCost
                                                                .value)))
                                                .toDouble() -
                                            (double.parse(
                                              couponController
                                                  .applyCouponModel
                                                  .value
                                                  .data!
                                                  .convertDiscount
                                                  .toString(),
                                            )))
                                        : ((cartController.totalPrice +
                                                cartController.totalTax) +
                                            (widget.isDelivery == false
                                                ? 0
                                                : (cartController
                                                        .productShippingCharge +
                                                    cartController
                                                        .shippingAreaCost
                                                        .value))),
                                shippingId:
                                    widget.isDelivery == true
                                        ? showAddressController
                                            .addressList
                                            .value
                                            .data![showAddressController
                                                .selectedAddressIndex
                                                .value]
                                            .id!
                                            .toInt()
                                        : 0,
                                billingId:
                                    widget.isDelivery == true
                                        ? showAddressController
                                                    .billingAddressSelected
                                                    .value ==
                                                true
                                            ? showAddressController
                                                .addressList
                                                .value
                                                .data![showAddressController
                                                    .selectedAddressIndex
                                                    .value]
                                                .id!
                                                .toInt()
                                            : showAddressController
                                                .addressList
                                                .value
                                                .data![showAddressController
                                                    .selectedBillingAddressIndex
                                                    .value]
                                                .id!
                                                .toInt()
                                        : 0,
                                outletId:
                                    widget.isDelivery == false
                                        ? showAddressController
                                            .outlestModel
                                            .value
                                            .data![showAddressController
                                                .selectedOutletIndex
                                                .value]
                                            .id!
                                            .toInt()
                                        : 0,
                                couponId:
                                    couponController
                                        .applyCouponModel
                                        .value
                                        .data
                                        ?.id
                                        ?.toInt() ??
                                    0,
                                orderType: widget.isDelivery == false ? 10 : 5,
                                source: 10.toInt(),
                                paymentMethod: selectedGw.id!.toInt(),
                                slug: selectedGw.slug.toString(),
                                products: data.toString(),
                                manualMethodName:
                                    isManual ? selectedGw.name : null,
                                manualAccountNumber:
                                    isManual ? selectedGw.accountNumber : null,
                                manualTrxId: isManual ? trxId : null,
                              );
                            }
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
          Obx(
            () => paymentController.isLoading.value
                ? const LoaderCircle()
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
