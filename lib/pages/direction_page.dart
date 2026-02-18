// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;

import '../datamodel/neu_circle.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DirectionPage(),
    );
  }
}

class DirectionPage extends StatefulWidget {
  const DirectionPage({Key? key}) : super(key: key);

  @override
  State<DirectionPage> createState() => _DirectionPageState();
}

class _DirectionPageState extends State<DirectionPage> {

  bool _hasPermissions = false;
  
  @override
  void initState() {
    super.initState();
    _initPermissionFlow();
  }

  Future<void> _initPermissionFlow() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getBool('compassPermission') ?? false;

    if (mounted) {
      setState(() => _hasPermissions = saved);
    }

    final granted = await Permission.locationWhenInUse.isGranted;

    if (mounted && granted != _hasPermissions) {
      setState(() => _hasPermissions = granted);
    }

    await prefs.setBool('compassPermission', granted);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          decoration: BoxDecoration(
              image: DecorationImage(
            image: AssetImage('assets/homePage.jpeg'),
            fit: BoxFit.fill,
          )),
          child: Builder(
            builder: (context) {
              if (_hasPermissions) {
                return _buildCompass();
              } else {
                return _buildPermissionSheet();
              }
            },
          ),
        )
    );
  }

  Widget _buildCompass() {
    return StreamBuilder(
      stream: FlutterQiblah.qiblahStream,
      builder: (_, AsyncSnapshot<QiblahDirection> snapshot) {
        if (snapshot.hasError) {
          return Text('حدث خطأ في البرنامج : ${snapshot.error}');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        final qiblahDirection = snapshot.data!;

        // if direction is null, then device does not support this sensor
        // show error message
        // ignore: unnecessary_null_comparison
        if (qiblahDirection == null) {
          return const Center(
            child: Text("الجهاز لا يدعم البوصلة"),
          );
        }

        return NeuCircle(
          child: Transform.rotate(
            angle: (qiblahDirection.qiblah * (math.pi / 180) * -1),
            child: Image.asset(
              'assets/compass.png',
              color: Colors.white,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }


  Widget _buildPermissionSheet() {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey.withOpacity(0.7),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        child: const Text('طلب الأذن'),
        onPressed: () async {
          await Permission.locationWhenInUse.request();
          await _initPermissionFlow();
        },
      ),
    );
  }
}
