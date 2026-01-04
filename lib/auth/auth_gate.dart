import 'package:flutter/material.dart';
import 'package:newproject/screens/infoScreen_pageview.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/welcome_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: checkLoginStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData && snapshot.data == true) {
          return const WelcomeScreen(); // Navigate to welcome if logged in
        } else {
          return  InfoScreenPageView(); // Navigate to login if not logged in
        }
      },
    );
  }
}
