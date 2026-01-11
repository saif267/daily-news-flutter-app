import 'package:dailynews/core/providers/news_provider.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'core/providers/auth_provider.dart';
import 'ui/start_screen.dart';
import 'ui/news/news_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NewsProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
        ),

    // AUTH STATE HANDLING
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            return StreamBuilder(
              stream: authProvider.authState,
              builder: (context, snapshot) {
                // While checking login state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                // User logged in
                if (snapshot.hasData) {
                  return const NewsListScreen();
                }

                // User logged out
                return const StartScreen();
              },
            );
          },
        ),
      ),
    );
  }
}
