import 'package:flutter/material.dart';
import '../widget/input_field.dart';
import 'registration_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.travel_explore,
                size: 65,
                color: Color(0xFFD81B60),
              ),
              const Text(
                'Welcome Back!',
                style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
              ),
              const Text('Login to explore Sylhet'),
              const SizedBox(height: 30),

              InputField(hint: 'Email Address', icon: Icons.email_outlined),
              const SizedBox(height: 18),
              InputField(
                hint: 'Password',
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
                  child: const Text('Login'),
                ),
              ),

              const Padding(
                padding: EdgeInsets.all(20),
                child: Text('────────  OR  ────────'),
              ),

              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistrationPage()),
                ),
                child: const Text('Sign Up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
