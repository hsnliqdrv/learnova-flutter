// main.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:learnova/firebase_options.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/models/step_model.dart';
import 'package:learnova/models/task_model.dart';

import 'package:learnova/routes.dart';
import 'package:learnova/screens/global_error_screen.dart';
import 'package:learnova/screens/login_screen.dart';
import 'package:learnova/screens/home_screen.dart';
import 'package:learnova/screens/start_learning_screen.dart';
import 'package:learnova/screens/guide_screen.dart';
import 'package:learnova/screens/roadmap_screen.dart';
import 'package:learnova/screens/tasks_screen.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:learnova/global.dart';
import 'package:learnova/services/services.dart';

import 'package:learnova/constants.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

void initConnectivityListener() {
  Connectivity().onConnectivityChanged.listen((result) {
    isOnline.value = result != ConnectivityResult.none;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  if (kDebugMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return GlobalErrorScreen(details: details);
    };
  }

  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  }

  await Hive.initFlutter();

  Hive.registerAdapter(RoadmapAdapter());
  Hive.registerAdapter(StepModelAdapter());
  Hive.registerAdapter(TaskModelAdapter());

  if (kUseFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (kUseEmulators) {
      // Auth emulator
      FirebaseAuth.instance.useAuthEmulator('localhost', 9099);

      // Functions emulator
      FirebaseFunctions.instance.useFunctionsEmulator('localhost', 5001);

      FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    }

    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? AndroidPlayIntegrityProvider()
          : AndroidDebugProvider(
              debugToken: dotenv.env['FIREBASE_DEBUG_TOKEN']!),
      providerApple:
          kReleaseMode ? AppleAppAttestProvider() : AppleDebugProvider(),
      providerWeb:
          ReCaptchaV3Provider(dotenv.env['RECAPTCHAV3_SITE_KEY']!),
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LearNova',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      builder: (context, child) {
        // 'child' is the widget tree for the screen currently being navigated to
        // (either 'home' or one of the screens from 'routes').
        // We wrap that entire screen with SafeArea.
        return SafeArea(
          // Ensure the child is not null (it won't be in this context)
          child: child!,
        );
      },
      home: const AuthGate(),
      routes: {
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.home: (context) => const HomeScreen(),
        AppRoutes.start: (context) => const StartLearningScreen(),
        AppRoutes.guide: (context) => const UserGuide(),
        AppRoutes.roadmap: (context) => const RoadmapScreen(),
        AppRoutes.tasks: (context) => const TasksScreen(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (kUseFirebase) {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // While waiting for auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user != null) {
            // If user is signed in, return the new service initialization wrapper
            return const ServiceInitializer();
          }

          // Otherwise → go to Login
          return const LoginScreen();
        },
      );
    } else {
      return const ServiceInitializer();
    }
  }
}

// NEW WIDGET: ServiceInitializer
class ServiceInitializer extends StatefulWidget {
  const ServiceInitializer({super.key});

  @override
  State<ServiceInitializer> createState() => _ServiceInitializerState();
}

class _ServiceInitializerState extends State<ServiceInitializer> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    // Initialize the future ONCE when the widget is first created
    _initFuture = initializeServices();
  }

  // Add this to handle Hot Reload specifically
  @override
  void reassemble() {
    super.reassemble();
    // This runs during Hot Reload.
    // We re-check services to ensure Hive boxes haven't been lost/reset.
    initializeServices();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text("Loading services..."),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          // This will help you see exactly why Hive is failing on reload
          debugPrint("Service Init Error: ${snapshot.error}");
          debugPrint("Stack Trace: ${snapshot.stackTrace}");
          return Scaffold(
            body: Center(child: Text("Something went wrong.")),
          );
        }

        return const HomeScreen();
      },
    );
  }
}

