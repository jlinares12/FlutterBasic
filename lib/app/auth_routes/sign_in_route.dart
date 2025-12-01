import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bootstrap/app/auth_routes/signup_route.dart';

import '../auth_service.dart';
import 'package:flutter/material.dart';

import '../main_routes/task_list.dart';

// Create a StatefulWidget because we need to track text input
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers capture what the user types
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = "";

  // This function handles the login logic
  void _handleLogin() async {
    final email = _emailController.text;
    final password = _passwordController.text;

    if( email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = "All fields are required";
      });
      return;
    }

    try {
      await authService.value.signInWithEmailAndPassword(
          email: email, password: password
      );
      if (mounted) {
        // This removes all previous routes (like Login) so the user can't go back
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const TaskList()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message ?? "Unknown Error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: const Text('Login'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Sign In For TODO List Manager",
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold
                ),
              ),

              const SizedBox(height: 32),

              // Email Input
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24),

              // Password Input
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true, // Hides the text for passwords
              ),
              const SizedBox(height: 16),

              Text(
                  _errorMessage,
                  style: TextStyle(
                      color: Colors.redAccent
                  )
              ),
              const SizedBox(height: 16),

              // Login Button
              SizedBox(
                width: double.infinity, // Make button stretch wide
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _handleLogin,
                  child: const Text('Sign In', style: TextStyle(fontSize: 16)),
                ),
              ),
              Row(
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SignupPage()),
                      ),
                      child: Text(
                          "Sign Up",
                          style: TextStyle(
                              color: Colors.deepOrange,
                              fontWeight: FontWeight.bold
                          )
                      )
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up controllers when widget is removed
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
