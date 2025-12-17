import 'package:flutter/material.dart';
import 'package:madurasa/themes/themes.dart';

class UserPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("User Page"),
        backgroundColor: const Color.fromARGB(255, 11, 77, 219),
      ),
      backgroundColor: backgroundColor,
      body: Center(
        child: Text(
          "Ini adalah halaman User",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
