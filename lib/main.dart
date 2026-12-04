import 'package:basic/core/constants/app_colors.dart';
import 'package:basic/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/providers/auth_provider.dart';

void main() {
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Basic-Ordering-App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// decides whether to show login or home page
class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  @override
  void initState() {
    super.initState();

    ref.read(authProvider.notifier).checkStatus();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    if (authState.isAuthenticated) {
      final fullName = authState.loginResponse?.data?.fullName ?? 'User';
      return Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          leading: DrawerButton(color: AppColors.background),
          actions: [
            IconButton(
              onPressed: () {
                // token and cookie remove on logout
                ref.read(authProvider.notifier).logout();
              },
              icon: Icon(Icons.logout, color: AppColors.background),
            ),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text('Welcome $fullName,'), Text('Login Succeeded!')],
          ),
        ),
      );
    }

    return const LoginScreen();
  }
}
