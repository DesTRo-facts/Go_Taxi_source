// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:newproject/controllers/login_controller.dart';
// import 'package:newproject/screens/home_screen.dart';
// import 'package:newproject/screens/welcome_screen.dart';
// import 'package:pin_code_fields/pin_code_fields.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class OtpScreen extends StatelessWidget {
//   const OtpScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//
//     return GetBuilder<LoginScreenController>(
//       builder: (controller) {
//         return Scaffold(
//           backgroundColor: Colors.white,
//           body: Column(
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
//                 decoration: const BoxDecoration(
//                   color: Color(0xFF4EE1B1),
//                   borderRadius: BorderRadius.only(
//                     bottomLeft: Radius.circular(30),
//                     bottomRight: Radius.circular(30),
//                   ),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: const [
//                     Icon(Icons.arrow_back, color: Colors.white),
//                     SizedBox(height: 16),
//                     Text(
//                       'Phone Verification',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 26,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 6),
//                     Text(
//                       'Enter your OTP code here',
//                       style: TextStyle(
//                         color: Colors.white70,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 50),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 48),
//                 child: PinCodeTextField(
//                   controller: controller.otpController,
//                   appContext: context,
//                   length: 6,
//                   obscureText: false,
//                   animationType: AnimationType.scale,
//                   keyboardType: TextInputType.number,
//                   cursorColor: Colors.black,
//                   pinTheme: PinTheme(
//                     shape: PinCodeFieldShape.underline,
//                     fieldHeight: 50,
//                     fieldWidth: 40,
//                     activeFillColor: Colors.transparent,
//                     selectedFillColor: Colors.transparent,
//                     inactiveFillColor: Colors.transparent,
//                     activeColor: Colors.grey,
//                     selectedColor: Colors.teal,
//                     inactiveColor: Colors.grey,
//                   ),
//                   animationDuration: const Duration(milliseconds: 300),
//                   enableActiveFill: false,
//                   onChanged: (_) {},
//                 ),
//               ),
//               const SizedBox(height: 30),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 48),
//                 child: SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: () async {
//                       if (controller.otpController.text == controller.generatedOtp) {
//                         Get.snackbar("Success", "OTP Verified");
//                         SharedPreferences prefs = await SharedPreferences.getInstance();
//                         await prefs.setBool('isLoggedIn', true);
//                         Get.to(()=>WelcomeScreen());
//                       } else {
//                         Get.snackbar("Error", "Invalid OTP");
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF4EE1B1),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text(
//                       "Verify Now",
//                       style: TextStyle(fontSize: 16, color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
