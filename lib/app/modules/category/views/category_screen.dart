import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/category/controller/category_tree_controller.dart';
import 'package:shopperz/app/modules/category/views/category_wise_product_screen.dart';
import 'package:shopperz/app/modules/category/widgets/category_widget.dart';
import 'package:shopperz/app/modules/sub_category/views/sub_category_screen.dart';
import 'package:shopperz/data/server/app_server.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/widgets/loader/loader.dart';

import '../../../../config/theme/app_color.dart';
import '../../../../widgets/appbar.dart';
import '../../../../widgets/textwidget.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with AutomaticKeepAliveClientMixin {
  final categoryTreeController = Get.put(CategoryTreeController());

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    if (categoryTreeController.categoryTreeList.isEmpty) {
      categoryTreeController.fetchCategoryTree();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(48.h),
          child: const AppBarWidget(isSearch: false),
        ),
        body: Obx(
          () {
            final list = categoryTreeController.categoryTreeList;
            final loading = categoryTreeController.isLoading.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    AppServer.clearCache();
                    await categoryTreeController.fetchCategoryTree();
                  },
                  color: AppColor.primaryColor,
                  child: list.isEmpty && !loading
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(top: 100.h),
                          children: [
                            Center(
                              child: Column(
                                children: [
                                  Image.asset(
                                    AppImages.emptyIcon,
                                    height: 220.h,
                                    width: 220.w,
                                  ),
                                  SizedBox(height: 16.h),
                                  TextWidget(
                                    text: 'NO_SUB_CATEGORY_FOUND'.tr,
                                    textAlign: TextAlign.center,
                                    color: AppColor.textColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: EdgeInsets.only(
                            top: 16.h,
                            left: 16.w,
                            right: 16.w,
                            bottom: 90.h,
                          ),
                          itemCount: list.length,
                          itemBuilder: (context, index) {
                            final item = list[index];
                            return RepaintBoundary(
                              child: CategoryList(
                                text: item.name.toString(),
                                onTapProduct: () {
                                  Get.to(
                                    () => CategoryWiseProductScreen(
                                      categoryTreeModel: item,
                                    ),
                                  );
                                },
                                onTapSubCategory: () {
                                  Get.to(
                                    () => SubCategoryScreen(
                                      categoryTreeModel: item,
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
                if (loading && list.isEmpty)
                  const Positioned(child: LoaderCircle()),
              ],
            );
          },
        ),
      ),
    );
  }
}
