import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gpa_pro/keys.dart';
import 'package:gpa_pro/screen/home_screen.dart';
import 'package:gpa_pro/screen/login_page.dart';

class RouterPage extends StatefulWidget {
  const RouterPage({super.key});

  @override
  State<RouterPage> createState() => _RouterPageState();
}

class _RouterPageState extends State<RouterPage> {
  StreamSubscription<User?>? _streamSubscription;
  @override
  void initState() {
    _streamSubscription = FirebaseAuth.instance.authStateChanges().listen((
      User? user,
    ) async {
      if (user == null) {
        navigatorKey.currentState?.pushReplacementNamed('/login-page');
      } else {
        navigatorKey.currentState?.pushReplacementNamed('/home-page');
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/login-page':
            return MaterialPageRoute(builder: (context) => LoginPage());
          case '/home-page':
            return MaterialPageRoute(builder: (context) => HomePage());
          default:
            return MaterialPageRoute(builder: (context) => LoginPage());
        }
      },
    );
  }
}
