import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/cart/views/cart_screen.dart';

import '../config/theme/app_color.dart';
import '../utils/svg_icon.dart';

class SecondaryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SecondaryAppBar({
    super.key,
    this.onTap,
    this.title,
    this.showCart = true,
  });

  final void Function()? onTap;
  final String? title;
  final bool showCart;

  @override
  Widget build(BuildContext context) {
    final hasCart = Get.isRegistered<CartController>();
    return AppBar(
      backgroundColor: AppColor.primaryBackgroundColor,
      elevation: 0.0,
      toolbarHeight: 52.h,
      leadingWidth: 56.w,
      centerTitle: true,
      title: (title != null && title!.isNotEmpty)
          ? Text(
              title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Urbanist',
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColor.textColor,
              ),
            )
          : null,
      leading: Center(
        child: InkWell(
          onTap: () => Get.back(),
          borderRadius: BorderRadius.circular(24.r),
          child: Container(
            height: 38.r,
            width: 38.r,
            alignment: Alignment.center,
            child: SvgPicture.asset(
              SvgIcon.back,
              height: 22.r,
              width: 22.r,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
      actions: [
        if (onTap != null)
          Center(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                height: 38.r,
                width: 38.r,
                margin: EdgeInsets.only(right: showCart ? 4.w : 12.w),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  SvgIcon.search,
                  height: 21.r,
                  width: 21.r,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        if (showCart && hasCart)
          Center(
            child: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: InkWell(
                onTap: () => Get.to(() => const CartScreen()),
                borderRadius: BorderRadius.circular(24.r),
                child: SizedBox(
                  height: 38.r,
                  width: 38.r,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        SvgIcon.bag,
                        height: 21.r,
                        width: 21.r,
                        fit: BoxFit.contain,
                        colorFilter: const ColorFilter.mode(
                          AppColor.textColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      Obx(() {
                        final count = Get.find<CartController>().totalItems;
                        if (count <= 0) return const SizedBox.shrink();
                        return Positioned(
                          top: 3.r,
                          right: 2.r,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.5.w,
                              vertical: 1.h,
                            ),
                            constraints: BoxConstraints(
                              minWidth: 16.r,
                              minHeight: 16.r,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColor.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              count > 99 ? '99+' : '$count',
                              style: TextStyle(
                                fontFamily: 'Urbanist',
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(52.h);
}
