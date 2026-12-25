import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/utils/svg_icon.dart';
import 'package:shopperz/utils/validation_rules.dart';
import 'package:shopperz/widgets/appbar3.dart';
import 'package:shopperz/widgets/loader/loader.dart';

import '../../../../config/theme/app_color.dart';
import '../../../../widgets/custom_form_field.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/form_field_title.dart';
import '../../../../widgets/primary_button.dart';
import '../../../../widgets/textwidget.dart';
import '../controller/swap_title_controller.dart';
import '../widgets/swap_field_title.dart';
import '../widgets/swap_form_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final authController = Get.put(AuthController());
  final swapController = Get.put(SwapTitleController());

  final formkey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    authController.nameController.clear();
    authController.emailController.clear();
    authController.passController.clear();
    authController.phoneController.clear();
    authController.getSetting();
    authController.getCountryCode();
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
                            text: "Sign Up".tr,
                            color: AppColor.primaryColor,
                            weight: FontWeight.w700,
                            size: 24.sp,
                          ),
                          SizedBox(height: 6.h),
                          CustomText(
                            text: "Let's create your account".tr,
                            color: AppColor.textColor1,
                            size: 14.sp,
                            weight: FontWeight.w500,
                          ),
                          SizedBox(height: 26.h),
                          Form(
                            key: formkey,
                            child: Column(
                              children: [
                                FormFieldTitle(title: "Name".tr),
                                SizedBox(height: 6.h),
                                CustomFormField(
                                  controller: authController.nameController,
                                  hintText: "Full Name".tr,
                                  validator: (name) =>
                                      ValidationRules().name(name),
                                ),
                                SizedBox(height: 18.h),
                                const SwapFieldTitle(),
                                SizedBox(height: 6.h),
                                SwapFormField(
                                  emailController:
                                      authController.emailController,
                                  emailValidator: (email) =>
                                      ValidationRules().email(email),
                                  phoneController:
                                      authController.phoneController,
                                  prefix: Padding(
                                    padding: EdgeInsets.only(left: 10.w),
                                    child: _buildCountryCodePicker(),
                                  ),
                                  phoneValidator: (phone) =>
                                      ValidationRules().phone(phone),
                                ),
                                SizedBox(height: 18.h),
                                FormFieldTitle(title: "Password".tr),
                                SizedBox(height: 6.h),
                                CustomFormField(
                                  controller: authController.passController,
                                  obsecure: true,
                                  hintText: "Create a password".tr,
                                  validator: (password) =>
                                      ValidationRules().password(password),
                                ),
                                SizedBox(height: 24.h),
                                PrimaryButton(
                                  text: "Sign Up".tr,
                                  onTap: () {
                                    if (formkey.currentState!.validate()) {
                                      final code =
                                          authController.countryCode.isNotEmpty
                                          ? authController.countryCode
                                          : '+880';
                                      swapController.isShowEmailField.value
                                          ? authController
                                                .registrationValidationWithEmail(
                                                  name: authController
                                                      .nameController
                                                      .text
                                                      .trim(),
                                                  email: authController
                                                      .emailController
                                                      .text
                                                      .trim(),
                                                  password: authController
                                                      .passController
                                                      .text,
                                                )
                                          : authController
                                                .registrationValidationWithPhone(
                                                  name: authController
                                                      .nameController
                                                      .text
                                                      .trim(),
                                                  phone: authController
                                                      .phoneController
                                                      .text
                                                      .trim(),
                                                  countryCode: code,
                                                  password: authController
                                                      .passController
                                                      .text,
                                                );
                                    }
                                  },
                                ),
                                SizedBox(height: 20.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CustomText(
                                      text: "Already have an account?".tr,
                                      color: const Color(0xFF6E7191),
                                      size: 15.sp,
                                      weight: FontWeight.w500,
                                    ),
                                    SizedBox(width: 5.w),
                                    GestureDetector(
                                      onTap: () {
                                        Get.off(() => const SignInScreen());
                                      },
                                      child: CustomText(
                                        text: "SIGN_IN".tr,
                                        size: 15.sp,
                                        color: AppColor.primaryColor,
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
                                          text: "SIGNUP_WITH_GOOGLE".tr,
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

  Widget _buildCountryCodePicker() {
    final codes = authController.countryCodeModel?.data ?? [];
    final currentCode = authController.countryCode.isNotEmpty
        ? authController.countryCode
        : '+880';

    return PopupMenuButton<String>(
      constraints: BoxConstraints(maxHeight: 300.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10.r)),
      ),
      position: PopupMenuPosition.under,
      onSelected: (selected) {
        setState(() {
          authController.countryCode = selected;
        });
      },
      itemBuilder: (ctx) {
        if (codes.isEmpty) {
          return [
            PopupMenuItem<String>(
              value: '+880',
              height: 36.h,
              child: Text(
                '+880 (BD)',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  color: AppColor.textColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ];
        }
        return List.generate(codes.length, (index) {
          final cc = codes[index].callingCode?.toString() ?? '+880';
          return PopupMenuItem<String>(
            value: cc,
            height: 34.h,
            child: Text(
              cc,
              style: TextStyle(
                fontFamily: 'Urbanist',
                color: AppColor.textColor,
                fontWeight: FontWeight.w500,
                fontSize: 15.sp,
              ),
            ),
          );
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            currentCode,
            style: TextStyle(
              fontFamily: 'Urbanist',
              color: AppColor.textColor,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 4.w),
          SvgPicture.asset(SvgIcon.down),
        ],
      ),
    );
  }
}
