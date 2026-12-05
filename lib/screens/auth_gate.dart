import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'city_prompt_screen.dart';
import 'events_home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _firestoreService = FirestoreService();
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
    // idTokenChanges fires immediately on Web for login, logout, and account deletion
    _authStream = FirebaseAuth.instance.idTokenChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot>(
          key: ValueKey(user.uid),
          stream: _firestoreService.streamUserProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting &&
                !profileSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final data = profileSnapshot.data?.data() as Map<String, dynamic>?;
            final city = data?['city'] as String?;

            if (city == null || city.trim().isEmpty) {
              return CityPromptScreen(user: user);
            }

            return EventsHomeScreen(
              user: user,
              city: city,
              rsvpedIds: List<String>.from(data?['rsvps'] ?? []),
            );
          },
        );
      },
    );
  }
}