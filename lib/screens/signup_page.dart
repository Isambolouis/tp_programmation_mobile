import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'signin_page.dart';
import 'home_page.dart';
import '../services/auth_service.dart';

class SignUpPage extends StatefulWidget {
  static const String routeName = "/sign-up";

  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool loading = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Container(
            width: 400,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: Colors.black12, blurRadius: 15, spreadRadius: 1)
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Create Your Account",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    'Firebase configured: ${Firebase.apps.isNotEmpty}',
                    style: const TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                  const SizedBox(height: 10),

                  // NAME FIELD
                  TextFormField(
                    controller: nameCtrl,
                    keyboardType: TextInputType.name,
                    decoration: InputDecoration(
                      labelText: "Full name",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return "Please enter your name";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // EMAIL FIELD
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter email";
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // PASSWORD FIELD
                  TextFormField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Password",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter password";
                      }
                      if (value.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 25),

                  // SIGN-UP BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => loading = true);
                          final result = await AuthService.signUp(
                              nameCtrl.text.trim(),
                              emailCtrl.text.trim(),
                              passCtrl.text.trim());
                          setState(() => loading = false);
                          if (!mounted) return;
                          final ctx = context;

                          if (result == "success") {
                            // Redirection vers Sign-In ou directement Home
                            Navigator.pushReplacementNamed(
                                ctx, HomePage.routeName);
                          } else if (result
                              .contains('Firebase non initialisé')) {
                            // Show dialog with steps to configure Firebase
                            await showDialog<void>(
                              context: ctx,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Firebase non configuré'),
                                content: const Text(
                                    'Firebase n\'est pas configuré pour cette application.\n\nExécutez `flutterfire configure` ou ajoutez vos fichiers de configuration (google-services.json, GoogleService-Info.plist ou options web).\nVoir README pour plus d\'infos.'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.of(ctx).pop(),
                                      child: const Text('OK')),
                                ],
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(ctx)
                                .showSnackBar(SnackBar(content: Text(result)));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15))),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Sign Up",
                              style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Or continue with",
                      style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 15),

                  // SOCIAL BUTTONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      socialButton(() async {
                        setState(() => loading = true);
                        final result = await AuthService.signInWithGoogle();
                        if (!mounted) return;
                        final ctx = context;
                        setState(() => loading = false);
                        if (result == 'success') {
                          Navigator.pushReplacementNamed(
                              ctx, HomePage.routeName);
                        } else if (result.contains('Firebase non initialisé')) {
                          await showDialog<void>(
                            context: ctx,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Firebase non configuré'),
                              content: const Text(
                                  'Firebase n\'est pas configuré pour cette application.\n\nExécutez `flutterfire configure` ou ajoutez vos fichiers de configuration (google-services.json, GoogleService-Info.plist ou options web).\nVoir README pour plus d\'infos.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('OK')),
                              ],
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(ctx)
                              .showSnackBar(SnackBar(content: Text(result)));
                        }
                      }, "G"),
                      const SizedBox(width: 15),
                      socialButton(() async {
                        setState(() => loading = true);
                        final result = await AuthService.signInWithFacebook();
                        if (!mounted) return;
                        final ctx = context;
                        setState(() => loading = false);
                        if (result == 'success') {
                          Navigator.pushReplacementNamed(
                              ctx, HomePage.routeName);
                        } else if (result.contains('Firebase non initialisé')) {
                          await showDialog<void>(
                            context: ctx,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Firebase non configuré'),
                              content: const Text(
                                  'Firebase n\'est pas configuré pour cette application.\n\nExécutez `flutterfire configure` ou ajoutez vos fichiers de configuration (google-services.json, GoogleService-Info.plist ou options web).\nVoir README pour plus d\'infos.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('OK')),
                              ],
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(ctx)
                              .showSnackBar(SnackBar(content: Text(result)));
                        }
                      }, "f"),
                      const SizedBox(width: 15),
                      socialButton(() async {
                        setState(() => loading = true);
                        final result = await AuthService.signInWithTwitter();
                        if (!mounted) return;
                        setState(() => loading = false);
                        if (result == 'success') {
                          Navigator.pushReplacementNamed(
                              context, HomePage.routeName);
                        } else if (result.contains('Firebase non initialisé')) {
                          await showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Firebase non configuré'),
                              content: const Text(
                                  'Firebase n\'est pas configuré pour cette application.\n\nExécutez `flutterfire configure` ou ajoutez vos fichiers de configuration (google-services.json, GoogleService-Info.plist ou options web).\nVoir README pour plus d\'infos.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text('OK')),
                              ],
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(result)));
                        }
                      }, "X"),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? "),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(
                              context, SignInPage.routeName);
                        },
                        child: const Text(
                          "Sign In",
                          style: TextStyle(
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget socialButton(VoidCallback onTap, String text) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black12),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
