import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';

void main() => runApp(const HotelApp());

class HotelApp extends StatelessWidget {
  const HotelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // VISUAL CHANGE 1: new pink colour scheme (original used deep purple)
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
      ),
      home: const BookingFormPage(),
    );
  }
}
