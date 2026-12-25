import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/category/controller/category_wise_product_controller.dart';
import 'package:shopperz/app/modules/category/model/category_wise_product.dart'
    as category_product;
import 'package:shopperz/app/modules/home/model/product_section.dart'
    as section_product;
import 'package:shopperz/app/modules/home/model/popular_product.dart'
    // ignore: library_prefixes
    as Product;
import 'package:shopperz/app/modules/navbar/controller/navbar_controller.dart';
import 'package:shopperz/app/modules/product/widgets/product.dart';
import 'package:shopperz/app/modules/product_details/controller/product_details_controller.dart';
import 'package:shopperz/app/modules/product_details/model/related_product.dart';
import 'package:shopperz/app/modules/promotion/model/promotion_wise_product.dart';
import 'package:shopperz/app/modules/search/model/all_product.dart';
import 'package:shopperz/app/modules/shipping/views/shipping_information_screen.dart';
import 'package:shopperz/app/modules/wishlist/controller/wishlist_controller.dart';
import 'package:shopperz/app/modules/wishlist/model/fav_model.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/helper.dart/currency_formatter.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/custom_tabbar.dart';
import 'package:shopperz/widgets/shimmer/product_details_shimmer.dart';
import 'package:shopperz/widgets/textwidget.dart';
import '../../../../config/theme/app_color.dart';
import '../../../../utils/svg_icon.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/custom_text_with_currency.dart';
import '../../../../widgets/secondary_appbar.dart';
import '../../search/views/search_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    this.productModel,
    this.sectionModel,
    this.categoryWiseProduct,
    this.allProductModel,
    this.favoriteItem,
    this.relatedProduct,
    this.product,
    this.data,
    this.individualProduct,
  });
  final category_product.Product? categoryWiseProduct;
  final section_product.Product? productModel;
  final section_product.Datum? sectionModel;
  final Datum? allProductModel;
  final FavoriteItem? favoriteItem;
  final RelatedProduct? relatedProduct;
  final Product.Datum? product;
  final Product.Datum? individualProduct;
  final PromotionProduct? data;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final navController = Get.put(NavbarController());
  final productDetailsController = Get.put(ProductDetailsController());
  final cartController = Get.find<CartController>();
  final wishlistController = Get.put(WishlistController());
  final authController = Get.put(AuthController());
  final categoryWiseProductController = Get.put(
    CategoryWiseProductController(),
  );

  final PageController _imagePageController = PageController();
  int _selectedImageIndex = 0;
  bool _isSubmittingCart = false;

  @override
  void initState() {
    super.initState();
    cartController.numOfItems.value = 1;
    productDetailsController.resetProductState();
    _seedInstantPreview();
    initialCallMethod();
  }

  /// Paints Product Details on Frame 1 (0ms) using the card data already in memory!
  void _seedInstantPreview() {
    final p = widget.product ?? widget.individualProduct;
    final pm = widget.productModel;
    final cw = widget.categoryWiseProduct;
    final all = widget.allProductModel;
    final fav = widget.favoriteItem;
    final rel = widget.relatedProduct;
    final promo = widget.data;

    final int? id = p?.id ?? pm?.id ?? cw?.id ?? all?.id ?? fav?.id ?? rel?.id ?? promo?.id;
    final String? name = p?.name ?? pm?.name ?? cw?.name ?? all?.name ?? fav?.name ?? rel?.name ?? promo?.name;
    final String? slug = _resolveSlug();
    final String? img = p?.cover ?? pm?.cover ?? cw?.cover ?? all?.cover ?? fav?.cover ?? rel?.cover ?? promo?.cover;
    final String? price = p?.currencyPrice ?? pm?.currencyPrice ?? cw?.currencyPrice ?? all?.currencyPrice ?? fav?.currencyPrice ?? rel?.currencyPrice ?? promo?.currencyPrice;
    final String? oldPrice = p?.discountedPrice ?? pm?.discountedPrice ?? cw?.discountedPrice ?? all?.discountedPrice ?? fav?.discountedPrice ?? rel?.discountedPrice ?? promo?.discountedPrice;
    final bool? offer = p?.isOffer ?? pm?.isOffer ?? cw?.isOffer ?? all?.isOffer ?? fav?.isOffer ?? rel?.isOffer ?? promo?.isOffer;
    final String? rating = (p?.ratingStar ?? pm?.ratingStar ?? cw?.ratingStar ?? all?.ratingStar ?? fav?.ratingStar ?? rel?.ratingStar ?? promo?.ratingStar)?.toString();
    final int? ratingCount = p?.ratingStarCount ?? pm?.ratingStarCount ?? cw?.ratingStarCount ?? all?.ratingStarCount ?? fav?.ratingStarCount ?? rel?.ratingStarCount ?? promo?.ratingStarCount;
    final bool? wish = p?.wishlist ?? pm?.wishlist ?? cw?.wishlist ?? all?.wishlist ?? fav?.wishlist ?? rel?.wishlist ?? promo?.wishlist;

    productDetailsController.seedPreview(
      id: id,
      name: name,
      slug: slug,
      image: img,
      currencyPrice: price,
      oldCurrencyPrice: oldPrice,
      isOffer: offer,
      ratingStar: rating,
      ratingStarCount: ratingCount,
      wishlist: wish,
    );
  }

  String _resolveSlug() {
    return widget.productModel?.slug ??
        widget.categoryWiseProduct?.slug ??
        widget.allProductModel?.slug ??
        widget.favoriteItem?.slug ??
        widget.relatedProduct?.slug ??
        widget.individualProduct?.slug ??
        widget.product?.slug ??
        widget.data?.slug ??
        "";
  }

  String _resolveProductId() {
    return widget.productModel?.id?.toString() ??
        widget.categoryWiseProduct?.id?.toString() ??
        widget.allProductModel?.id?.toString() ??
        widget.favoriteItem?.id?.toString() ??
        widget.relatedProduct?.id?.toString() ??
        widget.individualProduct?.id?.toString() ??
        widget.product?.id?.toString() ??
        widget.data?.id?.toString() ??
        "0";
  }

  Future<void> initialCallMethod() async {
    final slug = _resolveSlug();
    final productId = _resolveProductId();
    await Future.wait([
      productDetailsController.fetchProductDetails(slug: slug),
      productDetailsController.fetchRelatedProduct(slug: slug),
      productDetailsController.fetchInitialVariation(productId: productId),
    ]);
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      productDetailsController.resetProductState();
    });
    super.dispose();
  }

  bool get _hasVariations {
    final initVars = productDetailsController.initialVariationModel.value.data;
    return initVars != null && initVars.isNotEmpty;
  }

  int get _effectiveStock {
    if (_hasVariations) {
      return productDetailsController.variationsStock.value;
    }
    return productDetailsController.productModel.value.data?.stock ?? 0;
  }

  bool get _canPurchase {
    if (_hasVariations) {
      return productDetailsController.variationProductId.value.isNotEmpty &&
          productDetailsController.variationsStock.value > 0;
    }
    return (productDetailsController.productModel.value.data?.stock ?? 0) > 0;
  }

  double get _unitNumericPrice {
    final varPrice = productDetailsController.variationProductPrice.value;
    if (varPrice.isNotEmpty) {
      return double.tryParse(varPrice) ?? 0.0;
    }
    final basePrice =
        productDetailsController.productModel.value.data?.price?.toString() ??
        '0';
    return double.tryParse(basePrice) ?? 0.0;
  }

  double _safeAvgRating(dynamic star, int? count) {
    if (star == null || count == null || count <= 0) return 0.0;
    final parsed = double.tryParse(star.toString()) ?? 0.0;
    final avg = parsed / count;
    if (avg.isNaN || avg.isInfinite) return 0.0;
    return avg.clamp(0.0, 5.0);
  }

  int? _calcDiscountPercent(dynamic priceStr, dynamic oldPriceStr) {
    final p = double.tryParse(priceStr?.toString() ?? '') ?? 0;
    final oldP = double.tryParse(oldPriceStr?.toString() ?? '') ?? 0;
    if (oldP <= 0 || p <= 0 || p >= oldP) return null;
    return (((oldP - p) / oldP) * 100).round();
  }

  Future<void> _handleAddOrBuy({required bool buyNow}) async {
    if (_isSubmittingCart) return;
    final loggedIn =
        box.read("isLogedIn") == true;
    if (!loggedIn) {
      customSnackbar(
        "Login Required".tr,
        "Please login or register first".tr,
        AppColor.primaryColor,
      );
      Get.to(() => const SignInScreen());
      return;
    }

    final data = productDetailsController.productModel.value.data;
    if (data == null) return;

    if (_hasVariations) {
      if (productDetailsController.variationProductId.value.isEmpty) {
        customSnackbar(
          "INFO".tr,
          "Please select product options first".tr,
          AppColor.error,
        );
        return;
      }
      if (productDetailsController.variationsStock.value <= 0) {
        customSnackbar("INFO".tr, "Stock Out".tr, AppColor.error);
        return;
      }
    } else {
      if ((data.stock ?? 0) <= 0) {
        customSnackbar("INFO".tr, "Stock Out".tr, AppColor.error);
        return;
      }
    }

    setState(() => _isSubmittingCart = true);
    try {
      if (_hasVariations) {
        await productDetailsController.finalVariation(
          id: productDetailsController.variationProductId.value,
        );
      }

      cartController.totalIndividualProductTax = 0.0;
      final taxes = data.taxes ?? [];
      for (final e in taxes) {
        cartController.totalIndividualProductTax +=
            double.tryParse(e.taxRate?.toString() ?? '0') ?? 0.0;
      }

      final taxMap = taxes.map((e) {
        return {
          "id": e.id?.toInt() ?? 0,
          "name": e.name?.toString() ?? '',
          "code": e.code?.toString() ?? '',
          "tax_rate": double.tryParse(e.taxRate?.toString() ?? '0') ?? 0.0,
          'tax_amount': double.tryParse(cartController.totalTax.toString()) ?? 0.0,
        };
      }).toList();

      final isFreeProductShipping =
          authController.settingModel?.data?.shippingSetupMethod?.toString() ==
              "5" &&
          data.shipping?.shippingType?.toString() == "5";
      final shippingAmt = isFreeProductShipping
          ? "0"
          : (data.shipping?.shippingCost?.toString() ?? "0");
      final flatCost =
          authController.settingModel?.data?.shippingSetupFlatRateWiseCost
              ?.toString() ??
          "0";

      cartController.addItem(
        variationStock: _hasVariations
            ? productDetailsController.variationsStock.value
            : -1,
        product: productDetailsController.productModel.value,
        variationId: _hasVariations
            ? (int.tryParse(productDetailsController.variationProductId.value) ??
                  0)
            : 0,
        shippingAmount: shippingAmt,
        finalVariation: productDetailsController.finalVariationString,
        sku: _hasVariations
            ? productDetailsController.variationsku.value
            : (data.sku ?? ''),
        taxJson: taxMap,
        stock: _hasVariations
            ? productDetailsController.variationsStock.value
            : (data.stock ?? 0),
        shipping: data.shipping,
        productVariationPrice: _hasVariations
            ? productDetailsController.variationProductPrice.value
            : data.price,
        productVariationOldPrice: _hasVariations
            ? productDetailsController.variationProductOldPrice.value
            : data.oldPrice,
        productVariationCurrencyPrice: _hasVariations
            ? productDetailsController.variationProductCurrencyPrice.value
            : data.currencyPrice,
        productVariationOldCurrencyPrice: _hasVariations
            ? productDetailsController.variationProductOldCurrencyPrice.value
            : data.oldCurrencyPrice,
        totalTax: cartController.totalIndividualProductTax,
        flatShippingCost: flatCost,
      );

      cartController.calculateShippingCharge(
        shippingMethodStatus: authController.shippingMethod,
        shippingType: data.shipping?.shippingType?.toString() ?? "0",
        isProductQntyMultiply:
            data.shipping?.isProductQuantityMultiply?.toString() ?? "0",
        flatShippingCharge:
            authController.settingModel?.data?.shippingSetupFlatRateWiseCost,
      );

      if (cartController.isProductAdded) {
        if (buyNow) {
          final loggedIn =
              box.read("isLogedIn") != false && box.read("isLogedIn") != null;
          if (loggedIn) {
            Get.to(() => const ShippingInformationScreen());
          } else {
            Get.to(() => const SignInScreen());
          }
        } else {
          customSnackbar(
            "SUCCESS".tr,
            "Product added to cart".tr,
            AppColor.success,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmittingCart = false);
    }
  }

  void _incrementQty() {
    final data = productDetailsController.productModel.value.data;
    if (data == null) return;
    final stock = _effectiveStock;
    final maxPurchase = data.maximumPurchaseQuantity ?? 9999;
    final limit = (maxPurchase > 0 && maxPurchase < stock) ? maxPurchase : stock;
    if (stock <= 0) return;
    if (cartController.numOfItems.value < limit) {
      cartController.numOfItems.value++;
    } else if (maxPurchase > 0 && cartController.numOfItems.value >= maxPurchase) {
      customSnackbar(
        "INFO".tr,
        "MAXIMUM_PURCHASE_QUANTITY_LIMIT_EXCEEDED".tr,
        AppColor.error,
      );
    }
  }

  void _decrementQty() {
    if (cartController.numOfItems.value > 1) {
      cartController.numOfItems.value--;
    }
  }

  Future<void> _toggleProductWishlist() async {
    final data = productDetailsController.productModel.value.data;
    if (data == null || data.id == null) return;
    final loggedIn =
        box.read('isLogedIn') != false && box.read('isLogedIn') != null;
    if (!loggedIn) {
      Get.to(() => const SignInScreen());
      return;
    }
    final id = data.id!;
    final isFav =
        wishlistController.favList.contains(id) || data.wishlist == true;
    if (isFav) {
      data.wishlist = false;
      wishlistController.favList.remove(id);
      await wishlistController.toggleFavoriteFalse(id);
      wishlistController.showFavorite(id);
    } else {
      data.wishlist = true;
      if (!wishlistController.favList.contains(id)) {
        wishlistController.favList.add(id);
      }
      await wishlistController.toggleFavoriteTrue(id);
      wishlistController.showFavorite(id);
    }
    productDetailsController.productModel.refresh();
  }

  void _selectVariationItem({
    required int level,
    required int index,
    required dynamic item,
  }) async {
    cartController.numOfItems.value = 1;

    final selectedIndices = [
      productDetailsController.selectedIndex1,
      productDetailsController.selectedIndex2,
      productDetailsController.selectedIndex3,
      productDetailsController.selectedIndex4,
      productDetailsController.selectedIndex5,
      productDetailsController.selectedIndex6,
      productDetailsController.selectedIndex7,
    ];

    final childModels = [
      productDetailsController.childrenVariationModel1,
      productDetailsController.childrenVariationModel2,
      productDetailsController.childrenVariationModel3,
      productDetailsController.childrenVariationModel4,
      productDetailsController.childrenVariationModel5,
      productDetailsController.childrenVariationModel6,
    ];

    selectedIndices[level].value = index;
    for (int i = level + 1; i < selectedIndices.length; i++) {
      selectedIndices[i].value = -1;
    }
    for (int i = level; i < childModels.length; i++) {
      childModels[i].value.data?.clear();
      childModels[i].refresh();
    }

    if (item.sku != null) {
      productDetailsController.variationProductId.value =
          item.id?.toString() ?? '';
      productDetailsController.variationProductPrice.value =
          item.price?.toString() ?? '';
      productDetailsController.variationProductCurrencyPrice.value =
          item.currencyPrice?.toString() ?? '';
      productDetailsController.variationProductOldPrice.value =
          item.oldPrice?.toString() ?? '';
      productDetailsController.variationProductOldCurrencyPrice.value =
          item.oldCurrencyPrice?.toString() ?? '';
      productDetailsController.variationsku.value = item.sku?.toString() ?? '';
      productDetailsController.variationsStock.value =
          (item.stock as num?)?.toInt() ?? 0;
    } else {
      productDetailsController.variationProductId.value = '';
      productDetailsController.variationProductPrice.value = '';
      productDetailsController.variationProductCurrencyPrice.value = '';
      productDetailsController.variationProductOldPrice.value = '';
      productDetailsController.variationProductOldCurrencyPrice.value = '';
      productDetailsController.variationsku.value = '';
      productDetailsController.variationsStock.value = -1;

      final varId = item.id?.toString() ?? '';
      if (varId.isNotEmpty) {
        switch (level) {
          case 0:
            await productDetailsController.fetchChildrenVariation1(
              initialVariationId: varId,
            );
            break;
          case 1:
            await productDetailsController.fetchChildrenVariation2(
              initialVariationId: varId,
            );
            break;
          case 2:
            await productDetailsController.fetchChildrenVariation3(
              initialVariationId: varId,
            );
            break;
          case 3:
            await productDetailsController.fetchChildrenVariation4(
              initialVariationId: varId,
            );
            break;
          case 4:
            await productDetailsController.fetchChildrenVariation5(
              initialVariationId: varId,
            );
            break;
          case 5:
            await productDetailsController.fetchChildrenVariation6(
              initialVariationId: varId,
            );
            break;
        }
      }
    }
  }

  Widget _buildVariationRow({
    required int level,
    required List<dynamic>? items,
    required RxInt selectedRx,
  }) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    final attrName = items.first.productAttributeName?.toString().tr ?? '';
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (attrName.isNotEmpty)
            CustomText(
              text: '$attrName:',
              size: 14.sp,
              weight: FontWeight.w600,
              color: AppColor.textColor,
            ),
          SizedBox(height: 8.h),
          SizedBox(
            height: 36.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Obx(() {
                  final isSel = selectedRx.value == index;
                  return GestureDetector(
                    onTap: () => _selectVariationItem(
                      level: level,
                      index: index,
                      item: item,
                    ),
                    child: Container(
                      margin: EdgeInsets.only(right: 8.w),
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      decoration: BoxDecoration(
                        color: isSel
                            ? AppColor.primaryColor
                            : const Color(0xFFF7F7FC),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: isSel
                              ? AppColor.primaryColor
                              : const Color(0xFFD9DBE9),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: CustomText(
                        text: item.productAttributeOptionName?.toString() ?? '',
                        color: isSel ? Colors.white : AppColor.textColor,
                        size: 13.sp,
                        weight: FontWeight.w600,
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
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
        backgroundColor: AppColor.whiteColor,
        appBar: SecondaryAppBar(
          title: "Product Details".tr,
          onTap: () {
            Get.to(() => const SearchScreen());
          },
        ),
        bottomNavigationBar: Obx(() {
          if (productDetailsController.isLaoding.value == 1 ||
              productDetailsController.productModel.value.data == null) {
            return const SizedBox.shrink();
          }
          return _buildStickyBottomBar();
        }),
        body: RefreshIndicator(
          color: AppColor.primaryColor,
          onRefresh: () async {
            productDetailsController.resetProductState();
            _selectedImageIndex = 0;
            await initialCallMethod();
          },
          child: Obx(() {
            if (productDetailsController.isLaoding.value == 1) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: const SingleChildScrollView(
                  child: ProductDetailsShimmer(),
                ),
              );
            }

            final data = productDetailsController.productModel.value.data;
            if (data == null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        size: 48.r,
                        color: AppColor.textColor1,
                      ),
                      SizedBox(height: 12.h),
                      CustomText(
                        text: "Could not load product details".tr,
                        size: 16.sp,
                        weight: FontWeight.w600,
                      ),
                      SizedBox(height: 14.h),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        onPressed: initialCallMethod,
                        child: Text(
                          "Retry".tr,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final gallery = <String>[
              if (data.images != null && data.images!.isNotEmpty)
                ...data.images!
              else if (data.image != null && data.image!.isNotEmpty)
                data.image!,
            ];

            final activeCurrencyPrice =
                productDetailsController
                    .variationProductCurrencyPrice
                    .value
                    .isNotEmpty
                ? productDetailsController.variationProductCurrencyPrice.value
                : (data.currencyPrice ?? '');

            final activeOldCurrencyPrice =
                productDetailsController
                    .variationProductOldCurrencyPrice
                    .value
                    .isNotEmpty
                ? productDetailsController
                      .variationProductOldCurrencyPrice
                      .value
                : (data.oldCurrencyPrice ?? '');

            final activePriceRaw =
                productDetailsController.variationProductPrice.value.isNotEmpty
                ? productDetailsController.variationProductPrice.value
                : data.price;

            final activeOldPriceRaw =
                productDetailsController
                    .variationProductOldPrice
                    .value
                    .isNotEmpty
                ? productDetailsController.variationProductOldPrice.value
                : data.oldPrice;

            final discountPct = data.isOffer == true
                ? _calcDiscountPercent(activePriceRaw, activeOldPriceRaw)
                : null;

            final reviewCount = data.ratingStarCount ?? 0;
            final avgRating = _safeAvgRating(data.ratingStar, reviewCount);
            final isFav =
                wishlistController.favList.contains(data.id) ||
                data.wishlist == true;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Swipeable Product Image Gallery
                  if (gallery.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.r),
                      child: SizedBox(
                        height: 330.h,
                        width: double.infinity,
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _imagePageController,
                              itemCount: gallery.length,
                              onPageChanged: (idx) {
                                setState(() => _selectedImageIndex = idx);
                              },
                              itemBuilder: (context, idx) {
                                return CachedNetworkImage(
                                  imageUrl: gallery[idx],
                                  memCacheWidth: 900,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 330.h,
                                  fadeInDuration: const Duration(
                                    milliseconds: 120,
                                  ),
                                  placeholder: (context, url) => Container(
                                    color: const Color(0xFFF3F4F8),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: const Color(0xFFF3F4F8),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 40.r,
                                          color: AppColor.textColor1,
                                        ),
                                      ),
                                );
                              },
                            ),
                            if (discountPct != null && discountPct > 0)
                              Positioned(
                                top: 12.h,
                                left: 12.w,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColor.primaryColor,
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: CustomText(
                                    text: '-$discountPct%',
                                    color: Colors.white,
                                    size: 12.sp,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            if (gallery.length > 1)
                              Positioned(
                                bottom: 10.h,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(gallery.length, (i) {
                                    final active = _selectedImageIndex == i;
                                    return AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      margin: EdgeInsets.symmetric(
                                        horizontal: 3.w,
                                      ),
                                      height: 6.h,
                                      width: active ? 18.w : 6.w,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppColor.primaryColor
                                            : Colors.white.withValues(
                                                alpha: 0.75,
                                              ),
                                        borderRadius: BorderRadius.circular(
                                          6.r,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (gallery.length > 1) ...[
                      SizedBox(height: 10.h),
                      SizedBox(
                        height: 68.r,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: gallery.length,
                          itemBuilder: (context, index) {
                            final active = _selectedImageIndex == index;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _selectedImageIndex = index);
                                _imagePageController.animateToPage(
                                  index,
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 8.w),
                                width: 68.r,
                                height: 68.r,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    color: active
                                        ? AppColor.primaryColor
                                        : const Color(0xFFE5E7EB),
                                    width: active ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: CachedNetworkImage(
                                    imageUrl: gallery[index],
                                    memCacheWidth: 200,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) => Container(
                                      color: const Color(0xFFF3F4F8),
                                    ),
                                    errorWidget: (_, __, ___) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],

                  SizedBox(height: 18.h),

                  // Title & Circular Wishlist Heart (Web layout)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomText(
                          textAlign: TextAlign.left,
                          text: data.name ?? '',
                          size: 21.sp,
                          weight: FontWeight.w700,
                          color: AppColor.textColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      InkWell(
                        onTap: _toggleProductWishlist,
                        borderRadius: BorderRadius.circular(24.r),
                        child: Container(
                          height: 42.r,
                          width: 42.r,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isFav
                                  ? AppColor.primaryColor
                                  : const Color(0xFFD9DBE9),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: SvgPicture.asset(
                            isFav ? SvgIcon.filledHeart : SvgIcon.heart,
                            height: 20.r,
                            width: 20.r,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  // Rating row (safe against 0 reviews)
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: avgRating,
                        itemSize: 15.r,
                        unratedColor: AppColor.inactiveColor,
                        itemBuilder: (context, index) => const Icon(
                          Icons.star_rounded,
                          color: AppColor.yellowColor,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      CustomText(
                        text: avgRating.toStringAsFixed(1),
                        size: 13.sp,
                        weight: FontWeight.w700,
                      ),
                      SizedBox(width: 4.w),
                      CustomText(
                        text: "($reviewCount ${'REVIEW'.tr})",
                        size: 13.sp,
                        color: AppColor.textColor1,
                      ),
                    ],
                  ),

                  SizedBox(height: 14.h),

                  // Web-style Price Panel (#F7F7FC)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F7FC),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CustomTextWithCurrency(
                          text: activeCurrencyPrice,
                          size: 24.sp,
                          weight: FontWeight.w700,
                          color: AppColor.textColor,
                        ),
                        if (data.isOffer == true &&
                            activeOldCurrencyPrice.isNotEmpty) ...[
                          SizedBox(width: 12.w),
                          Padding(
                            padding: EdgeInsets.only(bottom: 2.h),
                            child: CustomTextWithCurrency(
                              text: activeOldCurrencyPrice,
                              textDecoration: TextDecoration.lineThrough,
                              color: AppColor.primaryColor,
                              size: 15.sp,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),
                  Divider(height: 1.h, color: const Color(0xFFEFF0F6)),
                  SizedBox(height: 16.h),

                  // Variations (all nested levels cleanly rendered)
                  _buildVariationRow(
                    level: 0,
                    items: productDetailsController
                        .initialVariationModel
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex1,
                  ),
                  _buildVariationRow(
                    level: 1,
                    items: productDetailsController
                        .childrenVariationModel1
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex2,
                  ),
                  _buildVariationRow(
                    level: 2,
                    items: productDetailsController
                        .childrenVariationModel2
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex3,
                  ),
                  _buildVariationRow(
                    level: 3,
                    items: productDetailsController
                        .childrenVariationModel3
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex4,
                  ),
                  _buildVariationRow(
                    level: 4,
                    items: productDetailsController
                        .childrenVariationModel4
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex5,
                  ),
                  _buildVariationRow(
                    level: 5,
                    items: productDetailsController
                        .childrenVariationModel5
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex6,
                  ),
                  _buildVariationRow(
                    level: 6,
                    items: productDetailsController
                        .childrenVariationModel6
                        .value
                        .data,
                    selectedRx: productDetailsController.selectedIndex7,
                  ),

                  // Quantity & Availability row (Web style)
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: "QUANTITY".tr,
                            size: 13.sp,
                            weight: FontWeight.w600,
                            color: AppColor.textColor1,
                          ),
                          SizedBox(height: 8.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24.r),
                              border: Border.all(
                                color: const Color(0xFFD9DBE9),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: _decrementQty,
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: Container(
                                    height: 30.r,
                                    width: 30.r,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF7F7FC),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.remove_rounded,
                                      size: 18.r,
                                      color: cartController.numOfItems.value > 1
                                          ? AppColor.primaryColor
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                  ),
                                  child: CustomText(
                                    text:
                                        '${cartController.numOfItems.value}',
                                    size: 15.sp,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                InkWell(
                                  onTap: _incrementQty,
                                  borderRadius: BorderRadius.circular(20.r),
                                  child: Container(
                                    height: 30.r,
                                    width: 30.r,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFF7F7FC),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.add_rounded,
                                      size: 18.r,
                                      color:
                                          (_effectiveStock > 0 &&
                                              cartController.numOfItems.value <
                                                  _effectiveStock)
                                          ? AppColor.primaryColor
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 22.h),
                          child: _buildStockBadge(data.unit ?? ''),
                        ),
                      ),
                    ],
                  ),

                  // Web-style Total Price highlight when quantity > 1
                  if (cartController.numOfItems.value > 1 &&
                      _unitNumericPrice > 0) ...[
                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 11.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4F1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "Total Price".tr,
                            size: 14.sp,
                            weight: FontWeight.w500,
                            color: AppColor.textColor1,
                          ),
                          CustomTextWithCurrency(
                            text: formatPriceWithCurrency(
                              _unitNumericPrice *
                                  cartController.numOfItems.value,
                            ),
                            size: 16.sp,
                            weight: FontWeight.w700,
                            color: AppColor.primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 22.h),

                  // Details / Videos / Reviews / Shipping & Return Tabs
                  CustomTabBar(
                    allProductModel: widget.allProductModel,
                    categoryWiseProduct: widget.categoryWiseProduct,
                    favoriteItem: widget.favoriteItem,
                    productModel: widget.productModel,
                    relatedProduct: widget.relatedProduct,
                    sectionModel: widget.sectionModel,
                    slug: data.slug,
                  ),

                  SizedBox(height: 24.h),

                  // Related Products
                  if (productDetailsController
                      .relatedProductList
                      .isNotEmpty) ...[
                    CustomText(
                      text: "RELATED_PRODUCTS".tr,
                      size: 20.sp,
                      weight: FontWeight.w700,
                    ),
                    SizedBox(height: 14.h),
                    StaggeredGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14.h,
                      crossAxisSpacing: 14.w,
                      children: [
                        for (
                          int i = 0;
                          i <
                              productDetailsController
                                  .relatedProductList
                                  .length;
                          i++
                        )
                          _buildRelatedCard(
                            productDetailsController.relatedProductList[i],
                          ),
                      ],
                    ),
                  ],

                  SizedBox(height: 24.h),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStockBadge(String unit) {
    if (productDetailsController.isHydrating.value && _effectiveStock < 0) {
      return Row(
        children: [
          SizedBox(
            width: 14.r,
            height: 14.r,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColor.primaryColor,
            ),
          ),
          SizedBox(width: 8.w),
          TextWidget(
            text: "Checking stock...".tr,
            color: AppColor.textColor1,
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
          ),
        ],
      );
    }

    if (_hasVariations &&
        productDetailsController.variationProductId.value.isEmpty) {
      return Row(
        children: [
          Container(
            width: 8.r,
            height: 8.r,
            decoration: const BoxDecoration(
              color: Colors.amber,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: TextWidget(
              text: "Select options".tr,
              color: AppColor.textColor1,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    final stock = _effectiveStock;
    if (stock > 0) {
      return Row(
        children: [
          Container(
            width: 8.r,
            height: 8.r,
            decoration: const BoxDecoration(
              color: AppColor.success,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: TextWidget(
              text: "${'Available:'.tr} ($stock) ${unit.toLowerCase()}".trim(),
              color: AppColor.textColor,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Container(
          width: 8.r,
          height: 8.r,
          decoration: const BoxDecoration(
            color: AppColor.redColor,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6.w),
        TextWidget(
          text: "Stock Out".tr,
          color: AppColor.redColor,
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget _buildStickyBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFEFF0F6))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Add to Cart (Always active & clickable — prompts login if guest)
            Expanded(
              child: InkWell(
                onTap: () => _handleAddOrBuy(buyNow: false),
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  height: 46.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: AppColor.primaryColor,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        SvgIcon.bag,
                        height: 18.r,
                        width: 18.r,
                        colorFilter: const ColorFilter.mode(
                          AppColor.primaryColor,
                          BlendMode.srcIn,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: CustomText(
                          text: "ADD_TO_CART".tr,
                          size: 14.sp,
                          weight: FontWeight.w700,
                          color: AppColor.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            // Buy Now (Always active & clickable — prompts login if guest)
            Expanded(
              child: InkWell(
                onTap: () => _handleAddOrBuy(buyNow: true),
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  height: 46.h,
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                        size: 18.r,
                      ),
                      SizedBox(width: 5.w),
                      Flexible(
                        child: CustomText(
                          text: "BUY_NOW".tr,
                          size: 14.sp,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedCard(RelatedProduct item) {
    final loggedIn =
        box.read('isLogedIn') != false && box.read('isLogedIn') != null;
    final isFav =
        wishlistController.favList.contains(item.id) || item.wishlist == true;
    return ProductWidget(
      onTap: () {
        productDetailsController.resetProductState();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(relatedProduct: item),
          ),
        );
      },
      favTap: () async {
        if (!loggedIn) {
          Get.to(() => const SignInScreen());
          return;
        }
        if (item.id == null) return;
        if (isFav) {
          wishlistController.favList.remove(item.id);
          await wishlistController.toggleFavoriteFalse(item.id!);
          wishlistController.showFavorite(item.id!);
        } else {
          if (!wishlistController.favList.contains(item.id)) {
            wishlistController.favList.add(item.id!);
          }
          await wishlistController.toggleFavoriteTrue(item.id!);
          wishlistController.showFavorite(item.id!);
        }
        productDetailsController.relatedProductList.refresh();
      },
      wishlist: isFav,
      productImage: item.cover,
      title: item.name,
      rating: item.ratingStar?.toString(),
      currentPrice: item.currencyPrice,
      discountPrice: item.discountedPrice,
      textRating: item.ratingStarCount,
      flashSale: item.flashSale!,
      isOffer: item.isOffer!,
    );
  }
}
