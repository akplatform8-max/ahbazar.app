import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/cart/views/cart_screen.dart';
import 'package:shopperz/app/modules/category/views/category_screen.dart';
import 'package:shopperz/app/modules/home/views/home_screen.dart';
import 'package:shopperz/app/modules/navbar/controller/navbar_controller.dart';
import 'package:shopperz/app/modules/navbar/widgets/bottom_navbar.dar.dart';
import 'package:shopperz/app/modules/profile/views/profile_screen.dart';
import 'package:shopperz/app/modules/wishlist/controller/wishlist_controller.dart';
import 'package:shopperz/app/modules/wishlist/views/wishlist_screen.dart';
import 'package:shopperz/data/helper/device_token.dart';
import 'package:shopperz/data/helper/notification_helper.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/svg_icon.dart';
import '../../../../config/theme/app_color.dart';

class NavBarView extends StatefulWidget {
  const NavBarView({super.key});

  @override
  State<NavBarView> createState() => _NavBarViewState();
}

class _NavBarViewState extends State<NavBarView> {
  late final NavbarController navController;
  late final CartController cartController;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();

  // Lazy-mounted tabs kept alive in IndexedStack for 0ms instant tab switching
  final List<Widget?> _cachedScreens = List<Widget?>.filled(5, null);

  Widget _screenFor(int index) {
    if (_cachedScreens[index] != null) return _cachedScreens[index]!;
    switch (index) {
      case 0:
        _cachedScreens[0] = const HomeScreen();
        break;
      case 1:
        _cachedScreens[1] = const CategoryScreen();
        break;
      case 2:
        _cachedScreens[2] = CartScreen();
        break;
      case 3:
        _cachedScreens[3] = const WishlistScreen();
        break;
      case 4:
        _cachedScreens[4] = const ProfileScreen();
        break;
    }
    return _cachedScreens[index]!;
  }

  @override
  void initState() {
    super.initState();
    navController = Get.put(NavbarController());
    cartController = Get.find<CartController>();
    _cachedScreens[0] = const HomeScreen();

    // Run notification permission & device token once (never inside build!)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationHelper().notificationPermission();
      if (box.read('isLogedIn') != false && box.read('isLogedIn') != null) {
        DeviceToken().getDeviceToken();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (navController.selectedIndex.value != 0) {
          navController.selectPage(0);
          return false;
        } else {
          if (navController.canExit.value) {
            navController.selectPage(0);
            return true;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Press back again to exit.'.tr,
                    style: const TextStyle(color: Colors.white)),
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColor.primaryColor,
                duration: const Duration(seconds: 2),
                margin: const EdgeInsets.all(10),
              ),
            );
            navController.canExit.value = true;
            Timer(const Duration(seconds: 2), () {
              navController.canExit.value = false;
            });
            return false;
          }
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.dark,
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          key: _scaffoldKey,
          extendBody: true,
          floatingActionButton: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(50.r)),
              boxShadow: [
                BoxShadow(
                  color: AppColor.primaryColor.withOpacity(0.28),
                  offset: const Offset(0.0, 4.0),
                  blurRadius: 8.r,
                  spreadRadius: 1.r,
                ),
              ],
            ),
            child: Obx(
              () => InkWell(
                borderRadius: BorderRadius.circular(52.r),
                onTap: () {
                  navController.selectedIndex(2);
                },
                child: Container(
                  height: 56.r,
                  width: 56.r,
                  decoration: BoxDecoration(
                    color: AppColor.primaryColor,
                    borderRadius: BorderRadius.circular(56.r),
                  ),
                  child: Stack(
                    children: [
                      SizedBox(
                        height: 60.h,
                        width: 60.w,
                        child: CircleAvatar(
                            backgroundColor: AppColor.primaryColor,
                            child: SvgPicture.asset(
                              SvgIcon.bag,
                              height: 24.h,
                              width: 24.w,
                              color: AppColor.whiteColor,
                            )),
                      ),
                      cartController.totalItems > 0
                          ? Positioned(
                              top: 12.h,
                              right: 10.w,
                              child: Container(
                                height: 10.r,
                                width: 10.r,
                                decoration: BoxDecoration(
                                    color: AppColor.yellowColor,
                                    borderRadius: BorderRadius.circular(10.r)),
                              ),
                            )
                          : const SizedBox.shrink()
                    ],
                  ),
                ),
              ),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: Obx(() {
            final idx = navController.selectedIndex.value;
            return BottomAppBar(
              elevation: 5,
              notchMargin: 5,
              clipBehavior: Clip.antiAlias,
              shape: const CircularNotchedRectangle(),
              child: Row(children: [
                BottomNavItem(
                    tittle: "Home".tr,
                    imageData: idx == 0 ? SvgIcon.homeActive : SvgIcon.home,
                    isSelected: idx == 0,
                    onTap: () => navController.selectPage(0)),
                BottomNavItem(
                    tittle: "Category".tr,
                    imageData:
                        idx == 1 ? SvgIcon.categoryActive : SvgIcon.category,
                    isSelected: idx == 1,
                    onTap: () => navController.selectPage(1)),
                const Expanded(
                  child: SizedBox(),
                ),
                BottomNavItem(
                    tittle: "Wishlist".tr,
                    imageData:
                        idx == 3 ? SvgIcon.wishlistActive : SvgIcon.wishlist,
                    isSelected: idx == 3,
                    onTap: () {
                      if (box.read('isLogedIn') != false &&
                          box.read('isLogedIn') != null) {
                        navController.selectPage(3);
                        Get.find<WishlistController>().fetchFavorite();
                      } else {
                        Get.to(() => const SignInScreen());
                      }
                    }),
                BottomNavItem(
                    tittle: "Profile".tr,
                    imageData:
                        idx == 4 ? SvgIcon.profileActive : SvgIcon.profile,
                    isSelected: idx == 4,
                    onTap: () {
                      navController.selectPage(4);
                    }),
              ]),
            );
          }),
          body: Obx(() {
            final idx = navController.selectedIndex.value;
            _screenFor(idx);
            return IndexedStack(
              index: idx,
              children: List<Widget>.generate(
                5,
                (i) => _cachedScreens[i] ?? const SizedBox.shrink(),
              ),
            );
          }),
        ),
      ),
    );
  }
}
