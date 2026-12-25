import 'dart:convert';
import 'dart:core';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' hide Response;
import 'package:dio/dio.dart' as dio_pkg show Response;
import 'package:get/get.dart';
import 'package:shopperz/app/modules/cart/model/product_model.dart';
import 'package:shopperz/app/modules/category/controller/category_wise_product_controller.dart';
import 'package:shopperz/app/modules/category/model/category_tree.dart';
import 'package:shopperz/app/modules/category/model/category_wise_product.dart';
import 'package:shopperz/app/modules/coupon/model/apply_coupon.dart';
import 'package:shopperz/app/modules/home/model/brand_model.dart';
import 'package:shopperz/app/modules/home/model/category_model.dart';
import 'package:shopperz/app/modules/home/model/product_section.dart';
import 'package:shopperz/app/modules/home/model/promotion_model.dart';
import 'package:shopperz/app/modules/language/model/language_model.dart';
import 'package:shopperz/app/modules/promotion/model/promotion_wise_product.dart';
import 'package:shopperz/app/modules/shipping/model/area_shipping.dart';
import 'package:shopperz/app/modules/payment/model/paymet_method.dart';
import 'package:shopperz/app/modules/product_details/model/children_variation.dart';
import 'package:shopperz/app/modules/product_details/model/initial_variation.dart';
import 'package:shopperz/app/modules/product_details/model/related_product.dart';
import 'package:shopperz/app/modules/search/model/all_product.dart';
import 'package:shopperz/app/modules/shipping/model/coupon.dart';
import 'package:shopperz/app/modules/shipping/model/outlet_model.dart';
import 'package:shopperz/app/modules/shipping/model/show_address.dart';
import 'package:shopperz/data/model/body/social_login_model.dart';
import 'package:shopperz/data/model/country_code_model.dart';
import 'package:shopperz/data/model/setting_model.dart';
import 'package:shopperz/data/server/app_server.dart';
import 'package:shopperz/utils/api_list.dart';

import '../../app/modules/home/model/slider_model.dart';
import '../../main.dart';

class RemoteServices {
  static Future<BaseOptions> getBasseOptions() async {
    BaseOptions options = BaseOptions(
      followRedirects: false,
      validateStatus: (status) {
        return status! < 500;
      },
      headers: AppServer.getAuthHeaders(),
    );

    return options;
  }

  static Future<BaseOptions> getBasseOptionsWithToken() async {
    BaseOptions options = BaseOptions(
      followRedirects: false,
      validateStatus: (status) {
        return status! < 500;
      },
      headers: AppServer.getHttpHeadersWithToken(),
    );

    return options;
  }

  AppServer server = AppServer();

  static Future<SettingModel> getSetting() async {
    final response = await AppServer().getRequest(
      endPoint: ApiList.setting.toString(),
      headers: AppServer.getAuthHeaders(),
    );
    if (response is dio_pkg.Response && response.statusCode == 200) {
      return SettingModel.fromJson(response.data);
    }
    throw Exception('Failed to load settings');
  }

  static Future<CountryCodeModel> getCountryCode() async {
    final response = await AppServer().getRequest(
      endPoint: ApiList.countryCode.toString(),
      headers: AppServer.getAuthHeaders(),
    );
    if (response is dio_pkg.Response && response.statusCode == 200) {
      return CountryCodeModel.fromJson(response.data);
    }
    throw Exception('Failed to load country codes');
  }

  Future<Either<String, SliderModel>> fetchSlider() async {
    final response = await server.getRequest(
      endPoint: ApiList.slider,
      headers: AppServer.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(SliderModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, SocialLoginModel>> getSocialLoginInfo() async {
    try {
      final response = await server.getRequest(
        endPoint: ApiList.socialLoginInfo,
        headers: AppServer.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return Right(SocialLoginModel.fromJson(data));
      } else {
        return const Left("Something went wrong.");
      }
    } catch (e) {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, CategoryModel>> fetchCategory() async {
    final response = await server.getRequest(
      endPoint: ApiList.productCategory,
      headers: AppServer.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(CategoryModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, List<CategoryTreeModel>>> fetchCategoryTree() async {
    final response = await server.getRequest(
      endPoint: ApiList.categoryTree,
      headers: AppServer.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = response.data as List<dynamic>;
      return Right(data.map((e) => CategoryTreeModel.fromJson(e)).toList());
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, ProductSectionModel>> fetchProductSection() async {
    final response = await server.getRequest(
      endPoint: '${ApiList.productSection}?order_type=asc&status=5',
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(ProductSectionModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, PromotionModel>> fetchPromotion() async {
    final response = await server.getRequest(
      endPoint: ApiList.promotion,
      headers: AppServer.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(PromotionModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, PromotionModel>> fetchMultiPromotion() async {
    final response = await server.getRequest(
      endPoint: ApiList.multiPromotion,
      headers: AppServer.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(PromotionModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  final categoryWiseProductController = Get.put(
    CategoryWiseProductController(),
  );
  Future<Either<String, CategoryWiseProduct>> fetchCategoryWiseProduct({
    final category,
    String? brands,
    status,
    String? sortBy,
    minPrice,
    maxPrice,
    String? name,
    variations,
    int? page,
  }) async {
    final response = await server.postRequest(
      endPoint: ApiList.categoryWiseProduct,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
      body: {
        "category": category,
        "brand": brands,
        "status": 5,
        "sort_by": sortBy ?? "",
        "min_price": minPrice,
        "max_price": maxPrice,
        "name": name,
        "variation": variations,
        "page": page,
      },
    );

    if (response.statusCode == 200) {
      final data = response.data;
      categoryWiseProductController.variationsMap = data["data"]["variations"];
      return Right(CategoryWiseProduct.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, ProductModel>> fetchProductDetails({
    required String slug,
    required int reviewLimit,
  }) async {
    final response = await server.getRequest(
      endPoint:
          '${ApiList.productDetails}$slug?slug=$slug&review_limit=$reviewLimit',
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(ProductModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, RelatedProductModel>> fetchRelatedProducts({
    required String slug,
  }) async {
    final response = await server.getRequest(
      endPoint: ApiList.relatedProducts + slug,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(RelatedProductModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, InitialVariationModel>> fetchInitialVariation({
    required String productId,
  }) async {
    final response = await server.getRequest(
      endPoint: ApiList.initialVariation + productId,
      headers: AppServer.getAuthHeaders(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(InitialVariationModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, ChildrenVariationModel>> fetchChildrenVariation({
    required String initialVariationId,
  }) async {
    final response = await server.getRequest(
      endPoint: ApiList.childrenVariation + initialVariationId,
      headers: AppServer.getAuthHeaders(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(ChildrenVariationModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  submitAddress({
    required String fullName,
    String? email,
    required String countryCode,
    required String phone,
    required String streetAddress,
    required String country,
    String? state,
    String? city,
    String? district,
    String? thana,
    String? zip,
  }) async {
    final response = await server.postRequest(
      endPoint: ApiList.address,
      headers: AppServer.getHttpHeadersWithToken(),
      body: {
        "full_name": fullName,
        "email": email ?? "",
        "country_code": countryCode.isNotEmpty ? countryCode : "+880",
        "phone": phone,
        "country": country.isNotEmpty ? country : "Bangladesh",
        "address": streetAddress,
        "state": state ?? district ?? "",
        "city": city ?? thana ?? "",
        "district": district ?? state ?? "",
        "thana": thana ?? city ?? "",
        "zip_code": zip ?? "",
        "latitude": "",
        "longitude": "",
      },
    );

    return response;
  }

  Future<Either<String, ShowAddressModel>> fetchAddress() async {
    final response = await server.getRequest(
      endPoint: ApiList.showAddress,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(ShowAddressModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, OutletModel>> fetchOutlets() async {
    final response = await server.getRequest(
      endPoint: ApiList.outlet,
      headers: AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(OutletModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, LanguageModel>> fetchLanguage() async {
    final response = await server.postRequest(endPoint: ApiList.language);
    if (response.statusCode == 200) {
      final data = response.data;

      return Right(LanguageModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, CouponModel>> fetchCoupon() async {
    final response = await server.getRequest(
      endPoint: ApiList.coupon,
      headers: AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;

      return Right(CouponModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, ApplyCoupon>> submitCoupon({
    required String code,
    required String total,
  }) async {
    final response = await server.httpPost(
      endPoint: ApiList.applyCoupon,
      body: {"code": code, "total": total},
    );

    if (response.statusCode == 200) {
      box.write("applyCoupon", true);
      final data = jsonDecode(response.body);
      return Right(ApplyCoupon.fromJson(data));
    } else {
      box.write("applyCoupon", false);
      return Left(jsonDecode(response.body)["message"]);
    }
  }

  Future<Either<String, AllProducts>> fetchAllProduct() async {
    final response = await server.getRequest(
      endPoint: ApiList.allProducts,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(AllProducts.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, CategoryWiseProduct>> searchProduct({
    required String name,
  }) async {
    final response = await server.postRequest(
      endPoint: ApiList.categoryWiseProduct,
      body: {'name': name, 'brand': []},
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );

    print("search product - ${response.data}");
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(CategoryWiseProduct.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, BrandModel>> fetchBrands() async {
    final response = await server.getRequest(
      endPoint: ApiList.brands,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(BrandModel.fromJson(data));
    } else {
      return const Left("Something went wrong.");
    }
  }

  Future<Either<String, ProductModel>> fetchCartProduct(String slug) async {
    final response = await server.getRequest(
      endPoint: "${ApiList.showCartProduct}/$slug",
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );

    if (response.statusCode == 200) {
      final data = response.data;
      return Right(ProductModel.fromJson(data));
    } else {
      return const Left("Something went wrong");
    }
  }

  Future<Either<String, PaymentMethodModel>> fetchPaymentMethods() async {
    final response = await server.getRequest(
      endPoint: ApiList.paymentGateway,
      headers: AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(PaymentMethodModel.fromJson(data));
    } else {
      return const Left("Something went wrong");
    }
  }

  Future<Either<String, PromotionWiseProductModel>> fetchPromotionWiseProduct({
    required String promotionSlug,
    required int paginate,
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await AppServer().getRequestNoToken(
        endPoint: ApiList.promotionWiseProduct(
          slug: promotionSlug,
          page: page,
          paginate: paginate,
          perPage: perPage,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        return Right(PromotionWiseProductModel.fromJson(data));
      } else {
        return Left(response.data);
      }
    } catch (e) {
      return Left(e.toString());
    }
  }

  Future<Either<String, AreaShippingModel>> fetchShippingArea() async {
    final response = await server.getRequest(
      endPoint: ApiList.areaWiseShipping,
      headers: box.read('isLogedIn') == false
          ? AppServer.getAuthHeaders()
          : AppServer.getHttpHeadersWithToken(),
    );
    if (response.statusCode == 200) {
      final data = response.data;
      return Right(AreaShippingModel.fromJson(data));
    } else {
      return const Left("Something went wrong");
    }
  }

  confirmOrder({
    required double subTotal,
    required double shippingCharge,
    required double tax,
    required double total,
    required int shippingId,
    required int billingId,
    required int outletId,
    required int couponId,
    required int orderType,
    required int source,
    required int paymentMethod,
    required String products,
    required double discount,
    String? manualMethodName,
    String? manualAccountNumber,
    String? manualTrxId,
  }) async {
    var dio = Dio(await getBasseOptionsWithToken());

    final payload = <String, dynamic>{
      "subtotal": subTotal,
      "shipping_charge": shippingCharge,
      "tax": tax,
      "total": total,
      "discount": discount,
      "shipping_id": shippingId,
      "billing_id": billingId,
      "outlet_id": outletId,
      "coupon_id": couponId,
      "order_type": orderType,
      "source": source,
      "payment_method": paymentMethod,
      "products": products,
    };

    if (manualTrxId != null && manualTrxId.trim().isNotEmpty) {
      payload["manual_method_name"] = manualMethodName ?? "Manual Payment";
      payload["manual_account_number"] = manualAccountNumber ?? "";
      payload["manual_trx_id"] = manualTrxId.trim();
    }

    final response = await dio.post(
      ApiList.confirmOrder,
      data: payload,
    );

    return response;
  }
}
