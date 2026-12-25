// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/home/controller/promotion_controller.dart';
import 'package:shopperz/app/modules/promotion/views/promotion_wise_product_screen.dart';
import 'package:shopperz/widgets/shimmer/promotion_banner_shimmer.dart';

class PromotionBanner extends StatelessWidget {
  const PromotionBanner({
    super.key,
    this.image,
    this.width,
    this.pIndex,
  });

  final String? image;
  final double? width;
  final int? pIndex;

  @override
  Widget build(BuildContext context) {
    final promotionController = Get.find<PromotionalController>();

    return Obx(() {
      if (promotionController.isLoading.value) {
        return Padding(
          padding: EdgeInsets.only(top: 24.h),
          child: SizedBox(
            height: 142.h,
            child: PromotionBannerShimmer(width: 280.w),
          ),
        );
      }
      final list = promotionController.promotionModel.value.data;
      if (list == null || list.isEmpty) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: EdgeInsets.only(top: 16.h),
        child: SizedBox(
          height: 142.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            cacheExtent: 350,
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              final cardWidth = item.status == 10 ? 280.w : 240.w;
              return RepaintBoundary(
                child: GestureDetector(
                  onTap: () {
                    Get.to(() => PromotionWiseProductScreen(promotion: item));
                  },
                  child: Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: CachedNetworkImage(
                        imageUrl: item.cover.toString(),
                        width: cardWidth,
                        height: 142.h,
                        fit: BoxFit.cover,
                        memCacheWidth: 680,
                        fadeInDuration: const Duration(milliseconds: 120),
                        placeholder: (context, url) => const ColoredBox(
                          color: Color(0xFFF3F4F8),
                        ),
                        errorWidget: (context, url, error) => const ColoredBox(
                          color: Color(0xFFF3F4F8),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    });
  }
}
