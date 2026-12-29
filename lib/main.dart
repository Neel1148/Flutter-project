import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/festival/festival_theme_manager.dart';
import 'package:flutter_application_1/pages/Profile_page.dart';
import 'package:flutter_application_1/pages/Register_page.dart';
import 'package:flutter_application_1/pages/home_page.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:flutter_application_1/pages/settings_page.dart';
import 'package:flutter_application_1/pages/about_us_page.dart';
import 'package:flutter_application_1/pages/help_support_page.dart';
import 'package:flutter_application_1/pages/splash_page.dart';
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

  // Initialize Dynamic Festival UI Theme Manager
  await FestivalThemeManager.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FestivalThemeManager.instance,
      builder: (context, _) => MaterialApp(
        themeMode: ThemeMode.light,
        theme: FestivalThemeManager.instance.currentTheme.toThemeData(),
        debugShowCheckedModeBanner: false,
        initialRoute: MyRoutes.splashRoute,
        routes: {
          "/": (context) => LoginPage(),
          MyRoutes.splashRoute: (context) => const SplashPage(),
          MyRoutes.homeRoute: (context) => HomePage(),
          MyRoutes.loginRoute: (context) => LoginPage(),
          MyRoutes.registerRoute: (context) => RegisterPage(),
          MyRoutes.profileRoute: (context) => ProfilePage(),
          MyRoutes.cartRoute: (context) => CartPage(),
          MyRoutes.ordersRoute: (context) => OrdersPage(),
          MyRoutes.notificationsRoute: (context) => NotificationsPage(),
          MyRoutes.settingsRoute: (context) => const SettingsPage(),
          MyRoutes.aboutUsRoute: (context) => const AboutUsPage(),
          MyRoutes.helpSupportRoute: (context) => const HelpSupportPage(),
        },
      ),
    );
  }
}
