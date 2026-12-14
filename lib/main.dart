import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/auth/auth_gate.dart';
import 'package:hotel_reservation_app/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _startAppCheck();
  runApp(const HotelApp(home: AuthGate()));
}

/// Firebase AI Logic (Gemini) only answers apps that pass App Check.
/// Debug builds on the emulator use a debug token from .env
/// (APP_CHECK_DEBUG_TOKEN) that is registered in the Firebase console.
/// Release builds use Play Integrity.
Future<void> _startAppCheck() async {
  final debugToken =
      dotenv.isInitialized ? dotenv.maybeGet('APP_CHECK_DEBUG_TOKEN') : null;
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : AndroidDebugProvider(debugToken: debugToken),
    );
  } catch (e) {
    debugPrint('App Check could not start: $e');
  }
}
