import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/config/theme/app_color.dart';
import 'package:shopperz/data/remote_services/remote_services.dart';
import 'package:shopperz/data/server/app_server.dart';
import 'package:shopperz/utils/api_list.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import '../../../../data/model/city_list_model.dart';
import '../../../../data/model/country_list_model.dart';
import '../../../../data/model/state_list_model.dart';
import '../../../../data/repository/address_repo.dart';
import '../model/address.dart';
import 'show_address_controller.dart';

class AddressController extends GetxController {
  final formkey = GlobalKey<FormState>();

  CountryListModel? countryListModel;
  RxList<CountryListModel> countryListMap = <CountryListModel>[].obs;
  StateListModel? stateListModel;
  RxList<StateListModel> stateListMap = <StateListModel>[].obs;
  CityListModel? cityListModel;
  RxList<CityListModel> cityListMap = <CityListModel>[].obs;

  // Smart Web-matching Bangladesh District & Thana lists
  final districtList = <String>[].obs;
  final thanaList = <String>[].obs;
  final isLoadingThanas = false.obs;

  final nameTextController = TextEditingController();
  final emailTextController = TextEditingController();
  final phoneTextController = TextEditingController();
  final countryController = TextEditingController();
  final stateController = TextEditingController();
  final cityController = TextEditingController();
  final districtController = TextEditingController();
  final thanaController = TextEditingController();

  String countryCode = '+880';

  final zipTextController = TextEditingController();
  final streetTextController = TextEditingController();

  ShowAddressController showAddressController = Get.put(
    ShowAddressController(),
  );

  final addressModel = AddressModel().obs;
  final isLoading = false.obs;

  Future<void> fetchDistricts() async {
    if (districtList.isNotEmpty) return;
    try {
      final response = await AppServer().getRequest(
        endPoint: ApiList.districts,
        headers: AppServer.getAuthHeaders(),
      );
      if (response != null && response.statusCode == 200) {
        final raw = response.data['data'];
        if (raw is List) {
          districtList.assignAll(
            raw
                .map((e) => (e is Map ? e['name'] : e)?.toString() ?? '')
                .where((s) => s.isNotEmpty)
                .toList(),
          );
        }
      }
    } catch (e) {
      debugPrint('fetchDistricts error: $e');
    }
  }

  Future<void> fetchThanas(String districtName) async {
    thanaList.clear();
    if (districtName.trim().isEmpty) return;
    isLoadingThanas(true);
    try {
      final response = await AppServer().getRequest(
        endPoint: '${ApiList.thanas}${Uri.encodeQueryComponent(districtName)}',
        headers: AppServer.getAuthHeaders(),
      );
      if (response != null && response.statusCode == 200) {
        final raw = response.data['data'];
        if (raw is List) {
          thanaList.assignAll(
            raw
                .map((e) => (e is Map ? e['name'] : e)?.toString() ?? '')
                .where((s) => s.isNotEmpty)
                .toList(),
          );
        }
      }
    } catch (e) {
      debugPrint('fetchThanas error: $e');
    } finally {
      isLoadingThanas(false);
    }
  }

  submitAddress({
    required String fullName,
    String? email,
    required String countryCode,
    required String phone,
    required String streetAddress,
    String country = 'Bangladesh',
    String? state,
    String? city,
    String? district,
    String? thana,
    String? zip,
  }) async {
    isLoading(true);
    final resolvedDistrict = (district != null && district.isNotEmpty)
        ? district
        : (state ?? '');
    final resolvedThana = (thana != null && thana.isNotEmpty)
        ? thana
        : (city ?? '');
    final response = await RemoteServices().submitAddress(
      fullName: fullName,
      countryCode: countryCode.isNotEmpty ? countryCode : '+880',
      phone: phone,
      streetAddress: streetAddress,
      country: country.isNotEmpty ? country : 'Bangladesh',
      city: resolvedThana,
      email: email ?? '',
      zip: zip ?? '',
      state: resolvedDistrict,
      district: resolvedDistrict,
      thana: resolvedThana,
    );

    if (response != null && response.statusCode == 201) {
      int? newAddressId;
      try {
        final rawData = response.data is Map ? response.data['data'] : null;
        if (rawData is Map && rawData['id'] != null) {
          newAddressId = int.tryParse(rawData['id'].toString());
        }
      } catch (_) {}

      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().getAddress();
      }
      await showAddressController.showAdresses(
        selectAddressId: newAddressId,
        autoSelectFirst: true,
      );
      isLoading(false);
      update();
      nameTextController.clear();
      phoneTextController.clear();
      countryController.clear();
      stateController.clear();
      cityController.clear();
      districtController.clear();
      thanaController.clear();
      emailTextController.clear();
      zipTextController.clear();
      streetTextController.clear();
      Get.back();
      customSnackbar(
        "SUCCESS".tr,
        'Address Added Successfully!'.tr,
        AppColor.success,
      );
    } else {
      isLoading(false);
      String msg = 'SOMETHING_WRONG'.tr;
      try {
        if (response?.data is Map && response.data['message'] != null) {
          msg = response.data['message'].toString();
        } else {
          msg = jsonDecode(response.body)['message'].toString();
        }
      } catch (_) {}
      customSnackbar("ERROR".tr, msg, AppColor.error);
    }
  }

  updateAddress({
    required String id,
    required String fullName,
    String? email,
    required String countryCode,
    required String phone,
    required String streetAddress,
    String country = 'Bangladesh',
    String? state,
    String? city,
    String? district,
    String? thana,
    String? zip,
  }) async {
    isLoading(true);
    final resolvedDistrict = (district != null && district.isNotEmpty)
        ? district
        : (state ?? '');
    final resolvedThana = (thana != null && thana.isNotEmpty)
        ? thana
        : (city ?? '');
    Map body = {
      "full_name": fullName,
      "email": email ?? "",
      "country_code": countryCode.isNotEmpty ? countryCode : "+880",
      "phone": phone,
      "country": country.isNotEmpty ? country : "Bangladesh",
      "address": streetAddress,
      "state": resolvedDistrict,
      "city": resolvedThana,
      "district": resolvedDistrict,
      "thana": resolvedThana,
      "zip_code": zip ?? "",
      "latitude": "",
      "longitude": "",
    };
    String jsonBody = json.encode(body);
    AppServer()
        .putRequest(endPoint: ApiList.updateAddress + id, body: jsonBody)
        .then((response) async {
          if (response != null && response.statusCode == 200) {
            isLoading(false);
            if (Get.isRegistered<ProfileController>()) {
              Get.find<ProfileController>().getAddress();
            }
            showAddressController.showAdresses();
            update();
            Get.back();
            Future.delayed(const Duration(milliseconds: 10), () {
              customSnackbar(
                "SUCCESS".tr,
                "ADDRESS_UPDATED_SUCCESSFULLY".tr,
                AppColor.success,
              );
              update();
            });
          } else {
            isLoading(false);
            String msg = 'SOMETHING_WRONG'.tr;
            try {
              msg = jsonDecode(response.body)['message'].toString();
            } catch (_) {}
            customSnackbar("ERROR".tr, msg, AppColor.error);
          }
        });
    return null;
  }

  deleletAddress({required String id}) async {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json, text/plain, */*",
      "Access-Control-Allow-Origin": "*",
      "x-api-key": ApiList.licenseCode.toString(),
      'Authorization': token,
    };
    isLoading(true);
    AppServer()
        .deleteRequest(endPoint: ApiList.deleteAddress + id, headers: headers)
        .then((response) {
          if (response != null && response.statusCode == 202) {
            isLoading(false);
            if (Get.isRegistered<ProfileController>()) {
              Get.find<ProfileController>().getAddress();
            }
            showAddressController.showAdresses();
            update();
            Get.back();
            customSnackbar(
              "SUCCESS".tr,
              "ADDRESS_DELETED_SUCCESSFULLY".tr,
              AppColor.success,
            );
          } else {
            isLoading(false);
            Get.back();
            Future.delayed(const Duration(milliseconds: 10), () {
              customSnackbar("ERROR".tr, "SOMETHING_WRONG".tr, AppColor.error);
              update();
            });
          }
        });
  }

  fetchCountries() async {
    var data = await AddressRepo.fetchCountries();
    if (data.data != null) {
      countryListModel = data;
      countryListMap.assignAll([countryListModel!]);
    }
    refresh();
  }

  fetchStates({required String countryName}) async {
    var data = await AddressRepo.fetchStates(countryName: countryName);
    if (data.data != null) {
      stateListModel = data;
      stateListMap.assignAll([stateListModel!]);
    }
    refresh();
  }

  fetchCities({required String stateName}) async {
    var data = await AddressRepo.fetchCities(stateName: stateName);
    if (data.data != null) {
      cityListModel = data;
      cityListMap.assignAll([cityListModel!]);
    }
    refresh();
  }

  @override
  void onInit() {
    fetchDistricts();
    super.onInit();
  }
}
