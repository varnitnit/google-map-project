import 'package:get/get.dart';

commonSnackbarSuccess({String? title, String? message}) {
  return Get.snackbar(title ?? 'Success', message ?? '');
}
commonSnackbarError({String? title, String? message}) {
  return Get.snackbar(title ?? 'Error', message ?? '');
}
commonSnackbarInternet({String? title, String? message}) {
  return Get.snackbar(title ?? 'Error', message ?? 'Please turn on your internet');
}