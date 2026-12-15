import 'package:flutter/material.dart';

import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isRegisterMode = false; //Track whether screen showing Login or Create Account, ensure it is Login page when open
  bool _obscurePassword =
      true; //Track whether password is hidden as dot (default)
  String _errorMessage = ''; //Error text when validation fail

  //Read text type in username field and password field
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _goalController = TextEditingController(
    text:
        '2000', //2000ml as defaul daily hydration goal when create new acccount
  );

  //Clean up controller when screen close to prevent memory leak
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  //Submit button logic for create account and login: validates user input and navigates to HomeScreen when valid
  void _handleSubmit() {
    //trim: dont include spaces
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    //ensure username not empty
    if (username.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a username.';
      });
      return;
    }

    //ensure at least 6 char for password
    if (password.length < 6) {
      setState(() {
        _errorMessage = 'Password must be at least 6 characters.';
      });
      return;
    }

    //validate registered hydration goal must be between 500 and 10000ml (For create account only)
    if (_isRegisterMode) {
      //Convert to int, null if empty or invalid char
      final goal = int.tryParse(_goalController.text.trim());
      if (goal == null || goal < 500 || goal > 10000) {
        setState(() {
          _errorMessage = 'Daily goal must be between 500 and 10,000 ml.';
        });
        return;
      }
    }

    //clear error and go to home screen if success
    setState(() {
      _errorMessage = '';
    });

    //Login screen to home screen. Replace login screen with homescreen so that it wont go back to login form
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  //UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      //Keep away from notches
      body: SafeArea(
        child: Center(
          //Let page scroll instead of overflow bottom
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                //Stretch input and button to full width
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // App icon
                  Center(
                    //Draw 68x68 rounded square in soft blue color that have water drop icon
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F0FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        size: 36,
                        color: Color(0xFF0A58F6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  //App welcome headings
                  const Text(
                    'HydroTrack',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    //Register mode for welcome screen. Default: Login
                    _isRegisterMode
                        ? 'Create your account to start tracking'
                        : 'Welcome back! Log in to continue',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 32),

                  //Username
                  TextField(
                    //Connect textfield to username controller
                    controller: _usernameController,
                    //Allow return key as go to password placeholder
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  //Password with visibility toggle
                  TextField(
                    controller: _passwordController, //Connect textfield to username controller
                    obscureText: _obscurePassword, //Dot the password to hide
                    textInputAction: _isRegisterMode
                        ? TextInputAction.next
                        : TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      //Tappable eye icon for obscuring password
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  //If in create new account(registration mode), then add show dailyt hydration goal textfield, else dont show
                  if (_isRegisterMode) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _goalController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Daily Hydration Goal (ml)',
                        helperText: 'Recommended: 2000 ml (500 – 10,000 ml)',
                        prefixIcon: const Icon(Icons.flag_outlined),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],

                  // Error Message
                  if (_errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      _errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFDC2626),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Submit button
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A58F6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isRegisterMode ? 'Create account' : 'Log in',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Login and Register Switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isRegisterMode
                            ? 'Already have an account? '
                            : "Don't have an account? ",
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isRegisterMode = !_isRegisterMode;
                            _errorMessage = '';
                          });
                        },
                        child: Text(
                          _isRegisterMode ? 'Log in' : 'Create account',
                          style: const TextStyle(
                            color: Color(0xFF0A58F6),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
