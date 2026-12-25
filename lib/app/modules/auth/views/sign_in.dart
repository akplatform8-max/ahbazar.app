import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/widgets/appbar3.dart';

import '../../../../config/theme/app_color.dart';
import '../../../../utils/svg_icon.dart';
import '../../../../utils/validation_rules.dart';
import '../../../../widgets/custom_form_field.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/form_field_title.dart';
import '../../../../widgets/loader/loader.dart';
import '../../../../widgets/primary_button.dart';
import '../../../../widgets/textwidget.dart';
import '../controller/auth_controler.dart';
import 'forgot_password.dart';
import 'sign_up.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final authController = Get.put(AuthController());

  final identifierController = TextEditingController();
  final passController = TextEditingController();

  final formkey = GlobalKey<FormState>();

  bool mark = false;

  @override
  void initState() {
    super.initState();
    authController.getSetting();
    authController.getCountryCode();

    final savedId =
        box.read('identifier') ?? box.read('email') ?? box.read('phone');
    final savedPass = box.read('password');
    if (savedId != null || savedPass != null) {
      mark = true;
      identifierController.text = savedId?.toString() ?? '';
      passController.text = savedPass?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    identifierController.dispose();
    passController.dispose();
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
                            text: "SIGN_IN".tr,
                            color: AppColor.primaryColor,
                            size: 24.sp,
                            weight: FontWeight.w700,
                          ),
                          SizedBox(height: 6.h),
                          CustomText(
                            text: "Sign in to continue shopping".tr,
                            color: AppColor.textColor1,
                            size: 14.sp,
                            weight: FontWeight.w500,
                          ),
                          SizedBox(height: 26.h),
                          Form(
                            key: formkey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FormFieldTitle(
                                  title: "Email/Phone Number".tr,
                                ),
                                SizedBox(height: 6.h),
                                CustomFormField(
                                  controller: identifierController,
                                  keyboardType: TextInputType.emailAddress,
                                  hintText: "Email or Phone Number".tr,
                                  validator: _validateIdentifier,
                                ),
                                SizedBox(height: 18.h),
                                FormFieldTitle(title: "Password".tr),
                                SizedBox(height: 6.h),
                                CustomFormField(
                                  obsecure: true,
                                  controller: passController,
                                  hintText: "Enter your password".tr,
                                  validator: (password) =>
                                      ValidationRules().password(password),
                                ),
                                SizedBox(height: 14.h),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        setState(() {
                                          mark = !mark;
                                        });
                                      },
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            mark
                                                ? SvgIcon.checkdBox
                                                : SvgIcon.checkBox,
                                            height: 18.r,
                                            width: 18.r,
                                            colorFilter: mark
                                                ? const ColorFilter.mode(
                                                    AppColor.primaryColor,
                                                    BlendMode.srcIn,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(width: 8.w),
                                          CustomText(
                                            text: "Remember me".tr,
                                            size: 14.sp,
                                            weight: FontWeight.w500,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(
                                          () => const ForgotPasswordScreen(),
                                        );
                                      },
                                      child: CustomText(
                                        text: "Forgot Password".tr,
                                        color: AppColor.primaryColor,
                                        weight: FontWeight.w600,
                                        size: 14.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 24.h),
                                PrimaryButton(
                                  text: "SIGN_IN".tr,
                                  onTap: () async {
                                    if (formkey.currentState!.validate()) {
                                      final idText =
                                          identifierController.text.trim();
                                      if (mark) {
                                        await box.write('identifier', idText);
                                        await box.write(
                                          'password',
                                          passController.text,
                                        );
                                      } else {
                                        box.remove('identifier');
                                        box.remove('email');
                                        box.remove('phone');
                                        box.remove('password');
                                      }
                                      await authController.signInWithIdentifier(
                                        identifier: idText,
                                        password: passController.text,
                                      );
                                    }
                                  },
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomText(
                                      text: "Don't have an account?".tr,
                                      color: const Color(0xFF6E7191),
                                      size: 15.sp,
                                      weight: FontWeight.w500,
                                    ),
                                    SizedBox(width: 5.w),
                                    GestureDetector(
                                      onTap: () {
                                        Get.to(() => const SignUpScreen());
                                      },
                                      child: CustomText(
                                        text: "Sign Up".tr,
                                        color: AppColor.primaryColor,
                                        size: 15.sp,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 18.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1.h,
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10.w,
                                      ),
                                      child: CustomText(
                                        text: "Or",
                                        color: AppColor.textColor1,
                                        size: 13.sp,
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1.h,
                                        color: const Color(0xFFE5E7EB),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16.h),
                                InkWell(
                                  onTap: () {
                                    authController.loginWithGoogle();
                                  },
                                  borderRadius: BorderRadius.circular(24.r),
                                  child: Container(
                                    height: 46.h,
                                    decoration: BoxDecoration(
                                      color: AppColor.whiteColor,
                                      borderRadius: BorderRadius.circular(24.r),
                                      border: Border.all(
                                        color: const Color(0xFFD1D5DB),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          SvgIcon.google,
                                          height: 20.r,
                                          width: 20.r,
                                        ),
                                        SizedBox(width: 10.w),
                                        TextWidget(
                                          text: "LOGIN_WITH_GOOGLE".tr,
                                          color: AppColor.textColor,
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
