import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tma3084_g02_103158_hotel_reservation_app/map_screen.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'validators.dart';
import 'ai_chatbot.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.saveReservation});

  final Future<void> Function(Map<String, dynamic> data)? saveReservation;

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

  Future<void> _saveReservation() async {
    final data = <String, dynamic>{
      'guestName': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'checkIn': Timestamp.fromDate(_checkIn!),
      'guests': _guests.round(),
      'roomType': _room.name,
      'breakfast': _breakfast,
    };

    final custom = widget.saveReservation;
    if (custom != null) {
      await custom(data);
      return;
    }

    await FirebaseFirestore.instance.collection('reservations').add({
      ...data,
      'userID': FirebaseAuth.instance.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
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

    try {
      await _saveReservation();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save booking for $e')));
      return;
    }
    if (!mounted) return;
    final guest = _nameController.text.trim();
    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

    // Animation 2
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
          ),

        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slide = Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic));

          return SlideTransition(
            position: animation.drive(slide),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;
    final scheme = Theme.of(context).colorScheme;
    const cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    );

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 215, 190, 231),
      appBar: AppBar(
        title: const Text('Book a Room'),
        actions: [
          // Map Icon Button
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Map',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapScreen()),
            ),
          ),

    // Gemini Icon Button
    IconButton(
    icon: const Icon(Icons.auto_awesome),
    tooltip: 'Ask Gemini',
    onPressed: () => Navigator.push(
      context,
    MaterialPageRoute(builder: (_) => const AIScreen()),
  ),
),

    // Sign up Icon Button
    IconButton(
      icon: const Icon(Icons.person_add),
      tooltip: 'Sign up',
      onPressed: () => Navigator.pushNamed(context, 'signup'),
    ),
  ],
),
    body: Form(
    key: _formKey,
    autovalidateMode: AutovalidateMode.onUserInteraction,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

  // Visual Change 2
  Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(16),
    gradient: LinearGradient(
    colors: [
    const Color.fromARGB(255, 8, 30, 11),
    const Color.fromARGB(255, 41, 6, 42),
    ],
  ),
),
    child: Row(
    children: [
    Icon(Icons.hotel, size: 40, color: scheme.onPrimary),
      const SizedBox(width: 16),
      Expanded(
        child: Text('Your stay starts here',
        style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(color: scheme.onPrimary),
        ),
      ),
    ],
  ),
),
      const SizedBox(height: 16),

  // Visual Change 3
  Card(
  shape: cardShape,
  child: Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    children: [

  // Visual Change 4
  TextFormField(
    controller: _nameController,
    decoration: const InputDecoration(
    labelText: 'Guest name',
    prefixIcon: Icon(Icons.person),
  ),
    validator: validateName,
  ),
  const SizedBox(height: 16),
  TextFormField(
    controller: _phoneController,
    keyboardType: TextInputType.phone,
    decoration: const InputDecoration(
    labelText: 'Phone number',
    prefixIcon: Icon(Icons.phone),
  ),
    validator: validatePhone,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                shape: cardShape,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      if (dateError != null) _FadeInError(message: dateError),
                      const SizedBox(height: 16),

                      // Animation 2
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Text(
                          'Guests: ${_guests.round()}',
                          key: ValueKey<int>(_guests.round()),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Slider(
                        value: _guests,
                        min: 1,
                        max: 6,
                        divisions: 5,
                        label: _guests.round().toString(),
                        onChanged: (double v) => setState(() => _guests = v),
                      ),
                      SegmentedButton<RoomPreference>(
                        style: SegmentedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                          selectedBackgroundColor: const Color.fromARGB(
                            255,
                            191,
                            146,
                            233,
                          ),
                          selectedForegroundColor: const Color.fromARGB(
                            255,
                            0,
                            0,
                            0,
                          ),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: RoomPreference.single,
                            label: Text('Single'),
                          ),
                          ButtonSegment(
                            value: RoomPreference.double,
                            label: Text('Double'),
                          ),
                          ButtonSegment(
                            value: RoomPreference.family,
                            label: Text('Family'),
                          ),
                        ],
                        selected: {_room},
                        onSelectionChanged: (Set<RoomPreference> s) =>
                            setState(() => _room = s.first),
                      ),
                      SwitchListTile(
                        title: const Text('Include breakfast'),
                        value: _breakfast,
                        onChanged: (bool v) => setState(() => _breakfast = v),
                      ),
                      CheckboxListTile(
                        title: const Text('I accept the hotel policies'),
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
                        _FadeInError(message: policyError),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _submit,
                child: const Text('Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Animation 1
class _FadeInError extends StatelessWidget {
  const _FadeInError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) => Opacity(opacity: value, child: child),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, left: 12),
        child: Text(
          message,
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
