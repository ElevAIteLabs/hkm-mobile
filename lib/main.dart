import 'dart:convert';
import 'dart:io';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hkmcommunity.app/screens/feed_details_screen/feed_details_page.dart';
import 'package:hkmcommunity.app/screens/homePage/home_page.dart';
import 'package:hkmcommunity.app/screens/signUp/signupGoogle_page.dart';
import 'package:hkmcommunity.app/screens/signUp/otpScreen/otp_screen.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/DevotionalSelfieScreen.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/SpiritualFamily.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/basic_details.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/skills&hobbies_page.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'api_service/user_api_service.dart';
import 'app_force_update.dart';
import 'bottom_navigation_bar/bottom_navigation_bar.dart';
import 'change_language/language_selection_page.dart';
import 'connectvity/connectvity_service.dart';
import 'globla_function/globalFunctions.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:lottie/lottie.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:version/version.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/review_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Firebase background handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  String? title = message.notification?.title ?? message.data['title'];
  String? body = message.notification?.body ?? message.data['body'];

  await _displayNotification(title ?? 'No Title', body ?? 'No Body');
}

// Local notification display
Future<void> _displayNotification(String title, String body) async {
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  const androidDetails = AndroidNotificationDetails(
    'default_channel_id',
    'Default Channel',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    icon: '@mipmap/ic_launcher',
  );

  const platformDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(0, title, body, platformDetails);
}

/// Splash widget that shows the splash image for 1s, then shows a loading
/// indicator on top of the same splash background.
class SplashSequence extends StatefulWidget {
  const SplashSequence({Key? key}) : super(key: key);

  @override
  State<SplashSequence> createState() => _SplashSequenceState();
}

class _SplashSequenceState extends State<SplashSequence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Center(
      child: Lottie.asset(
        'assets/Lottie/HKM-Icon.json',
        controller: _controller,
        width: size.width * 0.45,
        height: size.height * 0.45,
        fit: BoxFit.contain,
        onLoaded: (composition) {
          // Play once and hold the final frame so it remains stable
          _controller.duration = composition.duration;
          _controller.forward().whenComplete(() {
            _controller.value = 1.0;
            _controller.stop(canceled: false);
            if (mounted) setState(() => _isCompleted = true);
          });
        },
      ),
    );
  }
}

Future<void> _handleMessageNavigation(RemoteMessage message) async {
  final data = message.data;
  String? key = data['key'];
  String? customValue = data['customValue'];

  if (key == 'comment' && customValue != null) {
    int? feedId = int.tryParse(customValue);
    if (feedId != null) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => FeedDetailsScreen(feedId: feedId),
        ),
      );
    }
  }
}
// Fixed version of checkForceUpdateStatus function

// Updated checkForceUpdateStatus function with platform-specific handling
Future<Map<String, dynamic>> checkForceUpdateStatus() async {
  final remoteConfig = FirebaseRemoteConfig.instance;

  await remoteConfig.setConfigSettings(RemoteConfigSettings(
    fetchTimeout: const Duration(seconds: 10),
    minimumFetchInterval: const Duration(seconds: 0), // for testing
  ));

  bool activated = await remoteConfig.fetchAndActivate();
  print('Remote Config activated: $activated');

  try {
    final configString = remoteConfig.getString('app_update_config');
    print("Config string from Remote Config: $configString");

    // Check if configString is empty or null
    if (configString.isEmpty) {
      print('Config string is empty');
      return {
        "required": false,
        "url": '',
      };
    }

    final Map<String, dynamic> config = json.decode(configString);

    // Platform-specific version and URL handling
    String? minVersionStr;
    String updateUrl;

    if (Platform.isIOS) {
      minVersionStr = config['IosVersion'] as String?;
      updateUrl = config['iosLink'] ?? '';
      print('iOS platform detected');
    } else if (Platform.isAndroid) {
      minVersionStr = config['Version'] as String?;
      updateUrl = config['playlink'] ?? '';
      print('Android platform detected');
    } else {
      print('Unsupported platform');
      return {
        "required": false,
        "url": '',
      };
    }

    final bool forceUpdate = config['force_update'] ?? false;

    if (minVersionStr == null) {
      print('Version field is null in remote config for current platform');
      return {
        "required": false,
        "url": updateUrl,
      };
    }

    final packageInfo = await PackageInfo.fromPlatform();
    final String currentVersionStr =
        "${packageInfo.version}+${packageInfo.buildNumber}";

    print("Current version string: $currentVersionStr");
    print('Min required version string: $minVersionStr');
    print('Update URL: $updateUrl');
    print('Platform: ${Platform.isIOS ? 'iOS' : 'Android'}');

    // Custom version comparison including build number
    final forceUpdateRequired =
        forceUpdate && _compareVersions(currentVersionStr, minVersionStr);

    print('Current version: $currentVersionStr');
    print('Min required version: $minVersionStr');
    print('Force update flag from remote config: $forceUpdate');
    print('Force update required: $forceUpdateRequired');

    return {
      "required": forceUpdateRequired,
      "url": updateUrl,
    };
  } catch (e) {
    print('Remote config error: $e');
    return {
      "required": false,
      "url": '',
    };
  }
}

bool _compareVersions(String currentVersion, String requiredVersion) {
  try {
    // Parse current version (e.g., "1.0.0+8")
    List<String> currentParts = currentVersion.split('+');
    String currentVersionPart = currentParts[0]; // "1.0.0"
    int currentBuildNumber = int.parse(currentParts[1]); // 8

    // Parse required version (e.g., "1.0.0+9")
    List<String> requiredParts = requiredVersion.split('+');
    String requiredVersionPart = requiredParts[0]; // "1.0.0"
    int requiredBuildNumber = int.parse(requiredParts[1]); // 9

    // First compare semantic versions
    Version currentSemVer = Version.parse(currentVersionPart);
    Version requiredSemVer = Version.parse(requiredVersionPart);

    if (currentSemVer < requiredSemVer) {
      return true; // Update required
    } else if (currentSemVer > requiredSemVer) {
      return false; // Current version is newer
    } else {
      // Same semantic version, compare build numbers
      return currentBuildNumber < requiredBuildNumber;
    }
  } catch (e) {
    print('Error comparing versions: $e');
    return false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Check if force update is required BEFORE app init
  final updateStatus = await checkForceUpdateStatus();
  final forceUpdate = updateStatus["required"] as bool? ?? false;
  final updateUrl = updateStatus["url"] as String? ?? '';
  PaintingBinding.instance.imageCache.maximumSize = 1000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 200 << 20;

  if (forceUpdate) {
    runApp(MaterialApp(
      home: ForceUpdateScreen(updateUrl: updateUrl.toString()),
      debugShowCheckedModeBanner: false,
    ));
    return; // stop further execution
  }

  // Continue with normal app initialization...

  // Initialize notifications
  const androidInitSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInitSettings);
  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  await flutterLocalNotificationsPlugin.initialize(initSettings);
  // Request notification permission
  NotificationSettings settings =
      await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  print('User granted permission: ${settings.authorizationStatus}');

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print("Foreground message: ${message.data}");
    String? title = message.notification?.title ?? message.data['title'];
    String? body = message.notification?.body ?? message.data['body'];
    _displayNotification(title ?? 'No Title', body ?? 'No Body');
  });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    _handleMessageNavigation(message);
  });

  RemoteMessage? initialMessage =
      await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null) {
    _handleMessageNavigation(initialMessage);
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  print('User granted permission: ${settings.authorizationStatus}');

// 🔑 GET FCM TOKEN
  String? fcmToken = await FirebaseMessaging.instance.getToken();
  print('🔥 FCM TOKEN: $fcmToken');

  FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
    print('🔄 NEW FCM TOKEN: $newToken');
  });

  SharedPreferences prefs = await SharedPreferences.getInstance();
  await ReviewService.initAndIncrementSession();
  await prefs.remove('index');
  await prefs.remove('deliveryType');

  String? token = prefs.getString('auth_token');
  Map<String, dynamic>? userData;
  String checkAuth = '';

  if (token != null && token.isNotEmpty) {
    try {
      var response = await UserAPI().checkApi(token);
      print("auth_token >>> $token");
      print("API response: $response");

      if (response != null && response['success'] == true) {
        userData = response['user'];
        checkAuth = '1';
      } else {
        checkAuth = '';
        await prefs.remove('auth_token');
      }
    } catch (e) {
      checkAuth = '';
      await prefs.remove('auth_token');
      print("Token check error: $e");
    }
  } else {
    checkAuth = '';
    await prefs.remove('auth_token');
  }

  final langCode = prefs.getString('selected_language') ?? 'te';
  print("userData >>>> $userData");
  print("langCode >>>> $langCode");

  runApp(EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('te')],
    path: 'assets/translations',
    fallbackLocale: Locale(langCode),
    startLocale: Locale(langCode),
    child: MyApp(userData: userData),
  ));
}

class MyApp extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final String? languagecode;

  const MyApp({Key? key, this.userData, this.languagecode}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ConnectivityService _connectivityService = ConnectivityService();

  @override
  void initState() {
    super.initState();
    // Initialize connectivity service when app starts
    _connectivityService.initialize();
  }

  @override
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          title: 'Hare Krishna Community',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            scaffoldBackgroundColor: Colors.white,
            fontFamily: 'Roboto',
            appBarTheme: AppBarTheme(
              color: Colors.white,
              shadowColor: Colors.grey.withOpacity(0.5),
            ),
            primaryColor: Colors.blue,
            pageTransitionsTheme: PageTransitionsTheme(
              builders: {
                TargetPlatform.android: CustomPageTransitionBuilder(),
              },
            ),
            colorScheme: ColorScheme.fromSwatch().copyWith(
              primary: Colors.blue,
              secondary: Colors.green,
            ),
          ),
          home: AnimatedSplashScreen(
            duration: 1500,
            backgroundColor: Colors.white,
            splashIconSize: double.infinity,
            // custom splash that shows the image for 1s then displays a loader
            splash: const SplashSequence(),
            // main.dart (inside AnimatedSplashScreen)
            nextScreen: widget.userData == null
                ? LanguageSelectionScreen(fromHomePage: false)
                : getNextScreen(widget.userData!),

            splashTransition: SplashTransition.fadeTransition,
          ),
        );
      },
    );
  }

  Widget getNextScreen(Map<String, dynamic> userData) {
    final checks = [
      ('is_otp_verified', () => SignupgooglePage()),
      ('is_basic_details_added', () => const BasicDetailsScreen()),
      ('is_department_added', () => const SpiritualFamilyScreen()),
      // ('is_skills_added', () => SkillsHobbiesScreen()), // Uncomment if needed
      // ('is_profile_image_added', () => DevotionalSelfieScreen()),
    ];

    for (final (key, screenBuilder) in checks) {
      if (!userData.containsKey(key) || userData[key] == false) {
        return screenBuilder();
      }
    }

    return const BottomNavigation();
  }
}

class CustomPageTransitionBuilder extends PageTransitionsBuilder {
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final offsetTween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero);
    final fadeTween = Tween(begin: 0.0, end: 1.0);

    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOut,
    );

    return SlideTransition(
      position: curvedAnimation.drive(offsetTween),
      child: FadeTransition(
        opacity: curvedAnimation.drive(fadeTween),
        child: child,
      ),
    );
  }
}
