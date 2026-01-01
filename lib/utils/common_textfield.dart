import 'dart:ui';

import 'package:flutter/material.dart';

import '../constant/app_colors.dart';

TextStyle textfieldStyle({Color? color}) {
  return TextStyle(fontSize: 14, color: color ?? blackColor);
}

TextStyle hintStyle() {
  return TextStyle(fontSize: 14, color: gray2);
}

TextStyle labelStyle() {
  return TextStyle(fontSize: 14, color: redColor);
}

OutlineInputBorder borderField({Color? borderColor}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(
      color: borderColor ?? gray2,
      // width: 0.2,
      // strokeAlign: 0.2,
    ),
  );
}
