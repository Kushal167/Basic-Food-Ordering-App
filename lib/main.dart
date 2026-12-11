import 'package:basic/core/constants/app_colors.dart';
import 'package:basic/features/auth/screens/login_screen.dart';
import 'package:basic/features/tables/screens/outlets_screen.dart';
// import 'package:basic/features/tables/screens/tables_screen.dart';
import 'package:basic/core/utils/navigation_service.dart';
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
      navigatorKey: navigatorKey,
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
      // final fullName = authState.loginResponse?.data?.fullName ?? 'User';
      //   return Scaffold(
      //     appBar: AppBar(
      //       backgroundColor: AppColors.primary,
      //       leading: Builder(
      //         builder: ((context) {
      //           return IconButton(
      //             onPressed: () {
      //               Scaffold.of(context).openDrawer();
      //             },
      //             icon: Icon(Icons.menu, color: AppColors.surface),
      //           );
      //         }),
      //       ),

      //       /// LOGOUT
      //       // actions: [
      //       //   IconButton(
      //       //     onPressed: () {
      //       //       // token and cookie remove on logout
      //       //       ref.read(authProvider.notifier).logout();
      //       //     },
      //       //     icon: Icon(Icons.logout, color: AppColors.background),
      //       //   ),
      //       // ],
      //     ),
      //     drawer: Drawer(
      //       child: ListView(
      //         padding: EdgeInsets.zero,
      //         children: [
      //           DrawerHeader(
      //             decoration: const BoxDecoration(color: AppColors.buttonColor),
      //             child: Column(
      //               children: [
      //                 Row(
      //                   children: [
      //                     Text(fullName),
      //                     SizedBox(width: 20),
      //                     Container(
      //                       height: 40,
      //                       width: 50,
      //                       decoration: BoxDecoration(
      //                         shape: BoxShape.circle,

      //                         color: AppColors.background,
      //                       ),
      //                       clipBehavior: Clip.antiAlias,
      //                       child: Transform.scale(
      //                         scale: 1,
      //                         child: Image.asset(
      //                           'assets/logo/AGlogo.png',
      //                           fit: BoxFit.cover,
      //                         ),
      //                       ),
      //                     ),
      //                   ],
      //                 ),
      //               ],
      //             ),
      //           ),
      //           ListTile(
      //             title: Text(
      //                'Logout',
      //               style: TextStyle(fontWeight: FontWeight.bold),
      //             ),

      //             trailing: Icon(Icons.logout, color: AppColors.alert),
      //             onTap: () {
      //               // Token and Cookie removed on logout
      //               ref.read(authProvider.notifier).logout();
      //             },
      //           ),
      //         ],
      //       ),
      //     ),
      //     body: Center(
      //       child: Column(
      //         mainAxisAlignment: MainAxisAlignment.center,
      //         children: [Text('Welcome $fullName,'), Text('Login Succeeded!')],
      //       ),
      //     ),
      //   );
      // }
      return OutletsScreen();
    }

    return const LoginScreen();
  }
}
