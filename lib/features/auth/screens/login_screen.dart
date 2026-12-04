import 'package:basic/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  //password field icon toggle
  bool _obscurePassword = true;

  bool _rememberMe = false;

  // controllers for the textFormFields
  final _serverUrlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  // loading the necessary things at the beginning.
  @override
  void initState() {
    super.initState();
    _loadSavedServerUrl();
  }

  // loading the last saved Server URL
  Future<void> _loadSavedServerUrl() async {
    final savedUrl = await ref.read(authProvider.notifier).getSavedServerUrl();
    if (savedUrl.isNotEmpty && mounted) {
      _serverUrlController.text = savedUrl;
    }
  }

  // after using controllers disposing
  @override
  void dispose() {
    _serverUrlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (!_formKey.currentState!.validate()) return;

    final otpText = _otpController.text.trim();
    ref
        .read(authProvider.notifier)
        .login(
          serverUrl: _serverUrlController.text.trim(),
          username: _usernameController.text.trim(),
          password: _passwordController.text.trim(),
          otp: otpText.isEmpty ? null : otpText,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, ((previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }));
    return Scaffold(
      backgroundColor: AppColors.loginBackground,
      body: SafeArea(
        top: true,
        bottom: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 25.0),
              Container(
                height: 160,
                width: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // color: AppColors.primary,
                ),
                clipBehavior: Clip.antiAlias,

                child: Transform.scale(
                  scale: 1.2,
                  child: Image.asset(
                    'assets/logo/AGlogo.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 25.0),
              // Padding(
              //   padding: const EdgeInsets.all(15.0),
              //   child: TextField(
              //     decoration: InputDecoration(
              //       filled: true,
              //       fillColor: Colors.white,
              //       hintText: 'Server URL',
              //       border: OutlineInputBorder(
              //         borderRadius: BorderRadius.circular(12),
              //       ),
              //     ),
              //   ),
              // ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40.0),
                      topRight: Radius.circular(40.0),
                    ),
                    // gradient: LinearGradient(
                    //   colors: [AppColors.primaryLight, AppColors.primary],
                    //   begin: Alignment.topLeft,
                    //   end: Alignment.bottomRight,
                    // ),
                    color: AppColors.background,
                  ),

                  padding: const EdgeInsets.fromLTRB(15.0, 30.0, 15.0, 15.0),

                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(height: 16.0),
                          TextFormField(
                            controller: _serverUrlController,

                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.loginFields,
                              hintText: 'Server URL',
                              suffixIcon: Icon(Icons.link),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please Enter the server URL";
                              } else {
                                return null;
                              }
                            },
                          ),
                          SizedBox(height: 16.0),
                          TextFormField(
                            controller: _usernameController,

                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.loginFields,
                              hintText: 'Username',
                              suffixIcon: Icon(Icons.person),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter your username!";
                              } else if (value.length < 3) {
                                return "Username must be atleast 3 characters long";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 16.0),
                          TextFormField(
                            obscureText: _obscurePassword,
                            controller: _passwordController,

                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.loginFields,
                              hintText: 'Password',
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.black,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),

                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Please enter you password!";
                              } else if (value.length < 6) {
                                return "password must be atleast 6 characters long";
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.0),
                          // anTGra
                          if (authState.needsOtp) ...[
                            const SizedBox(height: 16.0),
                            TextFormField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.loginFields,
                                hintText: 'OTP',
                                suffixIcon: const Icon(Icons.security),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30.0),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) {
                                if (authState.needsOtp &&
                                    (value == null || value.trim().isEmpty)) {
                                  return 'Please enter the OTP';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 20.0),

                          Material(
                            type: MaterialType.transparency,
                            child: CheckboxListTile(
                              checkboxShape: ContinuousRectangleBorder(),
                              title: Text('keep me logged in'),
                              activeColor: AppColors.primary,
                              value: _rememberMe,
                              onChanged: (bool? val) {
                                setState(() {
                                  _rememberMe = val ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ),
                          SizedBox(height: 15),
                          ElevatedButton(
                            onPressed: authState.isLoading
                                ? null
                                : _submitLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.loginBackground,
                              minimumSize: Size(
                                double.infinity,
                                50,
                              ), // full width
                            ),
                            child: authState.isLoading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Login',
                                    style: TextStyle(
                                      color: AppColors.surface,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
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
