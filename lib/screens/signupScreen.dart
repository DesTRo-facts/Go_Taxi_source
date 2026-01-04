import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:newproject/controllers/login_controller.dart';
import 'package:newproject/custom_widgets/custom_button.dart';
import 'package:newproject/screens/otp_screen.dart';
import 'package:newproject/screens/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int pageChangeVar = 0;

  LoginScreenController loginScreenController = Get.put(LoginScreenController());

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.5,
              color: Color(0xff4CE5B1),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Image.asset("assets/images/SignupScreen.png"),
              ),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.25),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton(
                                onPressed: () => setState(() => pageChangeVar = 0),
                                child: Text(
                                  "Sign Up",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 25,
                                    color: pageChangeVar == 0 ? Colors.black : Colors.grey,
                                    decoration: pageChangeVar == 0
                                        ? TextDecoration.overline
                                        : TextDecoration.none,
                                    decorationColor: Color(0xff4CE5B1),
                                    decorationThickness: 4,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() => pageChangeVar = 1),
                                child: Text(
                                  "Sign In",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 25,
                                    color: pageChangeVar == 1 ? Colors.black : Colors.grey,
                                    decoration: pageChangeVar == 1
                                        ? TextDecoration.overline
                                        : TextDecoration.none,
                                    decorationColor: Color(0xff4CE5B1),
                                    decorationThickness: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(color: Colors.grey[400], thickness: 0.5),
                          if (pageChangeVar == 0)
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: TextField(
                                    controller: emailController,
                                    decoration: InputDecoration(
                                      hintText: 'name@example.com',
                                      hintStyle: TextStyle(color: Colors.grey),
                                      contentPadding:
                                      EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                      ),
                                    ),
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: TextField(
                                    controller: passwordController,
                                    obscureText: true,
                                    decoration: InputDecoration(
                                      hintText: 'Password',
                                      contentPadding:
                                      EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: TextField(
                                    controller: confirmPasswordController,
                                    obscureText: true,
                                    decoration: InputDecoration(
                                      hintText: 'Confirm Password',
                                      contentPadding:
                                      EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                
                              ],
                            )
                          else
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: TextField(
                                    controller: emailController,
                                    decoration: InputDecoration(
                                      hintText: 'Email',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: TextField(
                                    controller: passwordController,
                                    obscureText: true,
                                    decoration: InputDecoration(
                                      hintText: 'Password',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8),
                            child: SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: pageChangeVar == 0 ? "Sign Up" : "Sign In",
                                onPressed: () async {
                                  final email = emailController.text.trim();
                                  final password = passwordController.text;
                                  final confirmPassword = confirmPasswordController.text;

                                  if (pageChangeVar == 0) {
                                    if (password != confirmPassword) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Passwords do not match.")),
                                      );
                                      return;
                                    }

                                    final signUpSuccess = await loginScreenController.signUpWithEmail(
                                      email: email,
                                      password: password,
                                      context: context,
                                    );

                                    if (signUpSuccess && pageChangeVar == 0) {
                                      setState(() {
                                        pageChangeVar = 1;
                                      });
                                      Get.snackbar("User Created", "Login Again");
                                    }
                                  } else {
                                    final loginSuccess = await loginScreenController.signInWithEmail(
                                      email: email,
                                      password: password,
                                      context: context,
                                    );

                                    if (loginSuccess) {
                                      SharedPreferences prefs = await SharedPreferences.getInstance();
                                      await prefs.setBool('isLoggedIn', true);
                                      Get.to(() => WelcomeScreen());
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            child: SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                text: "Connect with Google",
                                onPressed: () async {
                                  final success = await loginScreenController.signInWithGoogle(context);
                                  if (success) {
                                    SharedPreferences prefs = await SharedPreferences.getInstance();
                                    await prefs.setBool('isLoggedIn', true);
                                    Get.to(() => WelcomeScreen());
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
