import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/category/views/category_wise_product_screen.dart';
import 'package:shopperz/app/modules/home/controller/category_controller.dart';
import 'package:shopperz/widgets/textwidget.dart';
import '../../../../config/theme/app_color.dart';

class CategoryWidget extends StatelessWidget {
  const CategoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();

    return Container(
      height: 112.h,
      width: double.infinity,
      color: AppColor.whiteColor,
      child: Obx(() {
        final category = categoryController.categoryModel.value.data!;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          cacheExtent: 300,
          itemCount: category.length,
          itemBuilder: (context, index) {
            final item = category[index];
            return RepaintBoundary(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.only(right: 12.w),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8.r),
                    onTap: () {
                      Get.to(
                        () => CategoryWiseProductScreen(
                          categoryModel: item,
                        ),
                      );
                    },
                    child: Container(
                      height: 88.h,
                      width: 72.w,
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor,
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: const Color(0xFFF0F0F5),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            offset: const Offset(0, 2),
                            blurRadius: 6.r,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(8.r),
                              topRight: Radius.circular(8.r),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: item.thumb.toString(),
                              height: 50.h,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              memCacheWidth: 180,
                              fadeInDuration: const Duration(milliseconds: 120),
                              placeholder: (context, url) => const ColoredBox(
                                color: Color(0xFFF3F4F8),
                              ),
                              errorWidget: (context, url, error) =>
                                  const ColoredBox(
                                color: Color(0xFFF3F4F8),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(horizontal: 2.w),
                              decoration: BoxDecoration(
                                color: AppColor.whiteColor,
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(8.r),
                                  bottomRight: Radius.circular(8.r),
                                ),
                              ),
                              child: Center(
                                child: TextWidget(
                                  text: item.name,
                                  textAlign: TextAlign.center,
                                  color: AppColor.titleTextColor,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
