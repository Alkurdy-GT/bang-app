// ignore_for_file: prefer_const_literals_to_create_immutables, prefer_const_constructors

import 'package:bang/pages/azkar_page.dart';
import 'package:bang/pages/direction_page.dart';
import 'package:bang/pages/prayer_page.dart';
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 2;

  final List<Widget> _pages = [
    DirectionPage(),
    AzkarPage(),
    PrayerPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.black38,
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
              icon: Image.asset(
                'assets/kaaba.png',
                fit: BoxFit.cover,
              ),
              label: 'القبلة'),
          BottomNavigationBarItem(
              icon: Image.asset(
                'assets/duaa.png',
                fit: BoxFit.cover,
              ),
              label: 'الأذكار'),
          BottomNavigationBarItem(
              icon: Image.asset(
                'assets/home.png',
                fit: BoxFit.cover,
              ),
              label: 'الصفحة الرئيسية'),
        ],
      ),
    );
  }
}
