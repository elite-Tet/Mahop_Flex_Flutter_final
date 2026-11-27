import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'register_Page.dart';
import '../../services/auth_service.dart';
import '../../tab/tab_page.dart';


// Stateful Widget for managing state
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _email;
  String? _password;

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _handleBack() {
    Navigator.maybePop(context);
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();
      
      setState(() {
        _isLoading = true;
      });
      
      // Call AuthService to login
      final result = await AuthService.instance.login(_email!, _password!);
      
      setState(() {
        _isLoading = false;
      });
      
      if (!mounted) return;
      
      if (result['success']) {
        // Navigate to BottomNavTab on success
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavTab()),
          (route) => false,
        );
      } else {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid email or password'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleRegister() {
    // Navigate to registration screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void _saveEmail(String? value) {
    _email = value;
  }

  void _savePassword(String? value) {
    _password = value;
  }

  @override
  Widget build(BuildContext context) {
    return LoginForm(
      formKey: _formKey,
      obscurePassword: _obscurePassword,
      isLoading: _isLoading,
      onTogglePasswordVisibility: _togglePasswordVisibility,
      onBackPressed: _handleBack,
      onLoginPressed: _handleLogin,
      onRegisterPressed: _handleRegister,
      onEmailSaved: _saveEmail,
      onPasswordSaved: _savePassword,
    );
  }
}

// Stateless Widget for UI
class LoginForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onBackPressed;
  final VoidCallback onLoginPressed;
  final VoidCallback onRegisterPressed;
  final ValueChanged<String?>? onEmailSaved;
  final ValueChanged<String?>? onPasswordSaved;

  const LoginForm({
    super.key,
    required this.formKey,
    required this.obscurePassword,
    required this.isLoading,
    required this.onTogglePasswordVisibility,
    required this.onBackPressed,
    required this.onLoginPressed,
    required this.onRegisterPressed,
    this.onEmailSaved,
    this.onPasswordSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Top-left back button
          Positioned(
            top: 50,
            left: 16,
            child: TextButton(
              onPressed: onBackPressed,
              style: TextButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 36,
                color: Colors.black,
              ),
            ),
          ),
          // Main rounded-top container with gradient and login content
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.panel,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(60),
                  topRight: Radius.circular(60),
                ),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 40.0,
                    left: 30,
                    right: 30,
                    bottom: 30,
                  ),
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Welcome !",
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  "Sign in to continue",
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: const Color.fromARGB(
                                      255,
                                      105,
                                      105,
                                      105,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            const Icon(
                              Icons.email,
                              color: Color.fromARGB(255, 107, 107, 107),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                decoration: const InputDecoration(
                                  hintText: "Email",
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your email';
                                  }
                                  if (!RegExp(
                                    r'^[^@]+@[^@]+\.[^@]+',
                                  ).hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }
                                  return null;
                                },
                                onSaved: onEmailSaved,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Icon(
                              Icons.key,
                              color: Color.fromARGB(255, 107, 107, 107),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                obscureText: obscurePassword,
                                decoration: InputDecoration(
                                  hintText: "Password",
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: const Color.fromARGB(
                                        255,
                                        107,
                                        107,
                                        107,
                                      ),
                                    ),
                                    onPressed: onTogglePasswordVisibility,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your password';
                                  }
                                  if (value.length < 6) {
                                    return 'Password must be at least 6 characters';
                                  }
                                  return null;
                                },
                                onSaved: onPasswordSaved,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        isLoading
                            ? const CircularProgressIndicator(
                                color: AppColors.signal,
                              )
                            : CustomButton.text(
                                text: "Login",
                                onPressed: onLoginPressed,
                                backgroundColor: AppColors.signal,
                                textColor: Colors.white,
                                width: 250,
                                height: 60,
                                fontSize: 30,
                                borderRadius: AppRadius.control,
                                elevation: 0,
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom account text
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account?",
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
                TextButton(
                  onPressed: onRegisterPressed,
                  child: const Text(
                    "Register",
                    style: TextStyle(color: AppColors.signalText, fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
