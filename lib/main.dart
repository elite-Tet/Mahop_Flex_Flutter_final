import 'package:flutter/material.dart';

import 'data/database/database_helper.dart';
import 'services/auth_service.dart';
import 'tab/tab_page.dart';
import 'theme/app_theme.dart';
import 'ui/Welcome_Page/welcome_Page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mahop Flex',
      theme: buildAppTheme(),
      home: const SessionGate(),
      routes: {
        '/welcome': (context) => const WelcomePage(),
      },
    );
  }
}

/// Opens the tabs straight away when a saved session is still valid,
/// otherwise the welcome screen. (Before, the app always asked you to log in.)
class SessionGate extends StatelessWidget {
  const SessionGate({super.key});

  Future<bool> _hasValidSession() async {
    if (!await AuthService.instance.isLoggedIn()) return false;
    final id = await AuthService.instance.getCurrentUserId();
    if (id == null) return false;
    // The user may have been removed (e.g. app data reset): treat as signed out.
    final user = await DatabaseHelper.instance.getUserById(id);
    if (user == null) {
      await AuthService.instance.logout();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasValidSession(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.data! ? const BottomNavTab() : const WelcomePage();
      },
    );
  }
}
