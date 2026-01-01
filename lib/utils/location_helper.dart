import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../constant/app_colors.dart';
import 'common_methods.dart';

class LocationPermissionService {
  static final LocationPermissionService _instance = LocationPermissionService._internal();
  factory LocationPermissionService() => _instance;

  LocationPermissionService._internal();

  Timer? _locationPermissionTimer;

  void startListening(Duration interval) {
    _locationPermissionTimer?.cancel(); // Prevent multiple timers
    _locationPermissionTimer = Timer.periodic(interval, (timer) async {
      await checkLocationPermission(type: 'allTime');
    });
  }

  void stopListening() {
    _locationPermissionTimer?.cancel();
    _locationPermissionTimer = null;
  }
}

double latitude = 29.0;
double longitude = 78.0;
checkLocationPermission1({String? type}) async {
  bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
  LocationPermission permission = await Geolocator.checkPermission();
  printDataCustom("permission==> $permission android $isLocationServiceEnabled==$type");
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
    Position p = await Geolocator.getCurrentPosition();
    printDataCustom("datapppp==${p.latitude}==${p.longitude}");
    longitude = p.longitude;
    latitude = p.latitude;
    return true;
  } else {
    return false;
  }
}

bool firstTimeDef = true;

checkLocationPermission({String? type}) async {
  bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
  LocationPermission permission = await Geolocator.checkPermission();
  printDataCustom("permission==> $permission android $isLocationServiceEnabled==$type");

  if (permission == LocationPermission.deniedForever) {
    await getNetworkDialog(
      Get.context!,
      fromType: 'one',
      onTap: () async {
        Get.back();
        await Geolocator.openAppSettings();
      },
    );
  } else if (permission == LocationPermission.denied) {
    try {
      if (firstTimeDef) {
        permission = await Geolocator.requestPermission();
        firstTimeDef = false;
        Future.delayed(Duration(seconds: 1));
      } else {
        await getNetworkDialog(
          Get.context!,
          fromType: 'ffffff',
          onTap: () async {
            Get.back();
            await Geolocator.openAppSettings();
          },
        );
      }
    } catch (e) {
      printDataCustom("exe error bggggg");
    }
  }

  if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
    if (type != 'allTime') {
      Position p = await Geolocator.getCurrentPosition();
      latitude = p.latitude;
      longitude = p.longitude;
      printDataCustom("datapppp==${p.latitude}==${p.longitude}");
    }

    return true;
  } else {
    return false;
  }
}

bool isLocationDialog = false;
closeLocationDialog() {
  Get.back();
  isLocationDialog = false;
}

getNetworkDialog(context, {Function()? onTap, String? fromType}) {
  printDataCustom('fromType=$fromType===$isLocationDialog');
  if (!isLocationDialog) {
    closeLocationDialog(); // This sets isLocationDialog = false
    isLocationDialog = true;
    showDialog(
      context: context!,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (context) {
        return WillPopScope(
          onWillPop: () async {
            return true;
          },
          child: DynamicHeightDialog(
            color: whiteColor,
            isNeedBorder: true,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 21),
            content: Container(
              height: (Platform.isIOS) ? 200 : 200,
              width: double.infinity,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Icon(Icons.location_on_rounded,size: 50,color: colorPrimary,),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Please enable your device location for using your current location and google map.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorPrimary, fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                  ),
                  InkWell(
                    onTap: onTap,
                    child: Container(
                      height: 33,
                      width: 203,
                      decoration: BoxDecoration(color: colorPrimary, borderRadius: BorderRadius.circular(10)),
                      child: Center(
                        child: Text(
                          'Enable device location',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w400),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class DynamicHeightDialog extends StatelessWidget {
  final Widget content;
  final Color? color;
  bool? isNeedBorder = false;
  EdgeInsetsGeometry? padding;
  DynamicHeightDialog({super.key, required this.content, this.color, this.isNeedBorder, this.padding});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
      elevation: 0.0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20.0),
        decoration: BoxDecoration(color: color ?? redColorBorder, borderRadius: isNeedBorder == true ? BorderRadius.circular(10) : BorderRadius.zero),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[Flexible(child: content)],
        ),
      ),
    );
  }
}
