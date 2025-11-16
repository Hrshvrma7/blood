import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'donor_registration_screen.dart';
import 'home_screen.dart';
import 'package:axeblood/colors.dart';
// TODO: Import or create an EmailRegistrationScreen
// import 'email_registration_screen.dart';

class GoogleSignInScreen extends StatefulWidget {
  const GoogleSignInScreen({super.key});

  @override
  State<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends State<GoogleSignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String getClientId() {
    if (kIsWeb) {
      return "1055402649069-gd4gf5rkjktglq9buciofkglaugg64cn.apps.googleusercontent.com"; // Web
    } else if (Platform.isAndroid) {
      return "1055402649069-fbgc59u27j5feplaght67i3o5t2veoir.apps.googleusercontent.com"; // Android
    } else if (Platform.isIOS) {
      return "1055402649069-pub5gu0dkvvsrlnjt1l0gd0kon2kkti7.apps.googleusercontent.com"; // iOS
    } else {
      throw UnsupportedError("Unsupported platform for Google Sign-In");
    }
  }

  Future<void> _handleSuccessfulSignIn(User user) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection("donors")
        .doc(user.uid)
        .get();

    if (mounted) {
      if (doc.exists) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => DonorRegistrationScreen(user: user)),
        );
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn(
        clientId: getClientId(),
      ).signIn();

      if (googleUser == null) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      User? user = userCred.user;

      if (user != null) {
        await _handleSuccessfulSignIn(user);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Google Sign-In Error: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signInWithEmailAndPassword() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email and password cannot be empty.")),
        );
      }
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      // Attempt to sign in first
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      User? user = userCredential.user;
      if (user != null) {
        await _handleSuccessfulSignIn(user);
      }
    } on FirebaseAuthException catch (e) {
      // If sign-in fails, check if it's due to user not found or invalid credentials, then try to create account
      if (e.code == 'user-not-found' || e.code == 'invalid-credential' || e.code == 'INVALID_LOGIN_CREDENTIALS') {
        try {
          // Attempt to create a new user (sign up)
          UserCredential newUserCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );
          User? newUser = newUserCredential.user;
          if (newUser != null) {
            // New user created, proceed to donor registration or home
            await _handleSuccessfulSignIn(newUser);
          }
        } on FirebaseAuthException catch (signUpException) {
          // Handle errors during the account creation attempt
          if (mounted) {
            String errorMessage = "Sign-up failed.";
            if (signUpException.code == 'email-already-in-use') {
              errorMessage = 'This email is already registered, possibly with Google Sign-In. Please try signing in with Google, or use a different email to create a new account.';
            } else if (signUpException.code == 'weak-password') {
              errorMessage = 'The password provided is too weak.';
            } else if (signUpException.code == 'invalid-email') {
              errorMessage = 'The email address is not valid for sign-up.';
            } else {
              errorMessage = signUpException.message ?? errorMessage;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(errorMessage)),
            );
          }
        } catch (signUpError) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("An unexpected error occurred during sign-up: $signUpError")),
            );
          }
        }
      } else {
        // Handle other FirebaseAuthExceptions for the initial sign-in attempt
        if (mounted) {
          String errorMessage = "Sign-in failed.";
          if (e.code == 'wrong-password') {
            errorMessage = 'Wrong password provided for that user.';
          } else if (e.code == 'invalid-email') {
            errorMessage = 'The email address is not valid for sign-in.';
          } else {
            errorMessage = e.message ?? errorMessage;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage)),
          );
        }
      }
    } catch (e) {
      // Catch any other generic errors during sign-in attempt
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An unexpected error occurred: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _continueAsGuest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Start Your Journey",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Sign in to continue to Axeblood",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  labelStyle: TextStyle(color: AppColors.lightPrimary),
                  hintText: "Enter your email",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email, color: AppColors.lightPrimary),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  labelStyle: TextStyle(color: AppColors.lightPrimary),
                  hintText: "Enter your password",
                  hintStyle: TextStyle(color: Colors.grey),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock, color: AppColors.lightPrimary),
                ),
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _signInWithEmailAndPassword,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      child: const Text("Sign in with Email"),
                    ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(child: Divider(color: Colors.grey[400])),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text("OR", style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider(color: Colors.grey[400])),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _signInWithGoogle,
                icon: Image.asset("assets/icons/google_logo.png", height: 20),
                label: const Text("Sign in with Google"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _isLoading ? null : _continueAsGuest,
                child: const Text("Continue as Guest"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
