import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopperz/widgets/textwidget.dart';
import 'package:flutter/material.dart';

import '../../../../config/theme/app_color.dart';

// ignore: must_be_immutable
class PaymentWidget extends StatefulWidget {
  PaymentWidget({super.key, this.name, this.image, this.selected});
  String? name;
  String? image;
  bool? selected;

  @override
  State<PaymentWidget> createState() => _PaymentWidgetState();
}

class _PaymentWidgetState extends State<PaymentWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      width: 156.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: widget.selected == true
            ? AppColor.primaryColor1
            : AppColor.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: widget.selected == true
              ? AppColor.primaryColor
              : Colors.grey.shade200,
          width: widget.selected == true ? 1.4.r : 1.r,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(0.04),
            offset: const Offset(0, 6),
            blurRadius: 24.r,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 28.h,
            width: 84.w,
            child: CachedNetworkImage(
              imageUrl: widget.image ?? "",
              fit: BoxFit.contain,
              errorWidget: (_, __, ___) => Icon(
                Icons.account_balance_wallet_outlined,
                size: 22.r,
                color: AppColor.primaryColor,
              ),
            ),
          ),
          SizedBox(height: 6.h),
          TextWidget(
            text: widget.name ?? "",
            color: AppColor.textColor,
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
