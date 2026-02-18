import 'package:flutter/material.dart';

class MyTab extends StatelessWidget {
  final String iconPath;
  final String namePath;
  const MyTab({super.key, required this.iconPath, required this.namePath});

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Tab(
      height: size.height / 7,
      child: Container(
        padding: EdgeInsets.all(size.width / 100),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12)
        ),
        child: Column(
          children: [
            SizedBox(
              height: size.height / 25,
            ),
            SizedBox(
              width: size.width / 10,
              child: Image.asset(
                iconPath,
                fit: BoxFit.contain,
              ),
            ),
            Text(
              namePath,
              style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: size.width / 25),
            )
          ],
        ),
      ),
    );
  }
}
