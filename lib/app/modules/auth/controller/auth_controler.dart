import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shopperz/app/modules/auth/controller/otp_controller.dart';
import 'package:shopperz/app/modules/auth/views/forget_otp_screen.dart';
import 'package:shopperz/app/modules/auth/views/otp_screen.dart';
import 'package:shopperz/app/modules/auth/views/reset_password.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/navbar/controller/navbar_controller.dart';
import 'package:shopperz/app/modules/navbar/views/navbar_view.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/app/modules/wishlist/controller/wishlist_controller.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:shopperz/data/model/body/social_login_model.dart';
import 'package:shopperz/data/model/country_code_model.dart';
import 'package:shopperz/data/model/setting_model.dart';
import 'package:shopperz/data/remote_services/remote_services.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/api_list.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import '../../../../data/server/app_server.dart';

class AuthController extends GetxController {
  final isLoading = false.obs;

  CountryCodeModel? countryCodeModel;
  Rx<SocialLoginModel> socialLoginModel = SocialLoginModel().obs;
  SettingModel? settingModel;
  RxList<CountryCodeModel> countryCodeMap = <CountryCodeModel>[].obs;
  RxList<SettingModel> settingMap = <SettingModel>[].obs;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final phoneController = TextEditingController();

  String countryCode = '+880';
  String emailVerification = '10';
  String phoneVerification = '10';
  String cashOnDelivery = '5';
  String onlinePayment = '5';
  String shippingMethod = '5';

  AppServer server = AppServer();

  GoogleSignIn googleSignIn = GoogleSignIn();
  late GoogleSignInAccount _userObj;

  static Future<BaseOptions> getBasseOptionsWithToken() async {
    BaseOptions options = BaseOptions(
      followRedirects: false,
      validateStatus: (status) {
        return status != null && status < 500;
      },
      headers: AppServer.getHttpHeadersWithToken(),
    );

    return options;
  }

  /// Safely extracts a human-readable error message from any Laravel JSON error response.
  String _extractErrorMessage(String rawBody, {String fallback = 'Something went wrong'}) {
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is Map && errors.isNotEmpty) {
          for (final key in ['validation', 'email', 'phone', 'email_or_phone', 'password', 'message']) {
            final val = errors[key];
            if (val is List && val.isNotEmpty) {
              return val.first.toString();
            } else if (val != null && val.toString().isNotEmpty && val.toString() != 'null') {
              return val.toString();
            }
          }
          final firstVal = errors.values.first;
          if (firstVal is List && firstVal.isNotEmpty) {
            return firstVal.first.toString();
          }
          if (firstVal != null) {
            return firstVal.toString();
          }
        }
        final msg = decoded['message'];
        if (msg is List && msg.isNotEmpty) return msg.first.toString();
        if (msg != null && msg.toString().isNotEmpty && msg.toString() != 'null') {
          return msg.toString();
        }
      }
    } catch (_) {}
    return fallback;
  }

  void _syncSessionAfterLogin() {
    AppServer.clearCache();
    getSetting();
    if (Get.isRegistered<ProfileController>()) {
      final pc = Get.find<ProfileController>();
      pc.getProfile();
      pc.getAddress();
      pc.getTotalOrdersCount();
      pc.getTotalCompleteOrdersCount();
      pc.getTotalReturnOrdersCount();
      pc.getTotalWalletBalance();
    }
    if (Get.isRegistered<WishlistController>()) {
      Get.find<WishlistController>().fetchFavorite();
    }
  }

  @override
  void onInit() {
    if (box.read('isLogedIn') == null) {
      box.write('isLogedIn', false);
    } else if (box.read('isLogedIn') == true) {
      getRefreshToken();
    }
    getCountryCode();
    socialLoginInformation();
    getSetting();
    super.onInit();
  }

  getSetting() async {
    try {
      final fetched = await RemoteServices.getSetting();
      if (fetched == null) return;
      settingModel = fetched;
      settingMap.assignAll([fetched]);

      final code = settingModel?.data?.companyCallingCode?.toString();
      if (code != null && code.isNotEmpty && code != 'null') {
        countryCode = code;
      }
      emailVerification =
          settingModel?.data?.siteEmailVerification?.toString() ?? '10';
      phoneVerification =
          settingModel?.data?.sitePhoneVerification?.toString() ?? '10';
      cashOnDelivery =
          settingModel?.data?.siteCashOnDelivery?.toString() ?? '5';
      onlinePayment =
          settingModel?.data?.siteOnlinePaymentGateway?.toString() ?? '5';
      shippingMethod =
          settingModel?.data?.shippingSetupMethod?.toString() ?? '5';
      refresh();
    } catch (e) {
      debugPrint('getSetting error: $e');
    }
  }

  void socialLoginInformation() async {
    final response = await RemoteServices().getSocialLoginInfo();

    response.fold(
      (l) {
        debugPrint('socialLoginInformation error: $l');
      },
      (r) {
        socialLoginModel.value = r;
      },
    );
  }

  setCurrencySymbol({
    required String currencySymbol,
    required int currencyPosition,
  }) {}

  getCountryCode() async {
    try {
      final fetched = await RemoteServices.getCountryCode();
      if (fetched == null) return;
      countryCodeModel = fetched;
      countryCodeMap.assignAll([fetched]);
      refresh();
    } catch (e) {
      debugPrint('getCountryCode error: $e');
    }
  }

  /// Unified Web-style login using either Email OR Phone Number.
  Future<void> signInWithIdentifier({
    required String identifier,
    required String password,
    String? customCountryCode,
  }) async {
    final clean = identifier.trim();
    if (clean.contains('@')) {
      await signInWithEmail(email: clean, password: password);
    } else {
      await signInWithPhone(
        phone: clean,
        countryCode: (customCountryCode != null && customCountryCode.isNotEmpty)
            ? customCountryCode
            : (countryCode.isNotEmpty ? countryCode : '+880'),
        password: password,
      );
    }
  }

  /// Unified Web-style forgot password using either Email OR Phone Number.
  Future<void> forgotPasswordWithIdentifier({
    required String identifier,
    String? customCountryCode,
  }) async {
    final clean = identifier.trim();
    if (clean.contains('@')) {
      await forgotPasswordWithEmail(email: clean);
    } else {
      await forgotPasswordWithPhone(
        phone: clean,
        country_code: (customCountryCode != null && customCountryCode.isNotEmpty)
            ? customCountryCode
            : (countryCode.isNotEmpty ? countryCode : '+880'),
      );
    }
  }

  resetPasswordWithEmail({
    required String email,
    required String newPassword,
    required String confirmPassword,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.resetForgotPassword,
        body: {
          "email": email,
          "password": newPassword,
          "password_confirmation": confirmPassword,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        isLoading(false);
        final decoded = jsonDecode(response.body);
        final token = decoded["token"];
        if (token != null) {
          box.write('justToken', token);
          box.write("token", 'Bearer $token');
          box.write("isLogedIn", true);
          _syncSessionAfterLogin();
        }
        customSnackbar(
          "SUCCESS".tr,
          (decoded["message"] ?? "Password reset successfully").toString().tr,
          AppColor.success,
        );
        Future.delayed(const Duration(milliseconds: 10), () {
          update();
        });
        Get.offAll(() => const NavBarView());
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  resetPasswordWithPhone({
    required String phone,
    required String countryCode,
    required String newPassword,
    required String confirmPassword,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.resetForgotPassword,
        body: {
          "phone": phone,
          'country_code': countryCode,
          "password": newPassword,
          "password_confirmation": confirmPassword,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        isLoading(false);
        final decoded = jsonDecode(response.body);
        final token = decoded["token"];
        if (token != null) {
          box.write('justToken', token);
          box.write("token", 'Bearer $token');
          box.write("isLogedIn", true);
          _syncSessionAfterLogin();
        }
        customSnackbar(
          "SUCCESS".tr,
          (decoded["message"] ?? "Password reset successfully").toString().tr,
          AppColor.success,
        );
        Future.delayed(const Duration(milliseconds: 10), () {
          update();
        });
        Get.offAll(() => const NavBarView());
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  forgotPasswordWithEmail({required String email}) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.forgotPassword,
        body: {"email": email},
      );

      if (response.statusCode == 200) {
        isLoading(false);
        customSnackbar(
          "SUCCESS".tr,
          jsonDecode(response.body)["message"].toString().tr,
          AppColor.success,
        );
        if (emailVerification == '5') {
          Get.to(() => ForgetOTPScreen(emailOrPhone: email));
        } else {
          Get.to(() => ResetPasswordScreen(emailOrPhone: email));
        }
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  forgotPasswordWithPhone({
    required String phone,
    required String country_code,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.forgotPassword,
        body: {"phone": phone, 'country_code': country_code},
      );

      if (response.statusCode == 200) {
        isLoading(false);
        customSnackbar(
          "SUCCESS".tr,
          jsonDecode(response.body)["message"].toString().tr,
          AppColor.success,
        );

        if (phoneVerification == '5') {
          Get.to(
            () => ForgetOTPScreen(
              emailOrPhone: phone,
              countryCode: country_code,
            ),
          );
        } else {
          Get.to(
            () => ResetPasswordScreen(
              emailOrPhone: phone,
              countryCode: country_code,
            ),
          );
        }
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  registrationValidationWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.registrationValidation.toString(),
        body: {"name": name, "email": email, "password": password},
      );

      if (response.statusCode == 200) {
        isLoading(false);

        if (emailVerification == '5') {
          OTPController otpController = Get.put(OTPController());

          otpController.sendOTPWithEmail(email: email);
          Get.to(() => OTPScreen(emailOrPhone: email));
        } else {
          await registrationWithEmail(
            name: name,
            email: email,
            password: password,
          );
        }
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  registrationWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.register,
        body: {"name": name, "email": email, "password": password},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        nameController.clear();
        emailController.clear();
        passController.clear();
        phoneController.clear();
        await signInWithEmail(
          email: email,
          password: password,
          successMessage: "Account created & signed in successfully!",
        );
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  registrationValidationWithPhone({
    required String name,
    required String phone,
    required String countryCode,
    required String password,
  }) async {
    isLoading(true);
    try {
      if (settingModel == null) {
        await getSetting();
      }
      final response = await AppServer().httpPost(
        endPoint: ApiList.registrationValidation.toString(),
        body: {
          "name": name,
          "phone": phone,
          "country_code": countryCode,
          "password": password,
        },
      );

      if (response.statusCode == 200) {
        isLoading(false);
        if (phoneVerification == '5') {
          OTPController otpController = Get.put(OTPController());

          otpController.sendOTPWithPhone(
            phone: phone,
            country_code: countryCode,
          );
          Get.to(
            () => OTPScreen(emailOrPhone: phone, countryCode: countryCode),
          );
        } else {
          await registrationWithPhone(
            name: name,
            phone: phone,
            countryCode: countryCode,
            password: password,
          );
        }
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  registrationWithPhone({
    required String name,
    required String phone,
    required String countryCode,
    required String password,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.register,
        body: {
          "name": name,
          "phone": phone,
          "country_code": countryCode,
          "password": password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        nameController.clear();
        emailController.clear();
        passController.clear();
        phoneController.clear();
        await signInWithPhone(
          phone: phone,
          countryCode: countryCode,
          password: password,
          successMessage: "Account created & signed in successfully!",
        );
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  signInWithEmail({
    required String email,
    required String password,
    String? successMessage,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.login,
        body: {"email": email, "password": password},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        isLoading(false);
        final decoded = jsonDecode(response.body);
        final token = decoded["token"];
        box.write('justToken', token);
        box.write("token", 'Bearer $token');
        box.write("isLogedIn", true);
        _syncSessionAfterLogin();
        customSnackbar(
          "SUCCESS".tr,
          (successMessage ?? decoded["message"] ?? "Login Successfully.")
              .toString()
              .tr,
          AppColor.success,
        );
        Future.delayed(const Duration(milliseconds: 10), () {
          update();
        });
        final navController = Get.put(NavbarController());
        navController.selectPage(0);
        Get.offAll(() => const NavBarView());
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body, fallback: 'Invalid credentials').tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  signInWithPhone({
    required String phone,
    required String countryCode,
    required String password,
    String? successMessage,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.login,
        body: {
          "phone": phone,
          "country_code": countryCode,
          "password": password,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        isLoading(false);
        final decoded = jsonDecode(response.body);
        final token = decoded["token"];
        box.write('justToken', token);
        box.write("token", 'Bearer $token');
        box.write("isLogedIn", true);
        _syncSessionAfterLogin();
        customSnackbar(
          "SUCCESS".tr,
          (successMessage ?? decoded["message"] ?? "Login Successfully.")
              .toString()
              .tr,
          AppColor.success,
        );
        Future.delayed(const Duration(milliseconds: 10), () {
          update();
        });
        final navController = Get.put(NavbarController());
        navController.selectPage(0);
        Get.offAll(() => const NavBarView());
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body, fallback: 'Invalid credentials').tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  logout() async {
    isLoading(true);
    try {
      var dio = Dio(await getBasseOptionsWithToken());
      String url = ApiList.logout.toString();
      await dio.post(
        url,
        options: Options(
          headers: AppServer.getHttpHeadersWithToken(),
        ),
      );
    } catch (e) {
      debugPrint('logout api error: $e');
    } finally {
      try {
        await googleSignIn.signOut();
      } catch (_) {}
      isLoading(false);
      box.write('isLogedIn', false);
      box.remove('token');
      box.remove('justToken');
      AppServer.clearCache();
      getSetting();
      customSnackbar(
        "SUCCESS".tr,
        "Logged out successfully".tr,
        AppColor.success,
      );
      Future.delayed(const Duration(milliseconds: 10), () {
        update();
      });
      final navController = Get.put(NavbarController());
      navController.selectPage(0);
      Get.offAll(() => const NavBarView());
    }
  }

  Future getRefreshToken() async {
    try {
      final rawToken = box.read('justToken');
      if (rawToken == null || rawToken.toString().isEmpty) return;
      server
          .getRequestWithoutToken(
            endPoint: ApiList.refreshToken! + rawToken.toString(),
          )
          .then((response) {
            if (response != null && response.statusCode == 201) {
              final jsonResponse = json.decode(response.body);
              final newTok = jsonResponse["token"];
              if (newTok != null) {
                box.write('justToken', newTok);
                box.write('token', 'Bearer $newTok');
                update();
              }
            } else if (response != null &&
                (response.statusCode == 401 || response.statusCode == 403)) {
              box.write('isLogedIn', false);
              box.remove('token');
              box.remove('justToken');
              update();
            }
          });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future postDeviceToken(token) async {
    isLoading(true);
    update();
    Map body = {'token': token};
    String jsonBody = json.encode(body);
    try {
      server.postRequestWithToken(endPoint: ApiList.token, body: jsonBody).then(
        (response) {
          isLoading(false);
          update();
        },
      );
    } catch (e) {
      debugPrint(e.toString());
      isLoading(false);
      update();
    }
    isLoading(false);
    update();
  }

  socialLogin({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading(true);
    try {
      final response = await AppServer().httpPost(
        endPoint: ApiList.register,
        body: {"name": name, "email": email, "password": password},
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 422) {
        await signInWithEmail(email: email, password: password);
      } else {
        isLoading(false);
        customSnackbar(
          "ERROR".tr,
          _extractErrorMessage(response.body).tr,
          AppColor.error,
        );
      }
    } catch (e) {
      isLoading(false);
      customSnackbar("ERROR".tr, e.toString(), AppColor.error);
    }
  }

  loginWithGoogle() async {
    isLoading(true);
    try {
      final account = await googleSignIn.signIn();
      if (account == null) {
        isLoading(false);
        return;
      }
      _userObj = account;
      final displayName = (_userObj.displayName ?? '').trim().isNotEmpty
          ? _userObj.displayName!.trim()
          : _userObj.email.split('@').first;
      await socialLogin(
        email: _userObj.email,
        name: displayName,
        password: _userObj.email,
      );
    } catch (e) {
      isLoading(false);
      debugPrint('Google Sign-In error: $e');
      customSnackbar(
        "ERROR".tr,
        "Google Sign-In could not complete. Please check Firebase SHA-1 setup or try again."
            .tr,
        AppColor.error,
      );
    }
  }
}
