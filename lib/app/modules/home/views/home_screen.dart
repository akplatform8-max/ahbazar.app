import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/category/views/category_wise_product_screen.dart';
import 'package:shopperz/app/modules/filter/controller/filter_controller.dart';
import 'package:shopperz/app/modules/home/controller/brand_controller.dart';
import 'package:shopperz/app/modules/home/controller/category_controller.dart';
import 'package:shopperz/app/modules/home/controller/flash_sale_controller.dart';
import 'package:shopperz/app/modules/home/controller/popular_product_controller.dart';
import 'package:shopperz/app/modules/home/controller/product_section_controller.dart';
import 'package:shopperz/app/modules/home/controller/promotion_controller.dart';
import 'package:shopperz/app/modules/home/controller/slider_controller.dart';
import 'package:shopperz/app/modules/home/widgets/category.dart';
import 'package:shopperz/app/modules/home/widgets/multi_promotion_banner.dart';
import 'package:shopperz/app/modules/home/widgets/promotion_banner.dart';
import 'package:shopperz/app/modules/home/widgets/slider.dart';
import 'package:shopperz/app/modules/language/controller/language_controller.dart';
import 'package:shopperz/app/modules/product/widgets/product.dart';
import 'package:shopperz/app/modules/product_details/views/product_details.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/app/modules/shipping/controller/show_address_controller.dart';
import 'package:shopperz/data/server/app_server.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/svg_icon.dart';
import 'package:shopperz/widgets/custom_text.dart';
import 'package:shopperz/widgets/shimmer/categories_shimmer.dart';
import 'package:shopperz/widgets/shimmer/product_shimmer.dart';
import 'package:shopperz/widgets/shimmer/slider_shimmer.dart';
import 'package:shopperz/widgets/title.dart';
import '../../../../config/theme/app_color.dart';
import '../../../../widgets/appbar.dart';
import '../../order/views/order_tracking_screen.dart';
import '../../product/views/product_list_screen.dart';
import '../../wishlist/controller/wishlist_controller.dart';
import '../../search/views/search_screen.dart';
import '../widgets/see_all_btn.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  late final SliderController sliderController;
  late final CategoryController categoryController;
  late final ProductSectionController productSectionController;
  late final PromotionalController promotionalController;
  late final AuthController authController;
  late final ProfileController profile;
  late final LanguageController language;
  late final FilterController filterController;
  late final FlashSaleControlelr flashSaleController;
  late final ShowAddressController showAddressController;
  late final WishlistController wishListController;
  late final BrandController brandController;
  late final PopularProductController popularProductController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    sliderController = Get.put(SliderController());
    categoryController = Get.put(CategoryController());
    productSectionController = Get.put(ProductSectionController());
    promotionalController = Get.put(PromotionalController());
    authController = Get.put(AuthController());
    profile = Get.put(ProfileController());
    language = Get.put(LanguageController());
    filterController = Get.put(FilterController());
    flashSaleController = Get.put(FlashSaleControlelr());
    showAddressController = Get.put(ShowAddressController());
    wishListController = Get.put(WishlistController());
    brandController = Get.put(BrandController());
    popularProductController = Get.put(PopularProductController());

    // Fetch secondary data once in background (core home data already pre-fetched in Splash)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSecondaryData();
    });
  }

  void _fetchSecondaryData() {
    profile.getPages();
    authController.getCountryCode();
    language.getLanguageData();
    if (box.read('isLogedIn') != false && box.read('isLogedIn') != null) {
      profile.getAddress();
      profile.getTotalOrdersCount();
      profile.getTotalCompleteOrdersCount();
      profile.getTotalReturnOrdersCount();
      profile.getTotalWalletBalance();
      showAddressController.showAdresses();
    }
  }

  Future<void> _onRefresh() async {
    AppServer.clearCache();
    final tasks = <Future<dynamic>>[
      productSectionController.fetchProductSection(),
      categoryController.fetchCategory(),
      brandController.fetchBrands(),
      sliderController.fetchSlider(),
      promotionalController.fetchPromotion(),
      promotionalController.fetchMultiPromotion(),
      popularProductController.fetchPopularProducts(),
      flashSaleController.fetchFlashSale(),
      profile.getPages(),
      authController.getSetting(),
      authController.getCountryCode(),
      language.getLanguageData(),
    ];
    if (box.read('isLogedIn') != false && box.read('isLogedIn') != null) {
      tasks.addAll([
        profile.getAddress(),
        profile.getTotalOrdersCount(),
        profile.getTotalCompleteOrdersCount(),
        profile.getTotalReturnOrdersCount(),
        profile.getTotalWalletBalance(),
        showAddressController.showAdresses(),
      ]);
    }
    await Future.wait(tasks.map((f) => f.catchError((_) => null)));
  }

  Future<void> _handleFavTap(int productId, bool currentlyWishlisted) async {
    if (box.read('isLogedIn') != false && box.read('isLogedIn') != null) {
      if (currentlyWishlisted) {
        await wishListController.toggleFavoriteFalse(productId);
      } else {
        await wishListController.toggleFavoriteTrue(productId);
      }
      wishListController.showFavorite(productId);
    } else {
      Get.to(() => const SignInScreen());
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
        backgroundColor: AppColor.primaryBackgroundColor,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(48.h),
          child: AppBarWidget(
            isSearch: true,
            svgIcon: SvgIcon.search,
            onTap: () {
              Get.to(() => const SearchScreen());
            },
          ),
        ),
        body: RefreshIndicator(
          color: AppColor.primaryColor,
          onRefresh: _onRefresh,
          child: Padding(
            padding: EdgeInsets.only(top: 16.h, left: 16.w),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: 16.w),
                    child: Obx(() {
                      final data = sliderController.sliderData.value.data;
                      if (data == null) return const SliderSectionShimmer();
                      if (data.isEmpty) return const SizedBox.shrink();
                      return const SliderWidget();
                    }),
                  ),
                  SizedBox(height: 24.h),
                  Obx(() {
                    final cats = categoryController.categoryModel.value.data;
                    if (cats == null) {
                      return Padding(
                        padding: EdgeInsets.only(top: 20.h),
                        child: const CategoriesSectionShimmer(),
                      );
                    }
                    if (cats.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 16.w),
                          child: TitleWidget(text: 'CATEGORIES'.tr),
                        ),
                        const CategoryWidget(),
                      ],
                    );
                  }),
                  const PromotionBanner(),
                  SizedBox(height: 32.h),
                  Obx(() {
                    final sections =
                        productSectionController.productSection.value.data;
                    if (sections == null) return const ProductShimmer();
                    if (sections.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int index = 0; index < sections.length; index++)
                          if (sections[index].products != null &&
                              sections[index].products!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(right: 16.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TitleWidget(
                                    text: sections[index].name.toString(),
                                  ),
                                  SizedBox(height: 12.h),
                                  StaggeredGrid.count(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16.h,
                                    crossAxisSpacing: 16.w,
                                    children: [
                                      for (final prod
                                          in sections[index].products!)
                                        Obx(() {
                                          final isFav = wishListController
                                                  .favList
                                                  .contains(prod.id!) ||
                                              prod.wishlist == true;
                                          return ProductWidget(
                                            onTap: () {
                                              Get.to(
                                                () => ProductDetailsScreen(
                                                  sectionModel: sections[index],
                                                  productModel: prod,
                                                ),
                                              );
                                            },
                                            favTap: () => _handleFavTap(
                                              prod.id!,
                                              prod.wishlist == true,
                                            ),
                                            wishlist: isFav,
                                            productImage: prod.cover ?? '',
                                            title: prod.name,
                                            rating: prod.ratingStar,
                                            currentPrice: prod.currencyPrice,
                                            discountPrice: prod.discountedPrice,
                                            textRating: prod.ratingStarCount,
                                            flashSale: prod.flashSale ?? false,
                                            isOffer: prod.isOffer ?? false,
                                          );
                                        }),
                                    ],
                                  ),
                                  SizedBox(height: 32.h),
                                  MultiPromotionBanner(pIndex: index),
                                ],
                              ),
                            ),
                      ],
                    );
                  }),
                  Obx(() {
                    final popular =
                        popularProductController.popularModel.value.data;
                    if (popular == null) return const ProductShimmer();
                    if (popular.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TitleWidget(text: "Most Popular".tr),
                              SeeAllButton(
                                onTap: () {
                                  Get.to(
                                    () => const ProductlistScreen(
                                      id: 5,
                                      title: "Most Popular",
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          StaggeredGrid.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16.h,
                            crossAxisSpacing: 16.w,
                            children: [
                              for (final item in popular)
                                Obx(() {
                                  final isFav = wishListController.favList
                                          .contains(item.id!) ||
                                      item.wishlist == true;
                                  return ProductWidget(
                                    onTap: () {
                                      Get.to(
                                        () => ProductDetailsScreen(
                                          individualProduct: item,
                                        ),
                                      );
                                    },
                                    wishlist: isFav,
                                    favTap: () => _handleFavTap(
                                      item.id!,
                                      item.wishlist == true,
                                    ),
                                    productImage: item.cover ?? '',
                                    title: item.name,
                                    rating: item.ratingStar.toString(),
                                    currentPrice: item.currencyPrice,
                                    discountPrice: item.discountedPrice,
                                    textRating: item.ratingStarCount,
                                    flashSale: item.flashSale ?? false,
                                    isOffer: item.isOffer ?? false,
                                  );
                                }),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  SizedBox(height: 34.h),
                  Obx(() {
                    final flashList =
                        flashSaleController.flashSaleModel.value.data;
                    if (flashList == null) return const ProductShimmer();
                    if (flashList.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TitleWidget(text: 'Flash Sale'.tr),
                              SeeAllButton(
                                onTap: () {
                                  Get.to(
                                    () => const ProductlistScreen(
                                      id: 10,
                                      title: "Flash Sale",
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),
                          StaggeredGrid.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 16.h,
                            crossAxisSpacing: 16.w,
                            children: [
                              for (final flashSale in flashList)
                                Obx(() {
                                  final isFav = wishListController.favList
                                          .contains(flashSale.id!) ||
                                      flashSale.wishlist == true;
                                  return ProductWidget(
                                    onTap: () {
                                      Get.to(
                                        () => ProductDetailsScreen(
                                          individualProduct: flashSale,
                                        ),
                                      );
                                    },
                                    wishlist: isFav,
                                    favTap: () => _handleFavTap(
                                      flashSale.id!,
                                      flashSale.wishlist == true,
                                    ),
                                    favColor: isFav
                                        ? SvgIcon.filledHeart
                                        : SvgIcon.heart,
                                    productImage: flashSale.cover ?? '',
                                    title: flashSale.name,
                                    rating: flashSale.ratingStar.toString(),
                                    currentPrice: flashSale.currencyPrice,
                                    discountPrice: flashSale.discountedPrice,
                                    textRating: flashSale.ratingStarCount,
                                    flashSale: flashSale.flashSale ?? false,
                                    isOffer: flashSale.isOffer ?? false,
                                  );
                                }),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                  SizedBox(height: 34.h),
                  Obx(() {
                    final brands = brandController.brandModel.value.data;
                    if (brands == null || brands.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitleWidget(text: "Popular Brands".tr),
                        SizedBox(height: 16.h),
                        SizedBox(
                          height: 100.h,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            cacheExtent: 300,
                            itemCount: brands.length,
                            itemBuilder: (context, index) {
                              final brand = brands[index];
                              return RepaintBoundary(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16.r),
                                  onTap: () {
                                    filterController.addBrandId(
                                      brand.id.toString(),
                                    );
                                    Get.to(
                                      () => CategoryWiseProductScreen(
                                        brandName: brand.name,
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 4.w),
                                    child: Ink(
                                      height: 90,
                                      width: 100,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color: AppColor.borderColor,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(8.sp),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            CachedNetworkImage(
                                              imageUrl: brand.cover.toString(),
                                              height: 24.h,
                                              width: 60.w,
                                              fit: BoxFit.contain,
                                              memCacheWidth: 160,
                                              fadeInDuration: const Duration(
                                                  milliseconds: 120),
                                              placeholder: (context, url) =>
                                                  const SizedBox(
                                                      height: 24, width: 60),
                                              errorWidget: (context, url,
                                                      error) =>
                                                  const Icon(Icons.storefront,
                                                      size: 20,
                                                      color: Colors.grey),
                                            ),
                                            SizedBox(height: 12.h),
                                            CustomText(
                                              text: brand.name ?? "",
                                              color: AppColor.textColor,
                                              weight: FontWeight.w600,
                                              size: 12.sp,
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 24.h),
                        // Order Tracking Banner Card (matching Web)
                        InkWell(
                          onTap: () {
                            Get.to(() => const OrderTrackingScreen());
                          },
                          borderRadius: BorderRadius.circular(18.r),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.r),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF4F1),
                              borderRadius: BorderRadius.circular(18.r),
                              border: Border.all(
                                color: AppColor.primaryColor.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 46.r,
                                  width: 46.r,
                                  decoration: const BoxDecoration(
                                    color: AppColor.primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.local_shipping_rounded,
                                    color: Colors.white,
                                    size: 24.r,
                                  ),
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CustomText(
                                        text: 'TRACK_ORDER'.tr,
                                        size: 16.sp,
                                        weight: FontWeight.w700,
                                        color: AppColor.textColor,
                                      ),
                                      SizedBox(height: 3.h),
                                      CustomText(
                                        text:
                                            'Order ID, Tracking Code or Phone'
                                                .tr,
                                        size: 12.sp,
                                        color: AppColor.textColor1,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16.r,
                                  color: AppColor.primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 110.h),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
