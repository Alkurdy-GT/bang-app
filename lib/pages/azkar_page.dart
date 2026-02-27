// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:bang/pages/azkar_tabs/readAzkars.dart';
import 'package:flutter/material.dart';

class AzkarPage extends StatefulWidget {
  const AzkarPage({super.key});

  @override
  State<AzkarPage> createState() => _AzkarPageState();
}

class _AzkarPageState extends State<AzkarPage> {
  final List<String> items = [
    'أذكار الصباح',
    'أذكار المساء',
    'أسماء الله',
    'أذكار النوم',
    'أذكار بعد الصلاة',
    'أذكار الإستيقاظ من النوم',
    'تسابيح',
    // 'أذكار الصلاة',
  ];

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    // second design without tabs>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
            image: DecorationImage(
          image: AssetImage('assets/homePage.jpeg'),
          fit: BoxFit.fill,
        )),
        child: Padding(
          padding: EdgeInsets.only(
              left: size.width / 15,
              right: size.width / 10,
              top: size.height / 13,
              bottom: size.height / 14),
          child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  title: Container(
                      padding: EdgeInsets.only(
                          right: size.width / 10,
                          top: size.height / 150,
                          bottom: size.height / 150),
                      decoration: BoxDecoration(
                          color: Colors.white12,
                          border: Border.all(),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(size.width / 50),
                            child: Icon(
                              Icons.keyboard_arrow_left_rounded,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            items[index],
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: size.width / 23,
                                fontWeight: FontWeight.bold),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      )),
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              ReadAzkars(index, items[index]))),
                );
              }),
        ),
      ),
    );
  }
}
