

import 'package:busbeenew/API/ip.dart';
import 'package:busbeenew/loc.dart';
import 'package:busbeenew/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  static var primaryColor = const Color(0xFFF07B11);
  static final ValueNotifier<Locale> appLocale = ValueNotifier(
    const Locale('en'),
  );

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Buzbee App',
          theme: ThemeData(
            primaryColor: primaryColor,
            colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
            useMaterial3: true,
          ),
          locale: locale,
          supportedLocales: const [Locale('en', ''), Locale('ml', '')],
          localizationsDelegates: const [
            AppLocalizationDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: IpScreen(),
        );
      },
    );
  }
}
