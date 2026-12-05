import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/litm_logo.dart';

class CityPromptScreen extends StatefulWidget {
  final User user;
  const CityPromptScreen({super.key, required this.user});

  @override
  State<CityPromptScreen> createState() => _CityPromptScreenState();
}

class _CityPromptScreenState extends State<CityPromptScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  String? _selectedCity;
  bool _isSaving = false;

  Future<void> _saveCity() async {
    if (!_formKey.currentState!.validate() || _selectedCity == null) return;

    setState(() => _isSaving = true);
    try {
      await _firestoreService.saveUserCity(
        widget.user.uid,
        _selectedCity!,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save city: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = (widget.user.displayName ?? 'there').split(' ').first;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: LitmBrandHeader()),
                      const SizedBox(height: 24),
                      Text(
                        'Welcome, $firstName!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: LitmTheme.ink,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select a supported city to explore nearby gatherings',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: LitmTheme.mutedInk,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<String>(
                        value: _selectedCity,
                        decoration: const InputDecoration(
                          labelText: 'Select Your City',
                          prefixIcon: Icon(Icons.location_on_rounded),
                        ),
                        items: FirestoreService.supportedCities.map((city) {
                          return DropdownMenuItem<String>(
                            value: city,
                            child: Text(city),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedCity = val),
                        validator: (val) =>
                            val == null ? 'Please select a city' : null,
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _isSaving ? null : _saveCity,
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Continue to Events'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
