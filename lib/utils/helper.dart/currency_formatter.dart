import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';

String formatPriceWithCurrency(double price) {
  final auth = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : null;
  final rawCurrency = auth?.settingModel?.data?.siteDefaultCurrencySymbol
      ?.toString();
  final currency =
      (rawCurrency != null && rawCurrency.isNotEmpty && rawCurrency != 'null')
      ? rawCurrency
      : "৳";
  final rawPos = auth?.settingModel?.data?.siteCurrencyPosition?.toString();
  final position = (rawPos != null && rawPos.isNotEmpty && rawPos != 'null')
      ? rawPos
      : "5";

  final formattedPrice = price.toStringAsFixed(2);

  return position == "5"
      ? '$currency$formattedPrice'
      : '$formattedPrice$currency';
}
