import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'core/router.dart';
import 'core/api_client.dart';
import 'features/auth/auth_provider.dart';
import 'core/translations.dart';
import 'core/app_config_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize ApiClient (sets up JWT interceptor)
  await ApiClient.instance.init();
  
  final configProvider = AppConfigProvider();
  await configProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(ApiClient.dio)),
        ChangeNotifierProvider.value(value: configProvider),
      ],
      child: const SmartBookingApp(),
    ),
  );
}

class SmartBookingApp extends StatelessWidget {
  const SmartBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<AppConfigProvider>(context);

    return MaterialApp.router(
      title: 'app_title'.tr(context),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
      locale: config.locale,
      builder: (context, child) {
        return Directionality(
          textDirection: config.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
    );
  }
}
