import 'package:flutter/material.dart';
import 'package:madurasa/models/food.dart';
import 'package:madurasa/screens/splash/splash.dart';
import 'package:madurasa/screens/auth/login.dart';
import 'package:madurasa/screens/auth/register.dart';
import 'package:madurasa/screens/auth/verify.dart';
import 'package:madurasa/screens/auth/forgot_password.dart';
import 'package:madurasa/screens/home/home.dart';
import 'package:madurasa/screens/home/pages/details.dart';
import 'package:madurasa/screens/home/pages/book_recipe.dart';
import 'package:madurasa/screens/navbar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Madu Rasa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00802F),
        scaffoldBackgroundColor: const Color(0xFFD0D0D0),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF00802F),
          elevation: 0,
        ),
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/': (context) => const Navbar(),
        HomePage.nameRoute: (context) => const HomePage(),
        FoodDetail.nameRoute: (context) => const FoodDetail(),
        // BookRecipe tidak bisa langsung di sini karena membutuhkan parameter food
      },
      // Route untuk VerifyPage dan BookRecipe dengan parameter
      onGenerateRoute: (settings) {
        // Route untuk VerifyPage
        if (settings.name == '/verify') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (context) => VerifyPage(
              email: args['email'],
              verificationLink: args['verificationLink'],
              userId: args['userId'],
            ),
          );
        }
        
        // Route untuk BookRecipe
        if (settings.name == BookRecipe.nameRoute) {
          final args = settings.arguments;
          if (args is FoodList) {
            return MaterialPageRoute(
              builder: (context) => BookRecipe(food: args),
            );
          }
          // Fallback jika tidak ada data
          return MaterialPageRoute(
            builder: (context) => Scaffold(
              body: Center(
                child: Text('Data resep tidak tersedia'),
              ),
            ),
          );
        }
        
        return null;
      },
    );
  }
}