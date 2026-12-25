import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/widgets/appbar3.dart';
import 'package:shopperz/widgets/custom_form_field.dart';
import 'package:shopperz/widgets/form_field_title.dart';
import 'package:shopperz/widgets/loader/loader.dart';

import '../../../../config/theme/app_color.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/primary_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final authController = Get.put(AuthController());
  final TextEditingController identifierController = TextEditingController();
  final formkey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    authController.getSetting();
    authController.getCountryCode();
  }

  @override
  void dispose() {
    identifierController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) {
      return 'Email or Phone Number is required'.tr;
    }
    if (v.contains('@')) {
      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
      if (!emailRegex.hasMatch(v)) {
        return 'Enter a valid email address'.tr;
      }
      return null;
    }
    final digits = v.replaceAll(RegExp(r'\D+'), '');
    if (digits.length < 7) {
      return 'Enter a valid email or phone number'.tr;
    }
    return null;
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
      child: Obx(
        () => Stack(
          alignment: Alignment.center,
          children: [
            Scaffold(
              appBar: const AppBarWidget3(text: ''),
              backgroundColor: const Color(0xFFF7F7FC),
              body: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 28.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.whiteColor,
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Form(
                        key: formkey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              AppImages.logo,
                              height: 54.h,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(height: 18.h),
                            CustomText(
                              text: "Forgot Password".tr,
                              color: AppColor.primaryColor,
                              size: 24.sp,
                              weight: FontWeight.w700,
                            ),
                            SizedBox(height: 6.h),
                            CustomText(
                              text: "Enter your email or phone to reset password".tr,
                              color: AppColor.textColor1,
                              size: 13.sp,
                              weight: FontWeight.w400,
                            ),
                            SizedBox(height: 26.h),
                            FormFieldTitle(title: "Email/Phone Number".tr),
                            SizedBox(height: 6.h),
                            CustomFormField(
                              controller: identifierController,
                              keyboardType: TextInputType.emailAddress,
                              hintText: "Email or Phone Number".tr,
                              validator: _validateIdentifier,
                            ),
                            SizedBox(height: 24.h),
                            PrimaryButton(
                              text: "Get OTP".tr,
                              onTap: () {
                                if (formkey.currentState!.validate()) {
                                  authController.forgotPasswordWithIdentifier(
                                    identifier:
                                        identifierController.text.trim(),
                                  );
                                }
                              },
                            ),
                            SizedBox(height: 20.h),
                            GestureDetector(
                              onTap: () {
                                Get.back();
                              },
                              child: CustomText(
                                text: "Back to sign in".tr,
                                color: AppColor.primaryColor,
                                weight: FontWeight.w700,
                                size: 15.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            authController.isLoading.value
                ? const LoaderCircle()
                : const SizedBox(),
          ],
        ),
      ),
    );
  }
}
