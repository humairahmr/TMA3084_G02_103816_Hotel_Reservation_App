import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/reservation.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';
import 'package:hotel_reservation_app/validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.onReserve});

  /// Saves the booking (Firestore in the app). Null keeps the Lab 06
  /// behaviour, which the widget tests use.
  final Future<void> Function(Reservation reservation)? onReserve;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;
  String? _dateError;
  String? _policyError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final save = widget.onReserve;
    if (save != null) {
      try {
        await save(Reservation(
          guestName: guest,
          phone: _phoneController.text.trim(),
          checkIn: _checkIn!,
          guests: _guests.round(),
          room: _room,
          breakfast: _breakfast,
        ));
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the booking. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (!mounted) return;
    }
    final checkInText =
        MaterialLocalizations.of(context).formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  // VISUAL CHANGE 3: rounded, filled fields with a leading icon
  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final errorStyle = TextStyle(color: scheme.error, fontSize: 12);
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Room'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // VISUAL CHANGE 2: gradient welcome banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.hotel, size: 40, color: scheme.onPrimary),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Plan your stay',
                            style: textTheme.titleLarge?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Fill in your details to hold a room.',
                            style: textTheme.bodyMedium
                                ?.copyWith(color: scheme.onPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: _decoration('Guest name', Icons.person),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Phone number', Icons.phone),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  checkIn == null
                      ? 'Choose check-in date'
                      : MaterialLocalizations.of(context)
                          .formatShortDate(checkIn),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.group),
                  const SizedBox(width: 8),
                  // ANIMATION 1: guest count pops in with a scale animation
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Text(
                      'Guests: ${_guests.round()}',
                      key: ValueKey<int>(_guests.round()),
                      style: textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                label: _guests.round().toString(),
                onChanged: (double value) => setState(() => _guests = value),
              ),
              SegmentedButton<RoomPreference>(
                segments: const [
                  ButtonSegment<RoomPreference>(
                    value: RoomPreference.single,
                    label: Text('Single'),
                    icon: Icon(Icons.single_bed),
                  ),
                  ButtonSegment<RoomPreference>(
                    value: RoomPreference.double,
                    label: Text('Double'),
                    icon: Icon(Icons.bed),
                  ),
                  ButtonSegment<RoomPreference>(
                    value: RoomPreference.family,
                    label: Text('Family'),
                    icon: Icon(Icons.family_restroom),
                  ),
                ],
                selected: {_room},
                onSelectionChanged: (Set<RoomPreference> next) =>
                    setState(() => _room = next.first),
              ),
              const SizedBox(height: 16),
              // ANIMATION 2: breakfast card changes colour when switched on
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: _breakfast
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _breakfast ? scheme.primary : scheme.outlineVariant,
                  ),
                ),
               child: Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile(
                      title: const Text('Include breakfast'),
                      subtitle: const Text('Added to each night of the stay'),
                      value: _breakfast,
                      onChanged: (bool value) => setState(() => _breakfast = value),
                    ),
                  ),
                ),
              CheckboxListTile(
                title: const Text('I accept the hotel policy'),
                value: _accepted,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),
              if (policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(policyError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_circle),
                label: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
