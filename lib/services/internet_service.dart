import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';

Future<bool> isInternetConnected() async {
  var connectivityResult = await Connectivity().checkConnectivity();
  if (connectivityResult.contains(ConnectivityResult.none)) {
    debugPrint("mobile true");
    return false;
  }
  return true;
}