import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:shopperz/data/server/app_server.dart';
import 'package:shopperz/utils/api_list.dart';
import 'package:shopperz/widgets/appbar3.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/custom_text.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, this.initialIdentifier});

  final String? initialIdentifier;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final TextEditingController _identifierController = TextEditingController();
  bool _loading = false;
  Map<String, dynamic>? _result;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    if (widget.initialIdentifier != null &&
        widget.initialIdentifier!.trim().isNotEmpty) {
      _identifierController.text = widget.initialIdentifier!.trim();
      WidgetsBinding.instance.addPostFrameCallback((_) => _trackOrder());
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _trackOrder() async {
    final trimmed = _identifierController.text.trim();
    if (trimmed.isEmpty) {
      customSnackbar(
        "INFO".tr,
        "Please enter Order ID, Tracking Code or Phone".tr,
        AppColor.error,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _errorMsg = null;
      _result = null;
    });

    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.trackOrder,
        body: {
          "identifier": trimmed,
          "order_serial_no": null,
          "phone": null,
          "tracking_code": null,
        },
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 &&
          decoded is Map<String, dynamic> &&
          decoded['data'] is Map<String, dynamic>) {
        setState(() {
          _result = Map<String, dynamic>.from(decoded['data']);
          _loading = false;
        });
      } else {
        String msg = "Order not found".tr;
        if (decoded is Map && decoded['message'] != null) {
          msg = decoded['message'].toString();
        }
        setState(() {
          _errorMsg = msg;
          _loading = false;
        });
        customSnackbar("ERROR".tr, msg, AppColor.error);
      }
    } catch (e) {
      setState(() {
        _errorMsg = "Could not connect to server".tr;
        _loading = false;
      });
      customSnackbar("ERROR".tr, _errorMsg!, AppColor.error);
    }
  }

  String _formatCourierStatus(dynamic rawStatus) {
    if (rawStatus == null || rawStatus.toString().isEmpty) return '-';
    final s = rawStatus.toString().toLowerCase();
    const map = {
      'pending': 'Pending',
      'in_review': 'In Review',
      'delivered': 'Delivered',
      'delivered_approval_pending': 'Delivered',
      'partial_delivered': 'Partially Delivered',
      'partial_delivered_approval_pending': 'Partially Delivered',
      'cancelled': 'Cancelled',
      'cancelled_approval_pending': 'Cancelled',
      'hold': 'On Hold',
      'unknown': 'Processing',
      'unknown_approval_pending': 'Processing',
    };
    return map[s] ?? s.replaceAll('_', ' ');
  }

  int _orderStepIndex(String statusName) {
    final s = statusName.toLowerCase();
    if (s.contains('deliver')) return 3;
    if (s.contains('way') || s.contains('ship') || s.contains('transit')) {
      return 2;
    }
    if (s.contains('confirm') || s.contains('process') || s.contains('accept')) {
      return 1;
    }
    return 0;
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
        backgroundColor: const Color(0xFFF7F7FC),
        appBar: AppBarWidget3(text: 'TRACK_ORDER'.tr),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Column(
            children: [
              // Header & Search Box (matching Web OrderTrackingComponent)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  color: AppColor.whiteColor,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: const Color(0xFFE9E9F2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      height: 56.r,
                      width: 56.r,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFF4F1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.local_shipping_rounded,
                        color: AppColor.primaryColor,
                        size: 28.r,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    CustomText(
                      text: 'TRACK_ORDER'.tr,
                      size: 22.sp,
                      weight: FontWeight.w700,
                      color: AppColor.textColor,
                    ),
                    SizedBox(height: 6.h),
                    CustomText(
                      text:
                          'Enter your Order Serial No, Tracking Code, or Phone Number to check live status'
                              .tr,
                      size: 13.sp,
                      color: AppColor.textColor1,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 18.h),
                    TextField(
                      controller: _identifierController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _trackOrder(),
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 15.sp,
                        color: AppColor.textColor,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFAFAFD),
                        hintText: 'Order ID, Tracking Code or Phone'.tr,
                        hintStyle: TextStyle(
                          fontFamily: 'Urbanist',
                          fontSize: 14.sp,
                          color: const Color(0xFFA0A3BD),
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: AppColor.primaryColor,
                          size: 22.r,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28.r),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(28.r),
                          borderSide: const BorderSide(
                            color: AppColor.primaryColor,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _trackOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor,
                          disabledBackgroundColor: AppColor.primaryColor
                              .withValues(alpha: 0.6),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: _loading
                            ? SizedBox(
                                height: 20.r,
                                width: 20.r,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : CustomText(
                                text: 'TRACK_ORDER'.tr,
                                color: Colors.white,
                                size: 15.sp,
                                weight: FontWeight.w700,
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              if (_errorMsg != null) ...[
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1F2),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColor.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: AppColor.error,
                        size: 20.r,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: CustomText(
                          text: _errorMsg!,
                          color: AppColor.error,
                          size: 13.sp,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_result != null) ...[
                SizedBox(height: 16.h),
                _buildResultCard(_result!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(Map<String, dynamic> r) {
    final serial = r['order_serial_no']?.toString() ?? '-';
    final datetime = r['order_datetime']?.toString() ?? '';
    final statusName = r['status_name']?.toString() ?? 'Pending';
    final itemsCount = r['items_count']?.toString() ?? '0';
    final paymentMethod = r['payment_method_name']?.toString() ?? '-';
    final total = r['total_currency_price']?.toString() ?? '-';
    final courier = r['courier']?.toString() ?? '-';
    final isBooked = r['is_booked'] == true;
    final trackingCode = r['tracking_code']?.toString() ?? '';
    final courierStatus = _formatCourierStatus(r['courier_status']);
    final syncedAt = r['courier_synced_at']?.toString() ?? '';
    final timeline = (r['timeline'] is List) ? (r['timeline'] as List) : [];

    final isCancelled = statusName.toLowerCase().contains('cancel') ||
        statusName.toLowerCase().contains('reject') ||
        statusName.toLowerCase().contains('return');
    final activeStep = _orderStepIndex(statusName);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE9E9F2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order ID & Status pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: '#$serial',
                      size: 18.sp,
                      weight: FontWeight.w700,
                      color: AppColor.textColor,
                    ),
                    if (datetime.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      CustomText(
                        text: datetime,
                        size: 12.sp,
                        color: AppColor.textColor1,
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isCancelled
                      ? const Color(0xFFFFF1F2)
                      : const Color(0xFFFFF4F1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: CustomText(
                  text: statusName,
                  size: 12.sp,
                  weight: FontWeight.w700,
                  color: isCancelled ? AppColor.error : AppColor.primaryColor,
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          // Visual Order Progress Bar
          if (!isCancelled) ...[
            _buildProgressSteps(activeStep),
            SizedBox(height: 16.h),
          ],

          // 2x2 Summary Grid (matching Web)
          Row(
            children: [
              Expanded(child: _infoTile('Products'.tr, itemsCount)),
              SizedBox(width: 10.w),
              Expanded(child: _infoTile('Payment'.tr, paymentMethod)),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(child: _infoTile('Amount'.tr, total)),
              SizedBox(width: 10.w),
              Expanded(child: _infoTile('Courier'.tr, courier)),
            ],
          ),

          SizedBox(height: 16.h),

          if (isBooked) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4F1),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColor.primaryColor.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomText(
                              text: 'Tracking Code'.tr,
                              size: 11.sp,
                              color: AppColor.textColor1,
                            ),
                            SizedBox(height: 2.h),
                            CustomText(
                              text: trackingCode.isNotEmpty
                                  ? trackingCode
                                  : '-',
                              size: 16.sp,
                              weight: FontWeight.w700,
                              color: AppColor.textColor,
                            ),
                          ],
                        ),
                      ),
                      if (trackingCode.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: trackingCode),
                            );
                            customSnackbar(
                              "SUCCESS".tr,
                              "Copied".tr,
                              AppColor.success,
                            );
                          },
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 14.r,
                            color: AppColor.primaryColor,
                          ),
                          label: CustomText(
                            text: 'Copy'.tr,
                            size: 12.sp,
                            weight: FontWeight.w600,
                            color: AppColor.primaryColor,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColor.primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      CustomText(
                        text: "${'Courier Status'.tr}: ",
                        size: 13.sp,
                        color: AppColor.textColor1,
                      ),
                      CustomText(
                        text: courierStatus,
                        size: 13.sp,
                        weight: FontWeight.w700,
                        color: AppColor.primaryColor,
                      ),
                    ],
                  ),
                  if (syncedAt.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    CustomText(
                      text: "${'Last Updated'.tr}: $syncedAt",
                      size: 12.sp,
                      color: AppColor.textColor1,
                    ),
                  ],
                ],
              ),
            ),
            if (timeline.isNotEmpty) ...[
              SizedBox(height: 16.h),
              CustomText(
                text: 'Tracking History'.tr,
                size: 15.sp,
                weight: FontWeight.w700,
                color: AppColor.textColor,
              ),
              SizedBox(height: 12.h),
              ...List.generate(timeline.length, (i) {
                final ev = timeline[i];
                final isLast = i == timeline.length - 1;
                String title = '';
                String desc = '';
                String time = '';
                if (ev is String) {
                  title = ev;
                } else if (ev is Map) {
                  title = _formatCourierStatus(
                    ev['delivery_status'] ??
                        ev['status'] ??
                        ev['tracking_status'],
                  );
                  desc = (ev['comment'] ?? ev['message'] ?? ev['note'] ?? '')
                      .toString();
                  time = (ev['created_at'] ??
                          ev['updated_at'] ??
                          ev['time'] ??
                          '')
                      .toString();
                }
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 12.r,
                            height: 12.r,
                            margin: EdgeInsets.only(top: 3.h),
                            decoration: const BoxDecoration(
                              color: AppColor.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 1.5,
                                color: const Color(0xFFE5E7EB),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 14.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (title.isNotEmpty)
                                CustomText(
                                  text: title,
                                  size: 13.sp,
                                  weight: FontWeight.w600,
                                  color: AppColor.textColor,
                                ),
                              if (desc.isNotEmpty)
                                CustomText(
                                  text: desc,
                                  size: 12.sp,
                                  color: AppColor.textColor1,
                                ),
                              if (time.isNotEmpty)
                                CustomText(
                                  text: time,
                                  size: 11.sp,
                                  color: AppColor.textColor1,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ] else ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7FC),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: CustomText(
                text: 'Courier not booked yet'.tr,
                size: 13.sp,
                color: AppColor.textColor1,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressSteps(int activeStep) {
    final labels = ['Pending', 'Confirmed', 'On the Way', 'Delivered'];
    return Row(
      children: List.generate(labels.length, (i) {
        final done = i <= activeStep;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2.5,
                      color: i == 0
                          ? Colors.transparent
                          : (done
                              ? AppColor.primaryColor
                              : const Color(0xFFE5E7EB)),
                    ),
                  ),
                  Container(
                    height: 20.r,
                    width: 20.r,
                    decoration: BoxDecoration(
                      color: done ? AppColor.primaryColor : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done
                            ? AppColor.primaryColor
                            : const Color(0xFFD9DBE9),
                        width: 2,
                      ),
                    ),
                    child: done
                        ? Icon(
                            Icons.check_rounded,
                            size: 12.r,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Container(
                      height: 2.5,
                      color: i == labels.length - 1
                          ? Colors.transparent
                          : (i < activeStep
                              ? AppColor.primaryColor
                              : const Color(0xFFE5E7EB)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              CustomText(
                text: labels[i],
                size: 10.sp,
                weight: done ? FontWeight.w700 : FontWeight.w500,
                color: done ? AppColor.textColor : AppColor.textColor1,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _infoTile(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7FC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          CustomText(
            text: label,
            size: 11.sp,
            color: AppColor.textColor1,
          ),
          SizedBox(height: 4.h),
          CustomText(
            text: value,
            size: 14.sp,
            weight: FontWeight.w700,
            color: AppColor.textColor,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
