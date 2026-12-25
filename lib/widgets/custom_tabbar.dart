import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/product_details/controller/product_details_controller.dart';
import 'package:shopperz/app/modules/product_details/model/related_product.dart';
import 'package:shopperz/app/modules/wishlist/model/fav_model.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shopperz/app/modules/category/model/category_wise_product.dart'
    as category_product;
import 'package:shopperz/app/modules/home/model/product_section.dart'
    as section_product;
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../app/modules/search/model/all_product.dart';
import 'custom_text.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({
    super.key,
    this.productModel,
    this.sectionModel,
    this.categoryWiseProduct,
    this.allProductModel,
    this.favoriteItem,
    this.relatedProduct,
    this.slug,
  });
  final category_product.Product? categoryWiseProduct;
  final section_product.Product? productModel;
  final section_product.Datum? sectionModel;
  final Datum? allProductModel;
  final FavoriteItem? favoriteItem;
  final RelatedProduct? relatedProduct;
  final String? slug;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  final itemList = [
    "DETAILS",
    "VIDEOS",
    "REVIEW",
    "SHIPPING_AND_RETURN",
  ];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final itemView = [
      const DetailsView(),
      const VideosView(),
      ReviewView(
        allProductModel: widget.allProductModel,
        categoryWiseProduct: widget.categoryWiseProduct,
        favoriteItem: widget.favoriteItem,
        productModel: widget.productModel,
        relatedProduct: widget.relatedProduct,
        sectionModel: widget.sectionModel,
        slug: widget.slug,
      ),
      const ShippingReturnView(),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 38.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: itemList.length,
            itemBuilder: (context, index) {
              final active = currentIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    currentIndex = index;
                  });
                },
                child: Container(
                  margin: EdgeInsets.only(right: 8.w),
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: active
                          ? AppColor.textColor
                          : const Color(0xFFD9DBE9),
                    ),
                    color: active ? AppColor.textColor : Colors.white,
                  ),
                  alignment: Alignment.center,
                  child: CustomText(
                    text: itemList[index].tr,
                    size: 13.sp,
                    weight: FontWeight.w600,
                    color: active ? Colors.white : AppColor.textColor,
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 14.h),
        itemView[currentIndex],
      ],
    );
  }
}

class DetailsView extends StatelessWidget {
  const DetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final productDetailsController = Get.find<ProductDetailsController>();
    return Obx(() {
      final details =
          productDetailsController.productModel.value.data?.details ?? '';
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFEFF0F6)),
        ),
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Product Details".tr,
              size: 18.sp,
              weight: FontWeight.w700,
            ),
            SizedBox(height: 8.h),
            if (details.trim().isEmpty)
              CustomText(
                text: "No details available".tr,
                color: AppColor.textColor1,
                size: 14.sp,
              )
            else
              Html(
                data: details,
                style: {
                  "body": Style(
                    fontFamily: 'Urbanist',
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    color: AppColor.textColor,
                    fontSize: FontSize(14.sp),
                  ),
                },
              ),
          ],
        ),
      );
    });
  }
}

class VideosView extends StatefulWidget {
  const VideosView({super.key});

  @override
  State<VideosView> createState() => _VideosViewState();
}

class _VideosViewState extends State<VideosView> {
  final List<YoutubePlayerController> _ytControllers = [];

  @override
  void dispose() {
    for (final c in _ytControllers) {
      c.dispose();
    }
    _ytControllers.clear();
    super.dispose();
  }

  String _convertToEmbedUrl(String url) {
    if (url.contains("watch?v=")) {
      return url.replaceAll("watch?v=", "embed/");
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final productDetailsController = Get.find<ProductDetailsController>();
    return Obx(() {
      final videos =
          productDetailsController.productModel.value.data?.videos ?? [];
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFEFF0F6)),
        ),
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Product Videos".tr,
              size: 18.sp,
              weight: FontWeight.w700,
            ),
            SizedBox(height: 12.h),
            if (videos.isEmpty)
              CustomText(
                text: "No videos available".tr,
                color: AppColor.textColor1,
                size: 14.sp,
              )
            else
              ListView.builder(
                itemCount: videos.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final rawUrl = videos[index].link?.toString() ?? '';
                  if (rawUrl.isEmpty) return const SizedBox.shrink();

                  final ytId = YoutubePlayer.convertUrlToId(rawUrl);
                  if (ytId != null && ytId.isNotEmpty) {
                    final ytCtrl = YoutubePlayerController(
                      initialVideoId: ytId,
                      flags: const YoutubePlayerFlags(
                        autoPlay: false,
                        mute: false,
                        controlsVisibleAtStart: true,
                        showLiveFullscreenButton: false,
                      ),
                    );
                    _ytControllers.add(ytCtrl);
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: YoutubePlayer(
                          controller: ytCtrl,
                          showVideoProgressIndicator: true,
                        ),
                      ),
                    );
                  }

                  final embedUrl = _convertToEmbedUrl(rawUrl);
                  final uri = Uri.tryParse(embedUrl);
                  if (uri == null) return const SizedBox.shrink();
                  final webCtrl = WebViewController()
                    ..setJavaScriptMode(JavaScriptMode.unrestricted)
                    ..loadRequest(uri);

                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: SizedBox(
                        height: 180.h,
                        width: double.infinity,
                        child: WebViewWidget(controller: webCtrl),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}

class ReviewView extends StatefulWidget {
  const ReviewView({
    super.key,
    this.productModel,
    this.sectionModel,
    this.categoryWiseProduct,
    this.allProductModel,
    this.favoriteItem,
    this.relatedProduct,
    this.slug,
  });
  final category_product.Product? categoryWiseProduct;
  final section_product.Product? productModel;
  final section_product.Datum? sectionModel;
  final Datum? allProductModel;
  final FavoriteItem? favoriteItem;
  final RelatedProduct? relatedProduct;
  final String? slug;

  @override
  State<ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<ReviewView> {
  double _safeAvgRating(dynamic star, int? count) {
    if (star == null || count == null || count <= 0) return 0.0;
    final parsed = double.tryParse(star.toString()) ?? 0.0;
    final avg = parsed / count;
    if (avg.isNaN || avg.isInfinite) return 0.0;
    return avg.clamp(0.0, 5.0);
  }

  @override
  Widget build(BuildContext context) {
    final productDetailsController = Get.find<ProductDetailsController>();
    return Obx(() {
      final data = productDetailsController.productModel.value.data;
      if (data == null) return const SizedBox.shrink();

      final reviewCount = data.ratingStarCount ?? 0;
      final avgRating = _safeAvgRating(data.ratingStar, reviewCount);
      final reviews = data.reviews ?? [];

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFEFF0F6)),
        ),
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "Product Reviews".tr,
              size: 18.sp,
              weight: FontWeight.w700,
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                RatingBarIndicator(
                  rating: avgRating,
                  itemSize: 16.r,
                  unratedColor: AppColor.inactiveColor,
                  itemBuilder: (context, index) => const Icon(
                    Icons.star_rounded,
                    color: AppColor.yellowColor,
                  ),
                ),
                SizedBox(width: 8.w),
                CustomText(
                  text: avgRating.toStringAsFixed(1),
                  size: 14.sp,
                  weight: FontWeight.w700,
                ),
                SizedBox(width: 5.w),
                CustomText(
                  text: "($reviewCount ${'REVIEW'.tr})",
                  size: 13.sp,
                  color: AppColor.textColor1,
                ),
              ],
            ),
            SizedBox(height: 14.h),
            if (reviews.isEmpty)
              CustomText(
                text: "No Review".tr,
                color: AppColor.textColor1,
                size: 14.sp,
              )
            else
              ListView.separated(
                itemCount: reviews.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => Divider(
                  height: 24.h,
                  color: const Color(0xFFEFF0F6),
                ),
                itemBuilder: (context, index) {
                  final rev = reviews[index];
                  final revStar =
                      double.tryParse(rev.star?.toString() ?? "0") ?? 0.0;
                  final revImages = rev.images ?? [];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: CustomText(
                              text: rev.name?.toString() ?? '',
                              size: 15.sp,
                              weight: FontWeight.w600,
                            ),
                          ),
                          CustomText(
                            text: rev.date?.toString() ?? '',
                            size: 12.sp,
                            weight: FontWeight.w400,
                            color: AppColor.deSelectedColor,
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      RatingBarIndicator(
                        rating: revStar.clamp(0.0, 5.0),
                        itemSize: 14.r,
                        unratedColor: AppColor.inactiveColor,
                        itemBuilder: (context, index) => const Icon(
                          Icons.star_rounded,
                          color: AppColor.yellowColor,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      CustomText(
                        text: rev.review?.toString() ?? '',
                        size: 14.sp,
                        weight: FontWeight.w400,
                      ),
                      if (revImages.isNotEmpty) ...[
                        SizedBox(height: 10.h),
                        SizedBox(
                          height: 56.r,
                          child: ListView.builder(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            itemCount: revImages.length,
                            itemBuilder: (context, i) {
                              final imgUrl = revImages[i].toString();
                              return Padding(
                                padding: EdgeInsets.only(right: 8.w),
                                child: InkWell(
                                  onTap: () {
                                    Get.dialog(
                                      Dialog(
                                        child: Stack(
                                          children: [
                                            CachedNetworkImage(
                                              imageUrl: imgUrl,
                                              fit: BoxFit.contain,
                                            ),
                                            Positioned(
                                              top: 6.h,
                                              right: 6.w,
                                              child: GestureDetector(
                                                onTap: () => Get.back(),
                                                child: Container(
                                                  width: 28.r,
                                                  height: 28.r,
                                                  decoration:
                                                      const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Colors.white,
                                                  ),
                                                  child: Icon(
                                                    Icons.close,
                                                    color: Colors.red,
                                                    size: 18.r,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: CachedNetworkImage(
                                      imageUrl: imgUrl,
                                      height: 56.r,
                                      width: 56.r,
                                      fit: BoxFit.cover,
                                      memCacheWidth: 160,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            if (reviews.length < reviewCount) ...[
              SizedBox(height: 12.h),
              Center(
                child: InkWell(
                  onTap: () {
                    productDetailsController.reviewLimit.value += 3;
                    final resolvedSlug = widget.slug ??
                        data.slug ??
                        widget.productModel?.slug ??
                        widget.categoryWiseProduct?.slug ??
                        widget.allProductModel?.slug ??
                        widget.favoriteItem?.slug ??
                        widget.relatedProduct?.slug ??
                        "";
                    if (resolvedSlug.isNotEmpty) {
                      productDetailsController.fetchProductDetails(
                        slug: resolvedSlug,
                      );
                    }
                  },
                  child: CustomText(
                    text: 'Read More'.tr,
                    color: AppColor.primaryColor,
                    size: 15.sp,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class ShippingReturnView extends StatelessWidget {
  const ShippingReturnView({super.key});

  @override
  Widget build(BuildContext context) {
    final productDetailsController = Get.find<ProductDetailsController>();
    return Obx(() {
      final policy = productDetailsController
              .productModel
              .value
              .data
              ?.shippingAndReturn ??
          '';
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFEFF0F6)),
        ),
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomText(
              text: "SHIPPING_AND_RETURN".tr,
              size: 18.sp,
              weight: FontWeight.w700,
            ),
            SizedBox(height: 8.h),
            if (policy.trim().isEmpty)
              CustomText(
                text: "No Shipping & Return Policy".tr,
                color: AppColor.textColor1,
                size: 14.sp,
              )
            else
              Html(
                data: policy,
                style: {
                  "body": Style(
                    fontFamily: 'Urbanist',
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    color: AppColor.textColor,
                    fontSize: FontSize(14.sp),
                  ),
                },
              ),
          ],
        ),
      );
    });
  }
}
