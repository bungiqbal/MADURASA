import 'package:flutter/material.dart';
import 'package:madurasa/themes/themes.dart';

class HistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("History Page"),
        backgroundColor: const Color.fromARGB(255, 158, 23, 23),
      ),
        backgroundColor: backgroundColor,
      body: Center(
        child: Text(
          "Ini adalah halaman History",
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
