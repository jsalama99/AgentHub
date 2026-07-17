import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_manager.dart';
import 'auth_screen.dart';
import 'main_tabs.dart';
import 'role_selection_screen.dart';

/// Root navigation matching SwiftUI [ContentView].
class ContentScreen extends StatelessWidget {
  const ContentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthManager>();

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }
    if (!auth.hasSelectedRole) {
      return const RoleSelectionScreen();
    }
    return const MainTabs();
  }
}
