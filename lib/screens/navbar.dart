import 'package:flutter/material.dart';
import 'package:madurasa/screens/history/history.dart';
import 'package:madurasa/screens/home/home.dart';
import 'package:madurasa/screens/save/save.dart';
import 'package:madurasa/screens/user/user.dart';
import 'package:madurasa/themes/themes.dart';


class Navbar extends StatefulWidget {
  static const nameRoute = '/';
  const Navbar({super.key});

  @override
  State<Navbar> createState() => _MainScreenState();
}

class _MainScreenState extends State<Navbar> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePage(),
    HistoryPage(),
    SavePage(),
    UserPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Floating
      body: _pages[_selectedIndex],

      bottomNavigationBar: Container(
        height: 75, //NavBar Size (ganti 75 saat rilis)
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 25), //margin navbar
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: whiteColor,
            selectedItemColor: greenColor,
            unselectedItemColor: greyColor,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Padding(
                padding: EdgeInsets.only(top: 7), //margin top 
                child: Icon(Icons.home),
                ),
                label: "Home"
              ),
              BottomNavigationBarItem(
                icon: Padding(
                padding: EdgeInsets.only(top: 7), //margin top 
                child: Icon(Icons.history),
                ),
                label: "History"
              ),
              BottomNavigationBarItem(
                icon: Padding(
                padding: EdgeInsets.only(top: 7), //margin top 
                child: Icon(Icons.bookmark),
                ),
                label: "Save"
              ),
              BottomNavigationBarItem(
                icon: Padding(
                padding: EdgeInsets.only(top: 7), //margin top 
                child: Icon(Icons.person),
                ),
                label: "User"
              ),
            ],
          ),
        ),
      ),
    );
  }
}