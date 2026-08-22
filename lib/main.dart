import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme_manager/theme_manager.dart';

import 'config/ps_colors.dart';
import 'config/ps_config.dart';
import 'config/ps_theme_data.dart';
import 'config/route/router.dart' as router;
import 'core/vendor/db/common/ps_shared_preferences.dart';
import 'core/vendor/provider/language/app_localization_provider.dart';
import 'core/vendor/provider/order_id/order_id_provider.dart';
import 'core/vendor/provider/ps_provider_dependencies.dart';
import 'core/vendor/utils/utils.dart';
import 'core/vendor/viewobject/common/language.dart';
import 'ui/vendor_ui/common/vpn_blocker_view.dart';

Future<void> configure() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Démarrer l'initialisation d'AdMob le plus tôt possible en parallèle
  unawaited(MobileAds.instance.initialize());

  await AppLocalization.instance.ensureInitialized();  

  try {
    await Firebase.initializeApp(
      //name: 'psx-multipurpose-classified-app',
      options: Platform.isIOS
          ? const FirebaseOptions(
              appId: PsConfig.iosGoogleAppId,
              messagingSenderId: PsConfig.iosGcmSenderId,
              databaseURL: PsConfig.iosDatabaseUrl,
              projectId: PsConfig.iosProjectId,
              apiKey: PsConfig.iosApiKey)
          : const FirebaseOptions(
              appId: PsConfig.androidGoogleAppId,
              apiKey: PsConfig.androidApiKey,
              projectId: PsConfig.androidProjectId,
              messagingSenderId: PsConfig.androidGcmSenderId,
              databaseURL: PsConfig.androidDatabaseUrl,
            ),
    );
    // AppCheck
    await FirebaseAppCheck.instance.activate(
        androidProvider:
            kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity);
  } catch (e) {

    Utils.psPrint(e.toString());
  }

  // FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  // FirebaseMessaging.onBackgroundMessage(Utils.myBackgroundMessageHandler);

  // NativeAdmob(adUnitID: Utils.getAdAppId());
}

Future<void> main() async {
  // add this, and it should be the first line in main method
  // WidgetsFlutterBinding.ensureInitialized();
  // await AppLocalization.instance.ensureInitialized();
  await configure();

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  if (prefs.getString('codeC') == null) {
    await prefs.setString('codeC', '');
    await prefs.setString('codeL', '');
  }

  // MODIFICATION : Forcer l'activation des notifications par défaut si non défini
  if (prefs.getBool('noti_setting') == null) {
    await prefs.setBool('noti_setting', true);
  }

  // WidgetsFlutterBinding.ensureInitialized();

  // MODIFICATION : Demande de permission pour les notifications sur tous les types d'appareils (Android 13+ et iOS)
  FirebaseMessaging.instance.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  /// Update the foreground notification presentation options to allow
  /// heads up notifications on all platforms.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  //check is apple signin is available
  await Utils.checkAppleSignInAvailable();

  try {
    WidgetsFlutterBinding.ensureInitialized();
    Utils.cameras = await availableCameras();
    print(Utils.cameras);
  } on CameraException catch (e) {
    Utils.psPrint(e.toString());
  }

  PsConfig.showLog = true;
  runApp(PSApp());
}

List<Locale> getSupportedLanguages() {
  final List<Locale> localeList = <Locale>[];
  for (final Language lang in PsConfig.psSupportedLanguageList) {
    localeList.add(Locale(lang.languageCode!, lang.countryCode));
  }
  print('Chargement de Langue');
  return localeList;
}

class PSApp extends StatefulWidget {
  @override
  _PSAppState createState() => _PSAppState();
}

class _PSAppState extends State<PSApp> {
  Completer<ThemeData>? themeDataCompleter;
  PsSharedPreferences? psSharedPreferences;
  bool isVpnActive = false;

  @override
  void initState() {
    super.initState();
    _checkVpn();
  }

  Future<void> _checkVpn() async {
    final bool active = await Utils.isVpnActive();
    if (mounted) {
      setState(() {
        isVpnActive = active;
      });
    }
  }

  List<Locale> getSupportedLanguages() {
    final List<Locale> localeList = <Locale>[];
    for (final Language lang in PsConfig.psSupportedLanguageList) {
      localeList.add(Locale(lang.languageCode!, lang.countryCode));
    }
    print('Chargement de Langue');
    return localeList;
  }

  @override
  Widget build(BuildContext context) {
    // init Color
    // PsColors.loadColor(context);
    print('*** ${Utils.convertColorToString(PsColors.primary500)}');
    // Utils.psPrint(EasyLocalization.of(context)!.locale.languageCode);

    return MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<AppLocalization>(
              create: (BuildContext context) {
            return AppLocalization.instance;
          }),
          ChangeNotifierProvider<OrderIdProvider>(
              create: (BuildContext context) {
            return OrderIdProvider.instance;
          }),
          ...providers,
        ],
        child: ThemeManager(
            defaultBrightnessPreference: BrightnessPreference.light,
            data: (Brightness brightness) {
              if (brightness == Brightness.light) {
                return themeData(ThemeData.light());
              } else {
                return themeData(ThemeData.dark());
              }
            },
            themedBuilder: (BuildContext context, ThemeState theme) {
              if (isVpnActive) {
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: const VpnBlockerView(),
                  theme: theme.themeData,
                  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: context.watch<AppLocalization>().supportedLocales,
                  locale: context.watch<AppLocalization>().currentLocale,
                );
              }
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'Mercy Marketplace',
                theme: theme.themeData,
                initialRoute: '/',
                onGenerateRoute: router.generateRoute,
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales:
                    context.watch<AppLocalization>().supportedLocales,
                locale: context.watch<AppLocalization>().currentLocale,
              );
            }));
  }
}
