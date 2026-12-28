import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/Profile_page.dart';
import 'package:flutter_application_1/pages/Register_page.dart';
import 'package:flutter_application_1/pages/home_page.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:flutter_application_1/utils/routes.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/pages/cart_page.dart';
import 'package:flutter_application_1/pages/orders_page.dart';
import 'package:flutter_application_1/pages/notifications_page.dart';
import 'package:flutter_application_1/services/api_service.dart';

import 'firebase_options.dart';

const String _mapplsMapSdkKey = String.fromEnvironment(
  'MAPPLS_MAP_SDK_KEY',
  defaultValue: 'YOUR_MAP_SDK_KEY',
);
const String _mapplsRestApiKey = String.fromEnvironment(
  'MAPPLS_REST_API_KEY',
  defaultValue: 'YOUR_REST_API_KEY',
);
const String _mapplsAtlasClientId = String.fromEnvironment(
  'MAPPLS_ATLAS_CLIENT_ID',
  defaultValue: 'YOUR_ATLAS_CLIENT_ID',
);
const String _mapplsAtlasClientSecret = String.fromEnvironment(
  'MAPPLS_ATLAS_CLIENT_SECRET',
  defaultValue: 'YOUR_ATLAS_CLIENT_SECRET',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize your API service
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
        MyRoutes.notificationsRoute: (context) => NotificationsPage(),
      },
    );
  }
}
