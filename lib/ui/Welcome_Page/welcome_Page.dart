import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../Login_Register_Page/login_Page.dart';
import '../Login_Register_Page/register_Page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Image.asset('lib/assets/images/logo.png', height: 36),
                  const SizedBox(width: 10),
                  const Text('Mahop Flex', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                ],
              ),
              const Spacer(),
              Text.rich(
                TextSpan(
                  style: AppText.display(52),
                  children: const [
                    TextSpan(text: 'Cook what you '),
                    TextSpan(text: 'already have.', style: TextStyle(color: AppColors.signalText)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tell Mahop Flex what is in your kitchen. It shows which recipes you can make right now and scales them for any number of people.',
                style: TextStyle(fontSize: 16, color: AppColors.dim, height: 1.45),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                child: const Text('Log in'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                child: const Text('Create account'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
