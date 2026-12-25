// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/home/controller/promotion_controller.dart';
import 'package:shopperz/app/modules/promotion/views/promotion_wise_product_screen.dart';
import 'package:shopperz/widgets/shimmer/promotion_banner_shimmer.dart';

class MultiPromotionBanner extends StatelessWidget {
  const MultiPromotionBanner({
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
      if (promotionController.loading.value) {
        return SizedBox(
          height: 142.h,
          child: Padding(
            padding: EdgeInsets.only(top: 24.h),
            child: const PromotionBannerShimmer(),
          ),
        );
      }
      final list = promotionController.multiPromotionModel.value.data;
      if (list == null || pIndex == null || pIndex! < 0 || pIndex! >= list.length) {
        return const SizedBox.shrink();
      }
      final item = list[pIndex!];
      return RepaintBoundary(
        child: GestureDetector(
          onTap: () {
            Get.to(() => PromotionWiseProductScreen(promotion: item));
          },
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: CachedNetworkImage(
                  imageUrl: item.preview.toString(),
                  height: 142.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  memCacheWidth: 800,
                  fadeInDuration: const Duration(milliseconds: 120),
                  placeholder: (context, url) => const ColoredBox(
                    color: Color(0xFFF3F4F8),
                  ),
                  errorWidget: (context, url, error) => const ColoredBox(
                    color: Color(0xFFF3F4F8),
                  ),
                ),
              ),
              SizedBox(height: 32.h),
            ],
          ),
        ),
      );
    });
  }
}
