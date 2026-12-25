import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/theme/app_color.dart';

class CustomFormField extends StatefulWidget {
  const CustomFormField({
    super.key,
    this.controller,
    this.validator,
    this.obsecure,
    this.keyboardType,
    this.onTap,
    this.suffixIcon,
    this.isSuffixIcon = false,
    this.enabled,
    this.hintText,
    this.prefixIcon,
  });

  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool? obsecure;
  final TextInputType? keyboardType;
  final void Function()? onTap;
  final Widget? suffixIcon;
  final bool isSuffixIcon;
  final bool? enabled;
  final String? hintText;
  final Widget? prefixIcon;

  @override
  State<CustomFormField> createState() => _CustomFormFieldState();
}

class _CustomFormFieldState extends State<CustomFormField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obsecure ?? false;
  }

  @override
  void didUpdateWidget(covariant CustomFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obsecure != widget.obsecure) {
      _obscureText = widget.obsecure ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPassword = widget.obsecure == true;
    Widget? resolvedSuffix;
    if (widget.isSuffixIcon && widget.suffixIcon != null) {
      resolvedSuffix = widget.suffixIcon;
    } else if (isPassword) {
      resolvedSuffix = IconButton(
        splashRadius: 20.r,
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: AppColor.textColor1,
          size: 20.r,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }

    return TextFormField(
      style: TextStyle(
        fontFamily: 'Urbanist',
        color: AppColor.textColor,
        fontWeight: FontWeight.w500,
        fontSize: 15.sp,
      ),
      obscureText: _obscureText,
      cursorColor: AppColor.primaryColor,
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      enabled: widget.enabled,
      onTap: widget.onTap,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColor.whiteColor,
        hintText: widget.hintText,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        prefixIcon: widget.prefixIcon,
        suffixIcon: resolvedSuffix,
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
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: AppColor.error, width: 1.4),
          borderRadius: BorderRadius.circular(10.r),
        ),
        hintStyle: TextStyle(
          fontFamily: 'Urbanist',
          color: AppColor.textColor1.withValues(alpha: 0.7),
          fontWeight: FontWeight.w400,
          fontSize: 14.sp,
        ),
      ),
      validator: widget.validator,
    );
  }
}
