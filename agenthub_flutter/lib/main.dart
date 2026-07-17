import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/content_screen.dart';
import 'services/auth_manager.dart';
import 'services/data_manager.dart';
import 'services/subscription_manager.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgentHubApp());
}

/// [DataManager] is provided at app scope so routes pushed from tabs still resolve it.
class AgentHubApp extends StatelessWidget {
  const AgentHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthManager()),
        ChangeNotifierProvider(create: (_) => SubscriptionManager()),
        ChangeNotifierProvider(create: (_) => DataManager()),
      ],
      child: MaterialApp(
        title: 'AgentHub',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
          useMaterial3: true,
        ),
        home: const ContentScreen(),
      ),
    );
  }
}
