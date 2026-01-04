import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:newproject/screens/driver_homescreen.dart';
import 'package:newproject/screens/driver_registration_screen.dart';


class DriverNavigationFilter extends StatelessWidget {
  const DriverNavigationFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: checkDriverExists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Scaffold(
            body: Center(child: Text('Error occurred')),
          );
        }

        final exists = snapshot.data as bool;

        // Navigate based on result
        return exists ? const DriverHomeScreen() : const DriverRegistrationScreen();
      },
    );
  }

  Future<bool> checkDriverExists() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    final doc = await FirebaseFirestore.instance.collection('drivers').doc(uid).get();
    return doc.exists;
  }
}
