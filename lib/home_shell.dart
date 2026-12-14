import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/gemini/gemini_page.dart';
import 'package:hotel_reservation_app/hotel_map/hotel_map_screen.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

/// The signed-in app: Book, Hotels map, Ask Gemini and Account tabs.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.email,
    required this.onSignOut,
    this.pages,
  });

  final String email;
  final Future<void> Function() onSignOut;

  /// Tests pass light pages; the app builds the real ones.
  final List<Widget>? pages;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final List<Widget> _pages = widget.pages ??
      [
        BookingFormPage(onReserve: FirestoreService().saveReservation),
        const HotelMapScreen(),
        const GeminiPage(),
      ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      ..._pages,
      AccountPage(email: widget.email, onSignOut: widget.onSignOut),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.edit_calendar), label: 'Book', tooltip: 'Book a room'),
          NavigationDestination(
              icon: Icon(Icons.map), label: 'Hotels', tooltip: 'Hotels on the map'),
          NavigationDestination(
              icon: Icon(Icons.auto_awesome),
              label: 'Ask Gemini',
              tooltip: 'Ask Gemini a question'),
          NavigationDestination(
              icon: Icon(Icons.person), label: 'Account', tooltip: 'Your account'),
        ],
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.email, required this.onSignOut});

  final String email;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.account_circle, size: 72, color: scheme.primary),
            const SizedBox(height: 12),
            Text('Signed in as',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge),
            Text(email,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            Tooltip(
              message: 'Sign out of the app',
              child: OutlinedButton.icon(
                onPressed: onSignOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
