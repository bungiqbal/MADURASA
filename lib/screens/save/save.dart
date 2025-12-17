import 'package:flutter/material.dart';
import 'package:madurasa/themes/themes.dart';

class SavePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Save Page"),
        backgroundColor: const Color.fromARGB(255, 189, 147, 22),
      ),
        backgroundColor: backgroundColor,
      body: Center(
        child: Text(
          "Ini adalah halaman Save",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
