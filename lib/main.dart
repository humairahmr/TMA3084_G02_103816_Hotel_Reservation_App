import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hotel_reservation_app/app.dart';
import 'package:hotel_reservation_app/auth/auth_gate.dart';
import 'package:hotel_reservation_app/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await dotenv.load(fileName: '.env', isOptional: true);
  runApp(const HotelApp(home: AuthGate()));
}
