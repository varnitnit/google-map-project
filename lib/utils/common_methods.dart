import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


hideKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

void dismissKeyboard() {
  SystemChannels.textInput.invokeMethod('TextInput.hide');
}

extension StringCapitalization on String? {
  String toCapitalize() {
    if (this == null || (this?.isEmpty ?? true)) {
      return ''; // Return empty if null or empty
    }
    return this![0].toUpperCase() + this!.substring(1);
  }
}

printDataCustom(dynamic data) {
  if (true) {
    //if (true) {
    print("=>${DateTime.now()}= ${data.toString()}");
  }
}

printDataCustomLog(dynamic data) {
  if (true) {
    // if (true) {
    log("=>${DateTime.now()}= ${data.toString()}");
  }
}
