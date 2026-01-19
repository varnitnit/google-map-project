import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:varnitmap/utils/common_textfield.dart';
import 'package:varnitmap/views/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        inputDecorationTheme: InputDecorationTheme(
          //suffixIconColor: AppColor.iconColor,
          hintStyle: hintStyle(),
          labelStyle: labelStyle(),
          contentPadding: EdgeInsets.only(left: 10, right: 10.0, top: 5, bottom: 5),
          enabledBorder: borderField(),
          errorBorder: borderField(),
          border: borderField(),
          focusedBorder: borderField(),
          focusedErrorBorder: borderField(),
          disabledBorder: borderField(),
        ),
      ),
//second
      home: HomeScreen(),
      //home: HomeScreen(),
    );
  }
}
