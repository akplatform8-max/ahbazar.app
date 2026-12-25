import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/auth/views/sign_up.dart';
import 'package:shopperz/app/modules/language/controller/language_controller.dart';
import 'package:shopperz/app/modules/language/views/language_change_screen.dart';
import 'package:shopperz/app/modules/order/controller/order_controller.dart';
import 'package:shopperz/app/modules/order/controller/return_controller.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/app/modules/profile/views/pages_screen.dart';
import 'package:shopperz/app/modules/profile/widgets/address_screen.dart';
import 'package:shopperz/app/modules/profile/widgets/change_password.dart';
import 'package:shopperz/app/modules/profile/widgets/delete_account_widget.dart';
import 'package:shopperz/app/modules/profile/widgets/edit_profile.dart';
import 'package:shopperz/app/modules/profile/widgets/menu_widget.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/images.dart';
import 'package:shopperz/utils/svg_icon.dart';
import 'package:shopperz/widgets/devider.dart';
import 'package:shopperz/widgets/loader/loader.dart';
import 'package:shopperz/widgets/primary_button.dart';
import 'package:shopperz/widgets/textwidget.dart';

import '../../../../config/theme/app_color.dart';
import '../../order/views/order_history_screen.dart';
import '../../order/views/order_tracking_screen.dart';
import '../../order/views/return_orders_screen.dart';
import 'my_account_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileController profile = Get.put(ProfileController());
  AuthController auth = Get.put(AuthController());
  OrderController order = Get.put(OrderController());
  LanguageController language = Get.put(LanguageController());
  ReturnController returnController = Get.put(ReturnController());

  bool get _isLoggedIn =>
      box.read('isLogedIn') != false && box.read('isLogedIn') != null;

  @override
  void initState() {
    super.initState();
    if (_isLoggedIn) {
      profile.getProfile();
      profile.getAddress();
      profile.getTotalOrdersCount();
      profile.getTotalCompleteOrdersCount();
      profile.getTotalReturnOrdersCount();
      profile.getTotalWalletBalance();
      returnController.getReturnReason();
    }
    language.getLanguageData();
    profile.getPages();
  }

  openDeleteAccountDialog() {
    Get.dialog(
      Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: AccountDeleteWidget(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx(
        () => Stack(
          alignment: Alignment.center,
          children: [
            Scaffold(
              backgroundColor: AppColor.primaryBackgroundColor,
              appBar: AppBar(
                backgroundColor: AppColor.primaryBackgroundColor,
                elevation: 0,
                toolbarHeight: 52.h,
                leadingWidth: 155.w,
                leading: Padding(
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 8.w,
                    top: 6.h,
                    bottom: 6.h,
                  ),
                  child: Image.asset(
                    AppImages.logo,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ),
              body: RefreshIndicator(
                color: AppColor.primaryColor,
                onRefresh: () async {
                  if (_isLoggedIn) {
                    await Future.wait([
                      Future(() => profile.getProfile()),
                      Future(() => profile.getAddress()),
                      Future(() => profile.getTotalOrdersCount()),
                      Future(() => profile.getTotalCompleteOrdersCount()),
                      Future(() => profile.getTotalReturnOrdersCount()),
                      Future(() => profile.getTotalWalletBalance()),
                      Future(() => returnController.getReturnReason()),
                    ]);
                  }
                  language.getLanguageData();
                  profile.getPages();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 12.h,
                      left: 16.w,
                      right: 16.w,
                    ),
                    child: Column(
                      children: [
                        if (_isLoggedIn)
                          _buildLoggedInHeader()
                        else
                          _buildGuestCard(),
                        SizedBox(height: 24.h),
                        if (_isLoggedIn)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MenuWidget(
                                text: 'MY_ACCOUNT'.tr,
                                icon: SvgIcon.menuProfile,
                                onTap: () {
                                  Get.to(() => const MyAccountScreen());
                                },
                              ),
                              const DeviderWidget(),
                              MenuWidget(
                                text: 'ORDER_HISTORY'.tr,
                                icon: SvgIcon.menuBag,
                                onTap: () {
                                  Get.to(() => const OrderHistoryScreen());
                                },
                              ),
                              const DeviderWidget(),
                              MenuWidget(
                                text: 'RETURN_ORDERS'.tr,
                                icon: SvgIcon.menuRefresh,
                                onTap: () {
                                  Get.to(() => const ReturnOrdersScreen());
                                },
                              ),
                              const DeviderWidget(),
                              MenuWidget(
                                text: 'EDIT_PROFILE'.tr,
                                icon: SvgIcon.menuEdit,
                                onTap: () {
                                  Get.to(() => const EditProfileScreen());
                                },
                              ),
                              const DeviderWidget(),
                              MenuWidget(
                                text: 'CHANGE_PASSWORD'.tr,
                                icon: SvgIcon.menuKey,
                                onTap: () {
                                  Get.to(() => const ChangePasswordScreen());
                                },
                              ),
                              const DeviderWidget(),
                              MenuWidget(
                                text: 'ADDRESSES'.tr,
                                icon: SvgIcon.menuLocation,
                                onTap: () {
                                  Get.to(() => const AddressScreen());
                                },
                              ),
                              const DeviderWidget(),
                            ],
                          ),
                        InkWell(
                          onTap: () {
                            Get.to(() => const OrderTrackingScreen());
                          },
                          child: SizedBox(
                            height: 52.h,
                            width: double.infinity,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_shipping_outlined,
                                  size: 22.r,
                                  color: AppColor.primaryColor,
                                ),
                                SizedBox(width: 14.w),
                                Expanded(
                                  child: TextWidget(
                                    text: 'TRACK_ORDER'.tr,
                                    color: AppColor.textColor,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 14.r,
                                  color: AppColor.textColor1,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const DeviderWidget(),
                        MenuWidget(
                          text: 'CHANGE_LANGUAGE'.tr,
                          icon: SvgIcon.language,
                          onTap: () {
                            Get.to(() => const ChangeLanguageView());
                          },
                        ),
                        const DeviderWidget(),
                        Obx(
                          () => SizedBox(
                            child: profile.pagesMap.isNotEmpty &&
                                    profile.pagesModel?.data != null
                                ? ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: profile.pagesModel!.data!
                                        .where((page) => page.status == 5)
                                        .toList()
                                        .length,
                                    itemBuilder: (BuildContext context, index) {
                                      final activePages = profile
                                          .pagesModel!
                                          .data!
                                          .where((page) => page.status == 5)
                                          .toList();
                                      return Column(
                                        children: [
                                          profileItem(
                                            activePages[index].description,
                                            SvgIcon.tc,
                                            activePages[index].title,
                                            activePages[index].image ?? "",
                                          ),
                                          const DeviderWidget(),
                                        ],
                                      );
                                    },
                                  )
                                : const SizedBox(),
                          ),
                        ),
                        if (_isLoggedIn)
                          InkWell(
                            onTap: () async {
                              await auth.logout();
                            },
                            child: MenuWidget(
                              text: 'LOGOUT'.tr,
                              icon: SvgIcon.menuLogout,
                            ),
                          ),
                        SizedBox(height: 20.h),
                        if (_isLoggedIn)
                          PrimaryButton(
                            onTap: () {
                              openDeleteAccountDialog();
                            },
                            text: 'DELETE_ACCOUNT'.tr,
                          ),
                        SizedBox(height: 40.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            auth.isLoading.value ? const LoaderCircle() : const SizedBox(),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: AppColor.whiteColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFEFF0F6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Image.asset(
            AppImages.logo,
            height: 54.h,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 14.h),
          TextWidget(
            text: 'SING_IN_TO_SEE_YOUR_INFO'.tr,
            textAlign: TextAlign.center,
            color: AppColor.textColor,
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
          SizedBox(height: 6.h),
          TextWidget(
            text: 'Sign in to continue shopping'.tr,
            textAlign: TextAlign.center,
            color: AppColor.textColor1,
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Get.to(() => const SignUpScreen());
                  },
                  borderRadius: BorderRadius.circular(24.r),
                  child: Container(
                    height: 46.h,
                    decoration: BoxDecoration(
                      color: AppColor.whiteColor,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: AppColor.primaryColor,
                        width: 1.4,
                      ),
                    ),
                    child: Center(
                      child: TextWidget(
                        text: 'Sign Up'.tr,
                        color: AppColor.primaryColor,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: InkWell(
                  onTap: () {
                    Get.to(() => const SignInScreen());
                  },
                  borderRadius: BorderRadius.circular(24.r),
                  child: Container(
                    height: 46.h,
                    decoration: BoxDecoration(
                      color: AppColor.primaryColor,
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: Center(
                      child: TextWidget(
                        text: 'SIGN_IN'.tr,
                        color: AppColor.whiteColor,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoggedInHeader() {
    return Obx(() {
      final user = profile.profileModel?.data;
      final imageUrl = user?.image ?? "";
      final name = user?.name?.toString() ?? "";
      final phone = user?.phone?.toString() ?? "";
      final code = user?.countryCode?.toString() ?? "";
      final email = user?.email?.toString() ?? "";

      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: AppColor.whiteColor,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: const Color(0xFFEFF0F6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  height: 78.r,
                  width: 78.r,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7FC),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColor.primaryColor.withValues(alpha: 0.25),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(78.r),
                    child: profile.profileMap.isNotEmpty && imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Container(
                                height: 78.r,
                                width: 78.r,
                                color: Colors.grey,
                              ),
                            ),
                            errorWidget: (context, url, error) => Icon(
                              Icons.person_rounded,
                              size: 40.r,
                              color: AppColor.primaryColor,
                            ),
                          )
                        : Icon(
                            Icons.person_rounded,
                            size: 40.r,
                            color: AppColor.primaryColor,
                          ),
                  ),
                ),
                Positioned(
                  bottom: -6.h,
                  right: -4.w,
                  child: InkWell(
                    onTap: () {
                      profile.getImageFromGallary();
                    },
                    child: Container(
                      height: 30.r,
                      width: 30.r,
                      decoration: BoxDecoration(
                        color: AppColor.primaryColor,
                        border: Border.all(
                          color: AppColor.whiteColor,
                          width: 2.r,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: AppColor.whiteColor,
                          size: 15.r,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            if (name.isNotEmpty && name != 'null')
              TextWidget(
                text: name,
                color: AppColor.textColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            if (phone.isNotEmpty && phone != 'null') ...[
              SizedBox(height: 4.h),
              TextWidget(
                text: '${code != 'null' ? code : ''}$phone',
                color: AppColor.textColor1,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ],
            if (email.isNotEmpty && email != 'null') ...[
              SizedBox(height: 4.h),
              TextWidget(
                text: email,
                color: AppColor.textColor1,
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
            ],
          ],
        ),
      );
    });
  }

  InkWell profileItem(des, icon, textValue, image) {
    return InkWell(
      onTap: () => Get.to(
        () => PagesScreen(tittle: textValue, description: des, image: image),
      ),
      child: SizedBox(
        height: 52.h,
        width: double.infinity,
        child: Center(
          child: Row(
            children: [
              SvgPicture.asset('$icon', height: 20.h, width: 20.w),
              SizedBox(width: 16.w),
              Expanded(
                child: TextWidget(
                  text: '$textValue'.tr,
                  color: AppColor.textColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
