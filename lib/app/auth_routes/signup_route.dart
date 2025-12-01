import 'package:firebase_auth/firebase_auth.dart';

import '../auth_service.dart';
import 'package:flutter/material.dart';

import '../main_routes/task_list.dart';

// Create a StatefulWidget because we need to track text input
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Controllers capture what the user types
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _errorMessage = "";


  // This function handles the login logic
  void _handleSignup() async{
    final email = _emailController.text;
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if(email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _errorMessage = "All fields are required";
      });
      return;
    }
    if(password != confirmPassword){
      setState(() {
        _errorMessage = "Passwords do not match";
      });
      return;
    }
    try {
      await authService.value.createUserWithEmailAndPassword(
          email: email, password: password
      );
      if (mounted) {
        // This removes all previous routes (like Login) so the user can't go back
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const TaskList()),
              (route) => false,
        );
      }
    } on FirebaseAuthException catch (e){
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
        title: const Text('Signup'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Create Your Account",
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
              const SizedBox(height: 16),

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

              // Password Input
              TextField(
                controller: _confirmPasswordController,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: true, // Hides the text for passwords
              ),
              const SizedBox(height: 8),
              Text(
                  _errorMessage,
                  style: TextStyle(
                      color: Colors.redAccent
                  )
              ),
              // SignUp Button
              SizedBox(
                width: double.infinity, // Make button stretch wide
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _handleSignup,
                  child: const Text('Sign Up', style: TextStyle(fontSize: 16)),
                ),
              ),
              Row(
                children: [
                  const Text("Already have an account?"),
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                          "Sign In",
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
