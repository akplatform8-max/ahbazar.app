import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/home/controller/brand_controller.dart';
import 'package:shopperz/app/modules/home/controller/category_controller.dart';
import 'package:shopperz/app/modules/home/controller/flash_sale_controller.dart';
import 'package:shopperz/app/modules/home/controller/popular_product_controller.dart';
import 'package:shopperz/app/modules/home/controller/product_section_controller.dart';
import 'package:shopperz/app/modules/home/controller/promotion_controller.dart';
import 'package:shopperz/app/modules/home/controller/slider_controller.dart';
import 'package:shopperz/config/routes/app_routes.dart';
import 'package:shopperz/utils/images.dart';

import '../../../../config/theme/app_color.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Pre-initialize core Home controllers during splash so API requests
    // start immediately in parallel and Home renders pre-warmed!
    Get.put(AuthController(), permanent: true);
    Get.put(SliderController(), permanent: true);
    Get.put(CategoryController(), permanent: true);
    Get.put(ProductSectionController(), permanent: true);
    Get.put(PromotionalController(), permanent: true);
    Get.put(PopularProductController(), permanent: true);
    Get.put(FlashSaleControlelr(), permanent: true);
    Get.put(BrandController(), permanent: true);

    // Ultra-fast 450ms splash (down from 3000ms)
    _timer = Timer(const Duration(milliseconds: 450), () {
      if (mounted) {
        Get.offNamed(Routes.navBarView);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
        backgroundColor: AppColor.primaryBackgroundColor,
        body: Center(
          child: Image.asset(
            AppImages.logo,
            width: 220.w,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
