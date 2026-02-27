// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, deprecated_member_use, prefer_const_declarations

import 'dart:io';
import 'package:bang/pages/setting_pages/location_settings.dart';
import 'package:bang/pages/setting_pages/locations.dart';
import 'package:bang/pages/setting_pages/sound_of_the_moAzin.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../datamodel/provider.dart';

bool notificationSwitch = true;
bool vibrationSwitch = true;
bool soundSwitch = true;

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => SettingsState();
}

class SettingsState extends State<Settings> {
  String _selectedCityName = kurdishCities[defaultCityIndex()].name;

  @override
  void initState() {
    super.initState();
    loadMoAzinData();
    loadVibration();
    loadSound();
    loadNotification();
    loadSelectedCity();
  }

  loadVibration() async {
    SharedPreferences vibration = await SharedPreferences.getInstance();
    setState(() {
      vibrationSwitch = vibration.getBool('vibration') ?? true;
    });
  }

  loadSound() async {
    SharedPreferences sound = await SharedPreferences.getInstance();
    try {
      setState(() {
        soundSwitch = sound.getBool('sound') ?? true;
      });
    } catch (e) {
      soundSwitch = sound.getBool('sound') ?? true;
    }
  }

  loadNotification() async {
    SharedPreferences notification = await SharedPreferences.getInstance();
    try {
      setState(() {
        notificationSwitch = notification.getBool('notification') ?? true;
      });
    } catch (e) {
      notificationSwitch = notification.getBool('notification') ?? true;
    }
  }

  saveVibration(bool newIndex) async {
    SharedPreferences vibration = await SharedPreferences.getInstance();
    vibration.setBool('vibration', newIndex);
    Provider.of<Variables>(context, listen: false).saveVibration(newIndex);
  }

  saveSound(bool newIndex) async {
    SharedPreferences sound = await SharedPreferences.getInstance();
    sound.setBool('sound', newIndex);
    Provider.of<Variables>(context, listen: false).saveSound(newIndex);
  }

  saveNotification(bool newIndex) async {
    SharedPreferences notification = await SharedPreferences.getInstance();
    await notification.setBool('notification', newIndex);
    Provider.of<Variables>(context, listen: false).saveNotification(newIndex);
  }

  loadMoAzinData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      setState(() {
        selectedRadioIndex = prefs.getInt('MoAzin') ?? 0;
      });
    } catch (e) {
      selectedRadioIndex = prefs.getInt('MoAzin') ?? 0;
    }
  }

  Future<void> loadSelectedCity() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getInt('selected_city_index');
    final safeIndex = (saved == null || saved < 0 || saved >= kurdishCities.length)
        ? defaultCityIndex()
        : saved;

    setState(() {
      _selectedCityName = kurdishCities[safeIndex].name;
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'الضبط',
              style: TextStyle(fontSize: size.width / 15, color: Colors.white),
            ),
          ],
        ),
      ),
      body: Container(
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/islamicBackgrownd.jpg'),
            fit: BoxFit.fill,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      right: size.width / 25,
                      top: size.width / 15,
                      left: size.width / 35,
                    ),
                    child: CupertinoSwitch(
                      activeColor: Colors.red,
                      thumbColor: notificationSwitch ? Colors.white : Colors.red,
                      trackColor: Colors.white,
                      value: notificationSwitch,
                      onChanged: (value) {
                        setState(() {
                          notificationSwitch = value;
                          vibrationSwitch = value;
                          soundSwitch = value;
                          saveVibration(value);
                          saveSound(value);
                          saveNotification(value);
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      right: size.width / 25,
                      top: size.width / 15,
                    ),
                    child: Text(
                      'الأصوات',
                      style: TextStyle(
                        fontSize: size.width / 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(color: Colors.white38, thickness: 1),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: CupertinoSwitch(
                      activeColor: Colors.red,
                      thumbColor: vibrationSwitch ? Colors.white : Colors.red,
                      trackColor: Colors.white,
                      value: vibrationSwitch,
                      onChanged: (value) {
                        setState(() {
                          vibrationSwitch = value;
                          saveVibration(value);
                          if (notificationSwitch == false) {
                            notificationSwitch = value;
                            saveNotification(value);
                          } else if (vibrationSwitch == false && soundSwitch == false) {
                            notificationSwitch = false;
                            saveNotification(false);
                          }
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: Text(
                      'الإهتزاز',
                      style: TextStyle(color: Colors.white, fontSize: size.width / 20),
                    ),
                  ),
                ],
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: CupertinoSwitch(
                      activeColor: Colors.red,
                      thumbColor: soundSwitch ? Colors.white : Colors.red,
                      trackColor: Colors.white,
                      value: soundSwitch,
                      onChanged: (value) {
                        setState(() {
                          soundSwitch = value;
                          saveSound(value);
                          if (notificationSwitch == false) {
                            notificationSwitch = value;
                            saveNotification(value);
                          } else if (vibrationSwitch == false && soundSwitch == false) {
                            notificationSwitch = false;
                            saveNotification(false);
                          }
                        });
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: Text(
                      'الأصوات',
                      style: TextStyle(color: Colors.white, fontSize: size.width / 20),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              //  City selection
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LocationSettings()),
                  );
                  await loadSelectedCity(); //  refresh the shown city name
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    border: Border.symmetric(
                      vertical: BorderSide(width: 1, color: Colors.orange),
                    ),
                  ),
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: Text(
                      'المنطقة: $_selectedCityName',
                      style: TextStyle(color: Colors.white, fontSize: size.width / 20),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10),

              // MoAzin
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MoAzinSettingPage()),
                  );
                  await loadMoAzinData();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    border: Border.symmetric(
                      vertical: BorderSide(width: 1, color: Colors.orange),
                    ),
                  ),
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.all(size.width / 35),
                    child: Text(
                      'المؤذن: ${cardDataList[selectedRadioIndex].title}',
                      style: TextStyle(color: Colors.white, fontSize: size.width / 20),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: size.width / 25, top: size.width / 15),
                    child: Text(
                      'حول البرنامج',
                      style: TextStyle(
                        fontSize: size.width / 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              Divider(color: Colors.white38, thickness: 1),

              GestureDetector(
                onTap: () => contact_us(context, size),
                child: _settingsTile(size, 'تواصل معنا'),
              ),
              GestureDetector(
                onTap: () => aboutUs(context, size),
                child: _settingsTile(size, 'من نحن'),
              ),
              GestureDetector(
                onTap: () => aboutApplication(context, size),
                child: _settingsTile(size, 'عن البرنامج'),
              ),
              GestureDetector(
                onTap: () => openStoreAndRateApp(),
                child: _settingsTile(size, 'إدعمنا'),
              ),

              
              Divider(color: Colors.white38, thickness: 1),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: size.width / 25, top: size.width / 15),
                    child: Text(
                      'اشخاص ساهموا في تطوير البرنامج',
                      style: TextStyle(
                        fontSize: size.width / 20,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => contact_helpers(context, size),
                child: _settingsTile(size, 'محمد سورجي'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _settingsTile(Size size, String text) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white12,
        border: Border.symmetric(vertical: BorderSide(width: 1, color: Colors.orange)),
      ),
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.all(size.width / 35),
        child: Text(
          text,
          style: TextStyle(color: Colors.white, fontSize: size.width / 20),
          textAlign: TextAlign.end,
        ),
      ),
    );
  }

  Future<void> aboutUs(BuildContext context, Size size) async {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.pinkAccent.withOpacity(0.8),
          title: Text('من نحن', textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  '''
نحن فريق من المطورين المسلمين الذين يسعون لتقديم أفضل التطبيقات الإسلامية للمستخدمين في جميع أنحاء العالم. هدفنا هو تسهيل الوصول إلى الموارد الإسلامية وتعزيز الروحانية من خلال التكنولوجيا الحديثة.
                  ''',
                  style: TextStyle(fontSize: size.width / 25, color: Colors.white),
                  textDirection: TextDirection.rtl,
                )
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('الرجوع', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> aboutApplication(BuildContext context, Size size) async {
    return showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.pinkAccent.withOpacity(0.8),
          title: Text('عن البرنامج', textDirection: TextDirection.rtl, style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  '''
هذا التطبيق هو أداة شاملة للمسلمين تساعدهم على أداء صلواتهم في الوقت المحدد، مع توفير ميزات إضافية مثل تحديد اتجاه القبلة، وعرض الأذكار اليومية، ومعلومات عن المناسبات الإسلامية.
تم تصميم التطبيق ليكون سهل الاستخدام ويوفّر تجربة مستخدم مميّزة، مع الحرص التام على الدقّة والمصداقية.

جميع الأذكار والمحتويات الدينية المتوفرة في التطبيق مستمدة من مصادر إسلامية موثوقة ومعتمدة، مثل القرآن الكريم، وكتاب حصن المسلم، والأحاديث الصحيحة الواردة في صحيحي البخاري ومسلم. ويجري مراجعة المحتوى بعناية، ويتم حذف أي ذكر أو نص يثبت عدم صحته أو وجود شك في مصدره، التزامًا بالأمانة العلمية وخدمةً للمستخدمين.
                  ''',
                  style: TextStyle(fontSize: size.width / 25, color: Colors.white),
                  textDirection: TextDirection.rtl,
                )
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('الرجوع', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void openStoreAndRateApp() async {
    final String packageName = "com.alkurdy.bang";
    final String iosPackageName = "BANG";

    try {
      if (Platform.isAndroid) {
        final String url = 'https://play.google.com/store/apps/details?id=$packageName';
        if (await canLaunch(url)) {
          await launch(url);
        } else {
          throw 'Could not launch $url';
        }
      } else if (Platform.isIOS) {
        final String url = 'https://apps.apple.com/app/id$iosPackageName';
        if (await canLaunch(url)) {
          await launch(url);
        } else {
          throw 'Could not launch $url';
        }
      } else {
        throw 'Unsupported platform';
      }
    } catch (e) {
      if (e is PlatformException) {
        print('Error: ${e.message}');
      } else {
        print('An unknown error occurred');
      }
    }
  }
}

void contact_us(BuildContext context, Size size) async {
  final Uri telegramUrl = Uri.parse('https://t.me/+uonuJ65LcfZiYzMy');

  try {
    if (!await launchUrl(
      telegramUrl,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Could not launch Telegram';
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تعذر فتح تيليغرام',
          textAlign: TextAlign.end,
        ),
      ),
    );
  }
}

void contact_helpers(BuildContext context, Size size) async {
  final Uri instegramUrl = Uri.parse('https://www.instagram.com/mohammed_surchy2000?utm_source=ig_web_button_share_sheet&igsh=ZDNlZDc0MzIxNw==');

  try {
    if (!await launchUrl(
      instegramUrl,
      mode: LaunchMode.externalApplication,
    )) {
      throw 'Could not launch Instagram';
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تعذر فتح الانستكرام',
          textAlign: TextAlign.end,
        ),
      ),
    );
  }
}
