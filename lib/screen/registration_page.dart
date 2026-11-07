import 'package:flutter/material.dart';
import '../widget/input_field.dart';

class RegistrationPage extends StatelessWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.person_add_alt_1,
                size: 60,
                color: Color(0xFFD81B60),
              ),
              const Text(
                'Create Account',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              InputField(hint: 'Full Name', icon: Icons.person_outline),
              const SizedBox(height: 15),
              InputField(hint: 'Email Address', icon: Icons.email_outlined),
              const SizedBox(height: 15),
              InputField(
                hint: 'Password',
                icon: Icons.lock_outline,
                password: true,
              ),
              const SizedBox(height: 15),
              InputField(
                hint: 'Confirm Password',
                icon: Icons.lock_outline,
                password: true,
              ),

              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD81B60),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {},
                  child: const Text('Create Account'),
                ),
              ),

              const SizedBox(height: 15),
              const Text('Already have an account?'),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
