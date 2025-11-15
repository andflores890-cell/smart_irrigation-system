import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login.dart'; // redirect here after register

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();

  bool agreedToTerms = false;
  String errorMessage = '';
  String successMessage = '';

  Future<void> register() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmController.text.trim();
    final firstName = firstNameController.text.trim();
    final middleName = middleNameController.text.trim();
    final lastName = lastNameController.text.trim();

    // Validation
    if ([
      username,
      email,
      password,
      confirm,
      firstName,
      lastName,
    ].any((e) => e.isEmpty)) {
      setState(() => errorMessage = 'Please fill all required fields');
      return;
    }

    if (password != confirm) {
      setState(() => errorMessage = 'Passwords do not match');
      return;
    }

    if (!agreedToTerms) {
      setState(
        () => errorMessage = 'You must agree to the Terms and Agreement',
      );
      return;
    }

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'username': username,
          'first_name': firstName,
          'middle_name': middleName,
          'last_name': lastName,
        },
      );

      final user = response.user;
      if (user != null) {
        setState(() {
          successMessage = 'Registration successful! Please log in.';
          errorMessage = '';
        });

        // Redirect to login page
        Future.delayed(const Duration(seconds: 2), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
        });
      } else {
        setState(() => errorMessage = 'Registration failed');
      }
    } catch (e) {
      setState(() => errorMessage = 'Error: $e');
    }
  }

  InputDecoration buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.green, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.green[700],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Register to Smart Irrigation',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              TextField(
                controller: firstNameController,
                decoration: buildInputDecoration('First Name *'),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: middleNameController,
                decoration: buildInputDecoration('Middle Name (optional)'),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: lastNameController,
                decoration: buildInputDecoration('Last Name *'),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: usernameController,
                decoration: buildInputDecoration('Username *'),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: emailController,
                decoration: buildInputDecoration('Email *'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: buildInputDecoration('Password *'),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: buildInputDecoration('Confirm Password *'),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Checkbox(
                    value: agreedToTerms,
                    onChanged: (value) {
                      setState(() => agreedToTerms = value ?? false);
                    },
                  ),
                  Expanded(
                    child: Text(
                      'I agree to the Terms and Agreement.',
                      style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (errorMessage.isNotEmpty)
                Text(errorMessage, style: const TextStyle(color: Colors.red)),
              if (successMessage.isNotEmpty)
                Text(
                  successMessage,
                  style: const TextStyle(color: Colors.green),
                ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: agreedToTerms ? register : null,
                icon: const Icon(Icons.person_add),
                label: const Text('Register'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
