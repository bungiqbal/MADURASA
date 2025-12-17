import 'package:flutter/material.dart';
import 'package:madurasa/services/auth_service.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:madurasa/screens/auth/login.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));
    
    final isLoggedIn = await AuthService.isLoggedIn();
    
    if (mounted) {
      if (isLoggedIn) {
        // Check if user needs verification
        final needsVerification = await AuthService.needsVerification();
        
        if (needsVerification) {
          // If user is not verified, redirect to login
          Navigator.pushReplacementNamed(context, LoginPage.nameRoute);
        } else {
          // User is logged in and verified, go to home
          Navigator.pushReplacementNamed(context, '/');
        }
      } else {
        Navigator.pushReplacementNamed(context, LoginPage.nameRoute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: greenColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo/Icon
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: whiteColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.restaurant_menu,
                size: 80,
                color: greenColor,
              ),
            ),
            
            const SizedBox(height: 30),
            
            // App Name
            Text(
              'MADU RASA',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: whiteColor,
                letterSpacing: 2,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 10),
            
            // Tagline
            Text(
              'Resep Masakan Madura',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: whiteColor.withOpacity(0.9),
                fontFamily: 'Inter',
              ),
            ),
            
            // Loading Indicator
            const SizedBox(height: 50),
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                color: whiteColor,
                strokeWidth: 3,
              ),
            ),
            
            // Loading Text
            const SizedBox(height: 20),
            Text(
              'Memuat aplikasi...',
              style: regularText12.copyWith(color: whiteColor),
            ),
            
            // Version
            const SizedBox(height: 30),
            Text(
              'v1.0.0',
              style: regularText10.copyWith(color: whiteColor.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }
}