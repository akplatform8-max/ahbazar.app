import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../config/theme/app_color.dart';
import '../controller/slider_controller.dart';

class SliderWidget extends StatelessWidget {
  const SliderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final sliderController = Get.find<SliderController>();

    return RepaintBoundary(
      child: SizedBox(
        height: 142.h,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Obx(() {
              final data = sliderController.sliderData.value.data!;
              return CarouselSlider.builder(
                itemCount: data.length,
                itemBuilder: (context, index, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CachedNetworkImage(
                      imageUrl: data[index].image.toString(),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 142.h,
                      memCacheWidth: 800,
                      fadeInDuration: const Duration(milliseconds: 120),
                      placeholder: (context, url) => const ColoredBox(
                        color: Color(0xFFF3F4F8),
                      ),
                      errorWidget: (context, url, error) => const ColoredBox(
                        color: Color(0xFFF3F4F8),
                      ),
                    ),
                  );
                },
                options: CarouselOptions(
                  height: 142.h,
                  viewportFraction: 1,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 4),
                  autoPlayAnimationDuration: const Duration(milliseconds: 500),
                  enlargeCenterPage: false,
                  disableCenter: true,
                  onPageChanged: (index, reason) {
                    sliderController.handleSliderDots(index);
                  },
                ),
              );
            }),
            Positioned(
              bottom: 10,
              child: Obx(() {
                return DotsIndicator(
                  dotsCount: sliderController.sliderData.value.data!.length,
                  position: sliderController.dotIndex.value.toDouble(),
                  decorator: DotsDecorator(
                    spacing: EdgeInsets.only(left: 5.w),
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColor.primaryColor),
                      eccentricity: 0.8,
                    ),
                    color: Colors.transparent,
                    activeColor: AppColor.primaryColor,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
