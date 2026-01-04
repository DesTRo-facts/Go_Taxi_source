import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreenController extends GetxController{
  final FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController phoneController = TextEditingController();
  TextEditingController otpController = TextEditingController();

  Future<bool> signInWithGoogle(BuildContext context) async {
    try {
      // Configure GoogleSignIn with proper scopes
      // For Android, the configuration is automatically read from google-services.json
      // For iOS, we may need to configure serverClientId, but it's optional for basic sign-in
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email', 'profile'],
      );

      // Attempt to sign in
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      // Check if user cancelled the sign-in
      if (googleUser == null) {
        // User cancelled the sign-in
        return false;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      // Check if sign-in was successful
      if (userCredential.user != null) {
        return true;
      } else {
        return false;
      }
    } on FirebaseAuthException catch (e) {
      // Handle Firebase authentication errors
      String errorMessage = 'An error occurred during Google sign-in.';
      
      switch (e.code) {
        case 'account-exists-with-different-credential':
          errorMessage = 'An account already exists with a different sign-in method.';
          break;
        case 'invalid-credential':
          errorMessage = 'The credential received is invalid.';
          break;
        case 'operation-not-allowed':
          errorMessage = 'Google sign-in is not enabled.';
          break;
        case 'user-disabled':
          errorMessage = 'This user account has been disabled.';
          break;
        case 'user-not-found':
          errorMessage = 'No user found for this account.';
          break;
        default:
          errorMessage = e.message ?? 'An error occurred during Google sign-in.';
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Google Sign-In Error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      // Handle other errors
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sign in with Google: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Google Sign-In Exception: $e');
      return false;
    }
  }

  Future<void> signOut() async {
    final user = FirebaseAuth.instance.currentUser;

    // Check provider and sign out from Google if needed
    for (var info in user?.providerData ?? []) {
      if (info.providerId == 'google.com') {
        final GoogleSignIn googleSignIn = GoogleSignIn();
        await googleSignIn.signOut();
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', false);
      }
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await FirebaseAuth.instance.signOut();
  }



  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      // Attempt to sign up the user
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // Return true if sign-up is successful
      return true;
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred. Please try again later.';

      // Handle specific FirebaseAuth exceptions
      if (e.code == 'email-already-in-use') {
        message = 'This email is already in use.';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email format.';
      } else if (e.code == 'weak-password') {
        message = 'Password should be at least 6 characters.';
      }

      // Show the error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      // Return false if there was an error
      return false;
    } catch (e) {
      // Handle unexpected errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );

      return false;  // Return false for other unexpected errors
    }
  }
  Future<bool> signInWithEmail({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Successfully logged in
      return true;
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred. Please try again later.';

      // Handle specific FirebaseAuth exceptions
      if (e.code == 'user-not-found') {
        message = 'No user found for this email.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email format.';
      }

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      return false; // Return false if there's an error
    } catch (e) {
      // Handle unexpected errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
      return false; // Return false for other unexpected errors
    }
  }
  // String? generatedOtp;
  //
  // // Send OTP via BrandedSMS.pk
  // Future<void> sendOtp(String phoneNumber) async {
  //   final email = "noor.ul.haq.ibex@gmail.com";
  //   final key = "05d4e78e7911a427a54c93baaf1118667f";
  //   final mask = "8594";
  //   final to = phoneNumber; // Should be in format like "923001234567"
  //
  //   // Generate 6-digit OTP
  //   final otp = (Random().nextInt(900000) + 100000).toString();
  //   generatedOtp = otp;
  //
  //   final message = "Your OTP for GoTaxi App is : $otp . For any issues, contact 03444317624.";
  //
  //   final url = Uri.parse("https://secure.h3techs.com/sms/api/send");
  //
  //   final body = {
  //     'email': email,
  //     'key': key,
  //     'mask': mask,
  //     'to': to,
  //     'message': message,
  //   };
  //
  //   try {
  //     final response = await http.post(url, body: body);
  //     if (response.statusCode == 200) {
  //       Get.snackbar("OTP Sent", "Please check your phone.");
  //     } else {
  //       Get.snackbar("Error", "Failed to send OTP. Code: ${response.statusCode}");
  //     }
  //   } catch (e) {
  //     Get.snackbar("Exception", "Failed to send OTP: $e");
  //   }
  // }
   String? generatedOtp;

  Future<bool> sendOtp(String phoneNumber) async {
    // 1. Configuration
    const url = "https://lifetimesms.com/plain";
    const apiToken = "6e86937fde2476799d4911953e72e4a21b793410274";
    const apiSecret = "myapisecret";
    const from = "Brand"; // Use "Test" or "Info" if your brand isn't approved yet

    // 2. Generate OTP
    final otp = (Random().nextInt(900000) + 100000).toString();
    final message = "Your OTP for GoTaxi App is: $otp";

    try {
      // 3. The Request
      // Note: LifetimeSMS expects form-data, so we do not use jsonEncode
      final response = await http.post(
        Uri.parse(url),
        body: {
          "api_token": apiToken,
          "api_secret": apiSecret,
          "to": phoneNumber, // Ensure format is 923xxxxxxxxx
          "from": from,
          "message": message,
        },
      ).timeout(const Duration(seconds: 30));

      // 4. Handle Response
      print("STATUS: ${response.statusCode}");
      print("RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        // LifetimeSMS usually returns a plain string status or JSON
        // If it returns "OK" or a success code, return true
        return response.body.contains("OK") || response.body.contains("success");
      } else {
        print("Failed to send SMS: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Connection Error: $e");
      return false;
    }
  }

}
