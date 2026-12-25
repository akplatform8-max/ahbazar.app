import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shopperz/app/localization/language.dart';
import 'package:shopperz/app/modules/cart/controller/cart_controller.dart';
import 'package:shopperz/app/modules/wishlist/controller/wishlist_controller.dart';
import 'package:shopperz/config/routes/app_pages.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shopperz/data/helper/notification_helper.dart';
import 'package:shopperz/data/model/body/notification_body.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

final box = GetStorage();

dynamic langValue = const Locale('en', null);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  PaintingBinding.instance.imageCache.maximumSize = 250;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 120 << 20;

  try {
    await GetStorage.init();
  } catch (_) {}

  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }

  try {
    Get.put(CartController(), permanent: true);
    Get.put(WishlistController(), permanent: true);
  } catch (_) {}

  if (!kIsWeb) {
    try {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      );
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } catch (_) {}
  }

  try {
    if (box.read('languageCode') != null) {
      langValue = Locale(box.read('languageCode'), null);
    } else {
      langValue = const Locale('en', 'EN');
    }
  } catch (_) {
    langValue = const Locale('en', 'EN');
  }

  runApp(const MyApp());

  if (!kIsWeb) {
    unawaited(_initBackgroundServices());
  }
}

Future<void> _initBackgroundServices() async {
  try {
    if (box.read('isLogedIn') == true) {
      unawaited(Get.find<WishlistController>().fetchFavorite());
    }
    // ignore: unused_local_variable
    NotificationBody? body;
    final RemoteMessage? remoteMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (remoteMessage != null) {
      body = NotificationHelper.convertNotification(remoteMessage.data);
    }
    await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
  } catch (_) {}
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 800),
      builder: ((context, child) => GetMaterialApp(
        title: 'AhBazar',
        debugShowCheckedModeBanner: false,
        translations: Languages(),
        locale: langValue,
        defaultTransition: Transition.cupertino,
        transitionDuration: const Duration(milliseconds: 220),
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'Urbanist',
        ),
        initialRoute: AppPages.initial,
        getPages: AppPages.pages,
        builder: (context, appChild) {
          final mq = MediaQuery.of(context);
          final bottomInset = mq.padding.bottom;
          return ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.only(bottom: bottomInset),
              child: MediaQuery(
                data: mq.copyWith(
                  padding: mq.padding.copyWith(bottom: 0),
                  viewPadding: mq.viewPadding.copyWith(bottom: 0),
                ),
                child: appChild ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
      )),
    );
  }
}
