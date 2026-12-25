import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shopperz/app/modules/auth/controller/auth_controler.dart';
import 'package:shopperz/app/modules/auth/views/sign_in.dart';
import 'package:shopperz/app/modules/profile/controller/profile_controller.dart';
import 'package:shopperz/app/modules/shipping/controller/address_controller.dart';
import 'package:shopperz/app/modules/shipping/controller/show_address_controller.dart';
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/constant.dart';
import 'package:shopperz/utils/validation_rules.dart';
import 'package:shopperz/widgets/custom_snackbar.dart';
import 'package:shopperz/widgets/loader/loader.dart';
import '../../../../config/theme/app_color.dart';
import '../../../../widgets/custom_form_field.dart';
import '../../../../widgets/custom_text.dart';
import '../../../../widgets/form_field_title.dart';

class AddNewAddressDialog extends StatefulWidget {
  const AddNewAddressDialog({super.key});

  @override
  State<AddNewAddressDialog> createState() => _AddNewAddressDialogState();
}

class _AddNewAddressDialogState extends State<AddNewAddressDialog> {
  final AuthController auth = Get.put(AuthController());
  final AddressController addressController = Get.put(AddressController());
  final ShowAddressController showAddressController = Get.put(
    ShowAddressController(),
  );
  final ProfileController profile = Get.put(ProfileController());
  final GlobalKey<FormState> _localFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    addressController.fetchDistricts();
    addressController.thanaList.clear();

    // Auto-prefill Name, Phone, Email from Profile (matching Web smart form)
    final pData = profile.profileModel?.data;
    addressController.nameTextController.text = pData?.name?.toString() ?? '';
    addressController.phoneTextController.text = pData?.phone?.toString() ?? '';
    addressController.emailTextController.text =
        (pData?.email != null && pData!.email.toString() != 'null')
        ? pData.email.toString()
        : '';
    addressController.countryCode =
        (pData?.countryCode != null && pData!.countryCode!.isNotEmpty)
        ? pData.countryCode!
        : (auth.countryCode.isNotEmpty ? auth.countryCode : '+880');
    addressController.districtController.clear();
    addressController.thanaController.clear();
    addressController.streetTextController.clear();
  }

  Future<void> _showSearchablePicker({
    required String title,
    required List<String> items,
    required ValueChanged<String> onSelected,
  }) async {
    String query = '';
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filtered = query.isEmpty
                ? items
                : items
                      .where(
                        (e) => e.toLowerCase().contains(query.toLowerCase()),
                      )
                      .toList();
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.65,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 10.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: title,
                          size: 17.sp,
                          weight: FontWeight.w700,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: TextField(
                      autofocus: false,
                      onChanged: (v) => setModalState(() => query = v),
                      style: TextStyle(fontFamily: 'Urbanist', fontSize: 14.sp),
                      decoration: InputDecoration(
                        hintText: 'Search...'.tr,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7F7FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: CustomText(
                              text: 'No items found'.tr,
                              color: AppColor.textColor1,
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              color: Color(0xFFEFF0F6),
                            ),
                            itemBuilder: (_, idx) {
                              final item = filtered[idx];
                              return ListTile(
                                dense: true,
                                title: Text(
                                  item,
                                  style: TextStyle(
                                    fontFamily: 'Urbanist',
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColor.textColor,
                                  ),
                                ),
                                onTap: () {
                                  onSelected(item);
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 332.w,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.86,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            color: AppColor.whiteColor,
          ),
          child: Material(
            color: AppColor.whiteColor,
            borderRadius: BorderRadius.circular(18.r),
            child: Form(
              key: _localFormKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: "Add New Address".tr,
                          size: 20.sp,
                          weight: FontWeight.w700,
                        ),
                        InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Padding(
                            padding: EdgeInsets.all(4.r),
                            child: Icon(
                              Icons.close_rounded,
                              color: AppColor.error,
                              size: 22.r,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),

                    // 1. Full Name *
                    FormFieldTitle(title: "Full Name".tr),
                    SizedBox(height: 4.h),
                    CustomFormField(
                      controller: addressController.nameTextController,
                      hintText: "Full Name".tr,
                      validator: (name) => ValidationRules().fullname(name),
                    ),
                    SizedBox(height: 12.h),

                    // 2. Phone *
                    FormFieldTitle(title: "Phone".tr),
                    SizedBox(height: 4.h),
                    CustomFormField(
                      controller: addressController.phoneTextController,
                      keyboardType: TextInputType.phone,
                      hintText: "01XXXXXXXXX",
                      validator: (phone) => ValidationRules().phone(phone),
                    ),
                    SizedBox(height: 12.h),

                    // 3. Email (Optional)
                    CustomText(
                      text: "${'Email'.tr} (${'Optional'.tr})",
                      size: 13.sp,
                      weight: FontWeight.w500,
                      color: AppColor.textColor,
                    ),
                    SizedBox(height: 4.h),
                    CustomFormField(
                      controller: addressController.emailTextController,
                      keyboardType: TextInputType.emailAddress,
                      hintText: "Email".tr,
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isNotEmpty) {
                          if (!RegExp(regularExpressionEmail).hasMatch(v)) {
                            return 'Enter Valid Email Address'.tr;
                          }
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12.h),

                    // 4. District * (Searchable 64 BD Districts)
                    FormFieldTitle(title: "District".tr),
                    SizedBox(height: 4.h),
                    Obx(() {
                      final districts = addressController.districtList.toList();
                      return GestureDetector(
                        onTap: () async {
                          if (districts.isEmpty) {
                            await addressController.fetchDistricts();
                          }
                          if (!mounted) return;
                          await _showSearchablePicker(
                            title: 'Select District'.tr,
                            items: addressController.districtList.toList(),
                            onSelected: (selected) {
                              setState(() {
                                addressController.districtController.text =
                                    selected;
                                addressController.thanaController.clear();
                              });
                              addressController.fetchThanas(selected);
                            },
                          );
                        },
                        child: AbsorbPointer(
                          child: CustomFormField(
                            controller: addressController.districtController,
                            hintText: 'Select District'.tr,
                            isSuffixIcon: true,
                            suffixIcon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColor.textColor1,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Select District'.tr
                                : null,
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 12.h),

                    // 5. Thana (Optional)
                    CustomText(
                      text: "${'Thana'.tr} (${'Optional'.tr})",
                      size: 13.sp,
                      weight: FontWeight.w500,
                      color: AppColor.textColor,
                    ),
                    SizedBox(height: 4.h),
                    Obx(() {
                      final loadingThana =
                          addressController.isLoadingThanas.value;
                      return GestureDetector(
                        onTap: () async {
                          if (addressController.districtController.text
                              .trim()
                              .isEmpty) {
                            customSnackbar(
                              "INFO".tr,
                              "Select District".tr,
                              AppColor.primaryColor,
                            );
                            return;
                          }
                          await _showSearchablePicker(
                            title: 'Select Thana'.tr,
                            items: addressController.thanaList.toList(),
                            onSelected: (selected) {
                              setState(() {
                                addressController.thanaController.text =
                                    selected;
                              });
                            },
                          );
                        },
                        child: AbsorbPointer(
                          child: CustomFormField(
                            controller: addressController.thanaController,
                            hintText: loadingThana
                                ? 'Loading...'.tr
                                : 'Select Thana'.tr,
                            isSuffixIcon: true,
                            suffixIcon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColor.textColor1,
                            ),
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 12.h),

                    // 6. Full Address *
                    FormFieldTitle(title: "Address".tr),
                    SizedBox(height: 4.h),
                    CustomFormField(
                      controller: addressController.streetTextController,
                      hintText: "House, Road, Area".tr,
                      validator: (address) =>
                          ValidationRules().address(address),
                    ),
                    SizedBox(height: 20.h),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => Get.back(),
                            borderRadius: BorderRadius.circular(24.r),
                            child: Container(
                              height: 44.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F7FC),
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                              alignment: Alignment.center,
                              child: CustomText(
                                text: "Cancel".tr,
                                color: AppColor.textColor,
                                size: 15.sp,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              if (_localFormKey.currentState!.validate()) {
                                if (box.read('isLogedIn') != false &&
                                    box.read('isLogedIn') != null) {
                                  await addressController.submitAddress(
                                    fullName: addressController
                                        .nameTextController
                                        .text
                                        .trim(),
                                    email: addressController
                                        .emailTextController
                                        .text
                                        .trim(),
                                    countryCode:
                                        addressController.countryCode.isNotEmpty
                                        ? addressController.countryCode
                                        : '+880',
                                    phone: addressController
                                        .phoneTextController
                                        .text
                                        .trim(),
                                    country: 'Bangladesh',
                                    district: addressController
                                        .districtController
                                        .text
                                        .trim(),
                                    thana: addressController
                                        .thanaController
                                        .text
                                        .trim(),
                                    streetAddress: addressController
                                        .streetTextController
                                        .text
                                        .trim(),
                                  );
                                } else {
                                  Get.off(() => const SignInScreen());
                                }
                              }
                            },
                            borderRadius: BorderRadius.circular(24.r),
                            child: Container(
                              height: 44.h,
                              decoration: BoxDecoration(
                                color: AppColor.primaryColor,
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                              alignment: Alignment.center,
                              child: CustomText(
                                text: "Add Address".tr,
                                color: Colors.white,
                                size: 15.sp,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Obx(
          () => addressController.isLoading.value
              ? const LoaderCircle()
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
