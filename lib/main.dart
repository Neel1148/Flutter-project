import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/Profile_page.dart';
import 'package:flutter_application_1/pages/Register_page.dart';
import 'package:flutter_application_1/pages/home_page.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/pages/cart_page.dart';
import 'package:flutter_application_1/pages/orders_page.dart';
import 'package:flutter_application_1/services/api_service.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ApiService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.light,
      theme: ThemeData(brightness: Brightness.light),
      debugShowCheckedModeBanner: false,
      initialRoute: ApiService.instance.isLoggedIn
          ? MyRoutes.homeRoute
          : MyRoutes.loginRoute,

      routes: {
        "/": (context) => LoginPage(),
        MyRoutes.homeRoute: (context) => HomePage(),
        MyRoutes.loginRoute: (context) => LoginPage(),
        MyRoutes.registerRoute: (context) => RegisterPage(),
        MyRoutes.profileRoute: (context) => ProfilePage(),
        MyRoutes.cartRoute: (context) => CartPage(),
        MyRoutes.ordersRoute: (context) => OrdersPage(),
      },
    );
  }
}
