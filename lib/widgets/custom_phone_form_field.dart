import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/theme/app_color.dart';

class CustomPhoneFormField extends StatefulWidget {
  const CustomPhoneFormField({
    super.key,
    this.phoneController,
    this.validator,
    this.prefix,
  });

  final TextEditingController? phoneController;
  final Widget? prefix;
  final String? Function(String?)? validator;

  @override
  State<CustomPhoneFormField> createState() => _CustomPhoneFormField();
}

class _CustomPhoneFormField extends State<CustomPhoneFormField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: TextStyle(
        fontFamily: 'Urbanist',
        color: AppColor.textColor,
        fontSize: 15.sp,
        fontWeight: FontWeight.w500,
      ),
      controller: widget.phoneController,
      cursorColor: AppColor.primaryColor,
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColor.whiteColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        prefixIcon: SizedBox(width: 85.w, child: widget.prefix),
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.inactiveColor),
          borderRadius: BorderRadius.circular(10.r),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.inactiveColor),
          borderRadius: BorderRadius.circular(10.r),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.primaryColor, width: 1.4),
          borderRadius: BorderRadius.circular(10.r),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.error),
          borderRadius: BorderRadius.circular(10.r),
        ),
        hintStyle: TextStyle(
          fontFamily: 'Urbanist',
          color: AppColor.textColor1.withValues(alpha: 0.7),
          fontSize: 14.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
      validator: widget.validator,
    );
  }
}
