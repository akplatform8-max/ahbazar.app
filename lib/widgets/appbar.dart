import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shopperz/utils/images.dart';

import '../../../../config/theme/app_color.dart';

class AppBarWidget extends StatelessWidget {
  const AppBarWidget({
    super.key,
    this.onTap,
    this.svgIcon,
    this.title,
    required this.isSearch,
  });

  final void Function()? onTap;
  final String? svgIcon;
  final String? title;
  final bool? isSearch;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColor.primaryBackgroundColor,
      elevation: 0,
      toolbarHeight: 52.h,
      leadingWidth: 155.w,
      leading: Padding(
        padding: EdgeInsets.only(left: 16.w, right: 8.w, top: 6.h, bottom: 6.h),
        child: Image.asset(
          AppImages.logo,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
        ),
      ),
      title: Text(
        title ?? "",
        style: TextStyle(
          fontFamily: 'Urbanist',
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: AppColor.textColor,
        ),
      ),
      actions: [
        if (isSearch == true)
          Center(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                height: 38.r,
                width: 38.r,
                margin: EdgeInsets.only(right: 12.w),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  svgIcon ?? "",
                  height: 22.r,
                  width: 22.r,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
