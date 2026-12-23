import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gpa_pro/service/firebase_service.dart';
import 'package:gpa_pro/theme/app_colors.dart';

class RegistorPage extends StatefulWidget {
  const RegistorPage({super.key});

  @override
  State<RegistorPage> createState() => _RegistorPageState();
}

class _RegistorPageState extends State<RegistorPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _universityController = TextEditingController();
  final _degreeController = TextEditingController();
  final _auth = FirebaseService();
  bool _obscurePassword = true;
  bool _confirmPasswordObscured = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _universityController.dispose();
    _degreeController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: titleTextColor)),
        backgroundColor: isError
            ? errorBackgroundColor
            : successfullBackgroundColor,
      ),
    );
  }

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _auth.registerUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        university: _universityController.text.trim(),
        degree: _degreeController.text.trim(),
      );
      if (!mounted) return;
      _showMessage('Account created successfully!');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(e.message ?? 'Registration failed', isError: true);
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString(), isError: true);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 150,
                    height: 150,
                  ),
                  Text(
                    "Welcome to GPAPRO",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: titleTextColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          style: TextStyle(color: bodyTextColor),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your name';
                            }
                            return null;
                          },
                          decoration: inputFieldDecoration(
                            lable: 'Name',
                            icon: Icons.person,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          style: TextStyle(color: bodyTextColor),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your email';
                            }
                            return null;
                          },
                          decoration: inputFieldDecoration(
                            lable: 'Username/Email',
                            icon: Icons.mail,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          style: TextStyle(color: bodyTextColor),
                          obscureText: _obscurePassword,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Enter your password';
                            }
                            return null;
                          },
                          decoration:
                              inputFieldDecoration(
                                lable: 'Password',
                                icon: Icons.lock,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: bodyTextColor,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    );
                                  },
                                ),
                              ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmPasswordController,
                          style: TextStyle(color: bodyTextColor),
                          obscureText: _confirmPasswordObscured,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Enter your password';
                            } else if (v != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                          decoration:
                              inputFieldDecoration(
                                lable: 'Confirm Password',
                                icon: Icons.lock,
                              ).copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _confirmPasswordObscured
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: bodyTextColor,
                                  ),
                                  onPressed: () {
                                    setState(
                                      () => _confirmPasswordObscured =
                                          !_confirmPasswordObscured,
                                    );
                                  },
                                ),
                              ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _universityController,
                          style: TextStyle(color: bodyTextColor),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your university';
                            }
                            return null;
                          },
                          decoration: inputFieldDecoration(
                            lable: 'University',
                            icon: Icons.school,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _degreeController,
                          style: TextStyle(color: bodyTextColor),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Enter your degree';
                            }
                            return null;
                          },
                          decoration: inputFieldDecoration(
                            lable: 'Degree',
                            icon: Icons.book,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isLoading ? null : register,
                    style: primaryButtonStyle,
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text("Register"),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: TextStyle(color: bodyTextColor),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text("Login"),
                      ),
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
}
