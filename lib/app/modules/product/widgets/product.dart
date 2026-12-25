import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/widgets/textwidget.dart';

import '../../../../config/theme/app_color.dart';
import '../../../../utils/svg_icon.dart';
import '../../../../widgets/textwidget_with_currency.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({
    super.key,
    this.title,
    this.textRating,
    this.discountPrice,
    this.currentPrice,
    this.rating,
    this.productImage,
    this.onTap,
    this.favTap,
    this.flashSale,
    this.isOffer,
    this.favColor,
    this.wishlist,
    this.reviews,
  });
  final String? productImage;
  final String? title;
  final int? textRating;
  final String? reviews;
  final String? discountPrice;
  final String? currentPrice;
  final String? rating;
  final void Function()? onTap;
  final void Function()? favTap;

  final bool? flashSale;
  final bool? isOffer;
  final String? favColor;
  final bool? wishlist;

  double _computedRating() {
    if (rating == null || rating == 'null' || rating!.isEmpty) return 0.0;
    final count = textRating ?? 0;
    if (count <= 0) return 0.0;
    final parsed = double.tryParse(rating!) ?? 0.0;
    return parsed / count;
  }

  @override
  Widget build(BuildContext context) {
    final avgRating = _computedRating();

    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 156.w,
          decoration: BoxDecoration(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: const Color(0xFFF0F0F5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                offset: const Offset(0, 2),
                blurRadius: 4.r,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(8.r),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: SizedBox(
                        height: 160.h,
                        width: double.infinity,
                        child: CachedNetworkImage(
                          imageUrl: productImage ?? '',
                          fit: BoxFit.cover,
                          memCacheWidth: 360,
                          fadeInDuration: const Duration(milliseconds: 120),
                          fadeOutDuration: const Duration(milliseconds: 80),
                          placeholder: (context, url) => const ColoredBox(
                            color: Color(0xFFF3F4F8),
                          ),
                          errorWidget: (context, url, error) => const ColoredBox(
                            color: Color(0xFFF3F4F8),
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 6.w,
                      right: 6.w,
                      top: 6.h,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          flashSale == true
                              ? Container(
                                  height: 18.h,
                                  width: 57.w,
                                  decoration: BoxDecoration(
                                    color: AppColor.blueColor,
                                    borderRadius: BorderRadius.circular(9.r),
                                  ),
                                  child: Center(
                                    child: TextWidget(
                                      text: 'Flash Sale'.tr,
                                      color: AppColor.whiteColor,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                          InkWell(
                            onTap: favTap,
                            child: Container(
                              height: 22.r,
                              width: 22.r,
                              decoration: BoxDecoration(
                                color: AppColor.whiteColor,
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  wishlist == true
                                      ? SvgIcon.filledHeart
                                      : SvgIcon.heart,
                                  height: 12.h,
                                  width: 12.w,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                TextWidget(
                  text: title ?? '',
                  color: AppColor.textColor,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                RatingBarIndicator(
                  rating: avgRating,
                  itemSize: 11.h,
                  unratedColor: AppColor.inactiveColor,
                  itemBuilder: (context, index) => const Icon(
                    Icons.star_rounded,
                    color: AppColor.yellowColor,
                  ),
                ),
                SizedBox(height: 4.h),
                TextWidget(
                  text:
                      "${avgRating == 0 ? '0' : avgRating.toStringAsFixed(1)} (${textRating ?? 0} ${' Reviews'.tr})",
                  color: AppColor.textColor1,
                  fontSize: 9.sp,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 12.h),
                FittedBox(
                  child: Row(
                    children: [
                      if (isOffer == false)
                        TextWidgetWithCurrency(
                          text: currentPrice ?? '0',
                          color: AppColor.textColor,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      if (isOffer == true) ...[
                        TextWidgetWithCurrency(
                          text: discountPrice ?? '0',
                          color: AppColor.textColor,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(width: 8.w),
                        TextWidgetWithCurrency(
                          text: currentPrice ?? '0',
                          color: AppColor.redColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
