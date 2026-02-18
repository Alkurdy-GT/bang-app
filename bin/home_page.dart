// // ignore_for_file: prefer_const_constructors

// import 'dart:async';
// import 'package:bang/pages/settings.dart';
// import 'package:bang/pages/tabs/noty.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:adhan/adhan.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_typeahead/flutter_typeahead.dart';
// import 'package:hijri/hijri_calendar.dart';
// import 'package:hijri/hijri_array.dart';
// import 'package:percent_indicator/percent_indicator.dart';

// final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
//     FlutterLocalNotificationsPlugin();

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => HomePageState();
// }

// double _progressValue = 0.0;
// String city = 'Akre'; // Replace with your desired city
// String country = 'Iraq'; // Replace with your desired country
// String _remainingTime = '';
// double myLatitude = 36.741121;
// double myLongitude = 43.880849;
// var _prayerTimes;
// String _nextPrayer = '';
// final TextEditingController _textEditingController = TextEditingController();

// var hijriDate = HijriCalendar.now();
// var dayAR;
// var monthNameAR;
// var yearAR;

// StreamController<String> streamController = StreamController.broadcast();

// String _convertToArabicNumbers(int number) {
//   String arabicNumber = number < 10 ? '0$number' : '$number';

//   return arabicNumber
//       .toString()
//       .replaceAll('1', '١')
//       .replaceAll('2', '٢')
//       .replaceAll('3', '٣')
//       .replaceAll('4', '٤')
//       .replaceAll('5', '٥')
//       .replaceAll('6', '٦')
//       .replaceAll('7', '٧')
//       .replaceAll('8', '٨')
//       .replaceAll('9', '٩')
//       .replaceAll('0', '٠');

//   // If you want to use english number
//   // return number < 10 ? '0$number' : '$number';
// }

// class City {
//   final String name;
//   final double latitude;
//   final double longitude;

//   City(this.name, this.latitude, this.longitude);
// }

// class HomePageState extends State<HomePage> {
//   Map<String, dynamic> prayerTimes = {};
//   List<String> prayerNames = [
//     'Fajr',
//     'Sunrise',
//     'Dhuhr',
//     'Asr',
//     'Maghrib',
//     'Isha',
//   ];
//   List<String> prayerNamesAR = [
//     'الفجر',
//     'الشروق',
//     'الظهر',
//     'العصر',
//     'المغرب',
//     'العشاء',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     loadCity();
//     loadLatitude();
//     loadLongitude();
//     getPrayerTimes(city, myLatitude, myLongitude);
//     NotificationService.initializeNotification();
//     startTimer();
//   }

//   void myNotifications() {
//     loadLatitude();
//     loadLongitude();
//     loadCity();
//     SettingsState().loadMoAzinData();
//     // SettingsState().loadSound();
//     // print(soundSwitch);
//     // print("-------------------------------------------");
//     // Get the prayer name for the current time
//     var nextPrayerAR = _nextPrayer;

//     NotificationService().scheduleNotifications(
//       title: "حان وقت صلاة $nextPrayerAR",
//       body: "لاتنسى صلاتك",
//       payload: {
//         "navigate": "true",
//       },
//       // actionButtons: [
//       //   NotificationActionButton(
//       //     key: 'check',
//       //     label: 'جزاك الله خيرا',
//       //     actionType: ActionType.SilentAction,
//       //     color: Colors.green,
//       //   )
//       // ],
//       fajrHour: _prayerTimes.fajr.hour,
//       fajrMin: _prayerTimes.fajr.minute,
//       nextFajrHour: _prayerTimes.fajr.add(Duration(days: 13)).hour,
//       nextFajrMin: _prayerTimes.fajr.add(Duration(days: 13)).minute,
//       dhuhrHour: _prayerTimes.dhuhr.hour,
//       dhuhrMin: _prayerTimes.dhuhr.minute,
//       asrHour: _prayerTimes.asr.hour,
//       asrMin: _prayerTimes.asr.minute,
//       maghribHour: _prayerTimes.maghrib.hour,
//       maghribMin: _prayerTimes.maghrib.minute,
//       ishaHour: _prayerTimes.isha.hour,
//       ishaMin: _prayerTimes.isha.minute,
//     );
//   }

//   void startTimer() {
//     const oneSec = Duration(seconds: 1);
//     Timer.periodic(oneSec, (timer) {
//       getPrayerTimes(city, myLatitude, myLongitude);
//       _updateRemainingTime();
//     });
//   }

//   loadLongitude() async {
//     SharedPreferences long = await SharedPreferences.getInstance();
//     try {
//       setState(() {
//         myLongitude = long.getDouble('longitude') ?? 43.880849;
//       });
//     } catch (e) {
//       myLongitude = long.getDouble('longitude') ?? 43.880849;
//     }
//   }

//   saveLongitude(double newLong) async {
//     SharedPreferences long = await SharedPreferences.getInstance();
//     long.setDouble('longitude', newLong);
//     // Provider.of<Variables>(context, listen: false).saveLongitude(newLong);
//   }

//   loadLatitude() async {
//     SharedPreferences lat = await SharedPreferences.getInstance();
//     try {
//       setState(() {
//         myLatitude = lat.getDouble('latitude') ?? 36.741121;
//       });
//     } catch (e) {
//       myLatitude = lat.getDouble('latitude') ?? 36.741121;
//     }
//   }

//   saveLatitude(double newlat) async {
//     SharedPreferences lat = await SharedPreferences.getInstance();
//     lat.setDouble('latitude', newlat);
//     // Provider.of<Variables>(context, listen: false).saveLatitude(newlat);
//   }

//   loadCity() async {
//     SharedPreferences myCity = await SharedPreferences.getInstance();
//     try {
//       setState(() {
//         city = myCity.getString('city') ?? 'Akre';
//       });
//     } catch (e) {
//       city = myCity.getString('city') ?? 'Akre';
//     }
//   }

//   saveCity(String newCity) async {
//     SharedPreferences myCity = await SharedPreferences.getInstance();
//     myCity.setString('city', newCity);
//     // Provider.of<Variables>(context, listen: false).saveCity(newCity);
//   }

//   // // We will use this two function إن شاء الله if we added more country to the project
//   // loadCountry() async {
//   //   SharedPreferences _country = await SharedPreferences.getInstance();
//   //   setState(() {
//   //     country = _country.getString('country')!;
//   //   });
//   // }
//   // saveCountry(String newCountry) async {
//   //   SharedPreferences _country = await SharedPreferences.getInstance();
//   //   _country.setString('country', newCountry);
//   //   Provider.of<Variables>(context, listen: false).saveCountry(newCountry);
//   // }

//   int test = 0;
//   void _updateRemainingTime() {
//     final now = DateTime.now();
//     if (_nextPrayer == 'الفجر') {
//       final fajrTime = _prayerTimes.fajr;

//       if (now.isBefore(_prayerTimes.isha) && (now.isBefore(fajrTime))) {
//         final remainingDuration = fajrTime!.difference(now);
//         final remainingHours =
//             _convertToArabicNumbers(remainingDuration.inHours);
//         final remainingMinutes =
//             _convertToArabicNumbers(remainingDuration.inMinutes.remainder(60));
//         final remainingSeconds =
//             _convertToArabicNumbers(remainingDuration.inSeconds.remainder(60));

//         final formattedRemainingTime =
//             '$remainingHours:$remainingMinutes:$remainingSeconds';

//         try {
//           setState(() {
//             _remainingTime = formattedRemainingTime;
//           });
//         } catch (e) {
//           _remainingTime = formattedRemainingTime;
//         }
//       }
//     } else {
//       // Calculate _nextPrayerTime based on _nextPrayer
//       DateTime? nextPrayerTime;

//       switch (_nextPrayer) {
//         case 'الفجر':
//           nextPrayerTime = _prayerTimes.fajr;
//           break;
//         case 'الشروق':
//           nextPrayerTime = _prayerTimes.sunrise;
//           break;
//         case 'الظهر':
//           nextPrayerTime = _prayerTimes.dhuhr;
//           break;
//         case 'العصر':
//           nextPrayerTime = _prayerTimes.asr;
//           break;
//         case 'المغرب':
//           nextPrayerTime = _prayerTimes.maghrib;
//           break;
//         case 'العشاء':
//           nextPrayerTime = _prayerTimes.isha;
//           break;
//       }
//       final remainingDuration = nextPrayerTime!.difference(now);
//       final remainingHours = _convertToArabicNumbers(remainingDuration.inHours);
//       final remainingMinutes =
//           _convertToArabicNumbers(remainingDuration.inMinutes.remainder(60));
//       final remainingSeconds =
//           _convertToArabicNumbers(remainingDuration.inSeconds.remainder(60));

//       final formattedRemainingTime =
//           '$remainingHours:$remainingMinutes:$remainingSeconds';

//       _remainingTime = formattedRemainingTime;
//     }

//     DateTime startTime;
//     DateTime endTime;

//     if (_nextPrayer == 'الفجر') {
//       startTime = _prayerTimes.isha;
//       endTime = _prayerTimes.fajr;
//     } else {
//       switch (_nextPrayer) {
//         case 'الشروق':
//           startTime = _prayerTimes.fajr;
//           endTime = _prayerTimes.sunrise;
//           break;
//         case 'الظهر':
//           startTime = _prayerTimes.sunrise;
//           endTime = _prayerTimes.dhuhr;
//           break;
//         case 'العصر':
//           startTime = _prayerTimes.dhuhr;
//           endTime = _prayerTimes.asr;
//           break;
//         case 'المغرب':
//           startTime = _prayerTimes.asr;
//           endTime = _prayerTimes.maghrib;
//           break;
//         case 'العشاء':
//           startTime = _prayerTimes.maghrib;
//           endTime = _prayerTimes.isha;
//           break;
//         default:
//           startTime = _prayerTimes.isha;
//           endTime = _prayerTimes.fajr;
//           break;
//       }
//     }

//     Duration remainingDuration;
//     Duration elapsedDuration;
//     double progressValue;

//     if (_nextPrayer == 'الفجر' &&
//         now.isAfter(DateTime(now.year, now.month, now.day, 0, 0))) {
//       remainingDuration = endTime.difference(startTime);
//       elapsedDuration = now.difference(endTime);
//       progressValue =
//           elapsedDuration.inMilliseconds / remainingDuration.inMilliseconds;
//     } else {
//       remainingDuration = endTime.difference(startTime);
//       elapsedDuration = now.difference(startTime);
//       progressValue =
//           elapsedDuration.inMilliseconds / remainingDuration.inMilliseconds;
//     }

//     test++;
//     if (test % 5 == 0) {
//       SettingsState().loadNotification();
//       if (notificationSwitch == true) {
//         if (notificationSwitch == true) {
//           myNotifications();
//         } else {
//           NotificationService().cancelAllNotifications();
//         }
//       }
//     }

//     if (_progressValue >= 0.9999) {
//       _progressValue = 0.0;
//     } else {
//       try {
//         setState(() {
//           if (_nextPrayer == 'الفجر') {
//             if (now.isAfter(_prayerTimes.isha) &&
//                 now.isBefore(
//                     DateTime(now.year, now.month, now.day, 23, 59, 59))) {
//               _progressValue = (progressValue * -1) - 1;
//               // print("Progrees if:$_progressValue");
//             } else {
//               _progressValue = progressValue;
//               // print("Progrees if and else:$_progressValue");
//             }
//           } else {
//             _progressValue = progressValue;
//             // print("Progrees else:$_progressValue");
//           }
//         });
//       } catch (e) {
//         if (_nextPrayer == 'الفجر') {
//           if (now.isAfter(_prayerTimes.isha) &&
//               now.isBefore(
//                   DateTime(now.year, now.month, now.day, 23, 59, 59))) {
//             _progressValue = (progressValue * -1) - 1;
//             // print("Progrees if:$_progressValue");
//           } else {
//             _progressValue = progressValue;
//             // print("Progrees if and else:$_progressValue");
//           }
//         } else {
//           _progressValue = progressValue;
//           // print("Progrees else:$_progressValue");
//         }
//       }
//     }
//   }

//   List<City> cities = [
//     // 'City, Country', Latitude, Longitude
//     City('Abu Ghurayb, Iraq', 33.297611, 44.081769),
//     City('Ad-Dawr, Iraq', 34.45750000, 43.79888890),
//     City('Ad-Diwaniyah, Iraq', 31.964143, 44.906650),
//     City('Ad Dujayl, Iraq', 33.834762, 44.252640),
//     City('Afak, Iraq', 32.060744, 45.238416),
//     City('Akre, Iraq', 36.741121, 43.880849),
//     City('Al-Andulus, Iraq', 36.3795246997753, 43.1314643),
//     City('Al-Aziziyah, Iraq', 32.910708, 45.062990),
//     City('Al-Faw, Iraq', 29.981170, 48.467566),
//     City('Al-Hamdaniya, Iraq', 36.179124, 43.400012),
//     City('Al-Hayy, Iraq', 32.168428, 46.042018),
//     City('Al-Hindiyah, Iraq', 32.538879, 44.221833),
//     City('Al-Kut, Iraq', 32.516846, 45.846961),
//     City('Al-Madhatiyah, Iraq', 32.40065479959617, 44.66468480000001),
//     City('Al-Mahawil, Iraq', 32.661380999590946, 44.408536999999995),
//     City('Al-Miqdadiyah, Iraq', 33.948570, 44.915994),
//     City('Al Mishkhab, Iraq', 31.789551, 44.491581),
//     City('Al Musayyib, Iraq', 32.764876, 44.281059),
//     City('Al-Qadisiyyah, Iraq', 31.6990159996213, 44.4771069),
//     City('Al-Qaim, Iraq', 34.39577149961723, 40.9943684),
//     City('Al-Qasim, Iraq', 32.29799299959884, 44.682816),
//     City('Al-Qurnah, Iraq', 31.014924099660135, 47.43348859999999),
//     City('Al-Rumaitha, Iraq', 31.5290775996297, 45.2109126),
//     City('Al-Shatrah, Iraq', 31.410357499636063, 46.1752772),
//     City('Al-Zubayr, Iraq', 30.376924, 47.714458),
//     City('Ali al Gharbi, Iraq', 32.416210, 46.670534),
//     City('Amara, Iraq', 31.849608, 47.145960),
//     City('An-Nasiriyah, Iraq', 31.045234, 46.266591),
//     City('Ar Rutbah, Iraq', 33.036390, 40.283332),
//     City('As-Samawah, Iraq', 31.318839, 45.280618),
//     City('As-Suwaira, Iraq', 32.9252655, 44.7709565),
//     City('As-Suwayrah, Iraq', 32.925266, 44.770957),
//     City('Ash-Shamiyah, Iraq', 31.962252, 44.599604),
//     City('Ash-Shatrah, Iraq', 31.408380, 46.175681),
//     City('Ar Rumaythah, Iraq', 31.525502, 45.200936),
//     City('At-Tarmiyah, Iraq', 33.6732479, 44.3614875),
//     City('Baghdad, Iraq', 33.312806, 44.361488),
//     City('Balad, Iraq', 34.007622, 44.148291),
//     City('Baqubah, Iraq', 33.759641, 44.606658),
//     City('Basra, Iraq', 30.508103, 47.783489),
//     City('Bayji, Iraq', 35.018003, 43.445215),
//     City('Baynjiwayn, Iraq', 35.623872, 45.949148),
//     City('Bazwaya, Iraq', 36.36679668361421, 43.294666168417976),
//     City('Chamchamal, Iraq', 35.529211, 44.821728),
//     City('Diyala, Iraq', 33.966408, 44.916069),
//     City('Duhok, Iraq', 36.867905, 42.948857),
//     City('Erbil, Iraq', 36.206293, 44.008870),
//     City('Fallujah, Iraq', 33.344358, 43.781277),
//     City('Ghazali, Iraq', 36.22115584387779, 43.98857755517819),
//     City('Hadithah, Iraq', 34.125183, 42.374164),
//     City('Hajiawa, Iraq', 36.240432628523486, 44.787549961936556),
//     City('Halabjah, Iraq', 35.165500, 45.989608),
//     City('Hawija, Iraq', 35.3248248, 43.7669217),
//     City('Hillah, Iraq', 32.477336, 44.427621),
//     City('Hit, Iraq', 33.643520, 42.825366),
//     City('Imam Qasim, Iraq', 35.475609, 44.401651),
//     City('Kalar, Iraq', 34.62949729962902, 45.3158789),
//     City('Karbala, Iraq', 32.606846, 44.010392),
//     City('Khalish, Iraq', 33.843044, 44.521936),
//     City('Khanaqin, Iraq', 34.354254, 45.383938),
//     City('Kifri, Iraq', 34.688673, 44.958016),
//     City('Kirkuk, Iraq', 35.465576, 44.380392),
//     City('Koysinceq, Iraq', 36.075092, 44.619937),
//     City('Kufa, Iraq', 32.047243, 44.370941),
//     City('Kut, Iraq', 32.516846, 45.846961),
//     City('Mandali, Iraq', 33.747758, 45.552322),
//     City('Mosul, Iraq', 36.356648, 43.164000),
//     City('Nahiyat al Fuhud, Iraq', 30.972394, 46.723675),
//     City('Nahiyat ash Shinafiyah, Iraq', 31.576137, 44.637358),
//     City('Nahiyat Ghammas, Iraq', 31.736093, 44.611360),
//     City('Nahiyat Saddat al Hindiyah, Iraq', 32.710402, 44.281059),
//     City('Najaf, Iraq', 32.027376, 44.333116),
//     City('Nasiriyah, Iraq', 31.044006799658224, 46.2575523),
//     City('Qalat Saleh, Iraq', 31.528272099629728, 47.293530399999995),
//     City('Qarah Qush, Iraq', 36.2694444, 43.377224),
//     City('Ramadi, Iraq', 33.435279, 43.281158),
//     City('Ranya, Iraq', 36.25652459976198, 44.88278869999999),
//     City('Rawah, Iraq', 34.478882, 41.914685),
//     City('Rawandiz, Iraq', 36.608538, 44.523869),
//     City('Rutba, Iraq', 33.036388, 40.283333),
//     City('Samarra, Iraq', 34.166004, 43.905515),
//     City('Sinah, Iraq', 33.759641, 44.606658),
//     City('Sinjar, Iraq', 36.314216, 41.862443),
//     City('Suleymaniyah, Iraq', 35.557045, 45.435943),
//     City('Soran, Iraq', 36.653242199806364, 44.5390147),
//     City('Sumar, Iraq', 32.151287799603296, 44.9991846),
//     City('Tozkhurmato, Iraq', 34.880964, 44.620763),
//     City('Tal Afar, Iraq', 36.3740433997747, 42.4434793),
//     City('Tallkayf, Iraq', 36.490774, 43.119972),
//     City('Tikrit, Iraq', 34.618720, 43.656722),
//     City('Umm Qasr, Iraq', 30.039768, 47.926767),
//     City('Zaxo, Iraq', 37.150462, 42.672677),
//   ];

//   void getPrayerTimes(String city, double latitude, double longitude) {
//     dayAR = _convertToArabicNumbers(hijriDate.hDay);
//     monthNameAR = arMonthNames[hijriDate.hMonth].toString();
//     yearAR = _convertToArabicNumbers(hijriDate.hYear);

//     CalculationParameters params;

//     // ==============================================================
//     // ============================= For Testing ====================
//     // ==============================================================
//     // latitude = 50; longitude = 34.6; //العشاء 21:44

//     Coordinates coordinates = Coordinates(latitude, longitude);
//     if (city == 'Akre') {
//       params = CalculationMethod.muslim_world_league
//           .getParameters()
//           .withMethodAdjustments(PrayerAdjustments(
//               fajr: 9, sunrise: 8, dhuhr: 7, asr: 7, maghrib: 5, isha: -4));
//     } else if (city == 'Duhok') {
//       params = CalculationMethod.muslim_world_league
//           .getParameters()
//           .withMethodAdjustments(PrayerAdjustments(
//               fajr: 3, sunrise: 5, dhuhr: 8, asr: 6, maghrib: 5, isha: 4));
//     } else if (city == 'Erbil') {
//       params = CalculationMethod.muslim_world_league
//           .getParameters()
//           .withMethodAdjustments(PrayerAdjustments(
//               fajr: 4, sunrise: 7, dhuhr: 10, asr: 1, maghrib: 4, isha: -4));
//     } else {
//       params = CalculationMethod.muslim_world_league
//           .getParameters()
//           .withMethodAdjustments(PrayerAdjustments(
//               fajr: 0, sunrise: 0, dhuhr: 0, asr: 0, maghrib: 0, isha: 0));
//     }

//     // Calculate prayer times
//     params.madhab = Madhab.shafi;
//     final dateTime = DateTime.now();
//     final dateComponents =
//         DateComponents(dateTime.year, dateTime.month, dateTime.day);

//     final prayerTimes = PrayerTimes(coordinates, dateComponents, params);

//     final nextPrayer = prayerTimes.nextPrayer();
//     final nextPrayerTime = prayerTimes.timeForPrayer(nextPrayer);

//     String remainingTime = '';
//     if (nextPrayerTime != null) {
//       final remainingDuration = nextPrayerTime.difference(DateTime.now());
//       remainingTime =
//           '${_convertToArabicNumbers(remainingDuration.inHours)}:${_convertToArabicNumbers(remainingDuration.inMinutes.remainder(60))}:${_convertToArabicNumbers(remainingDuration.inSeconds.remainder(60))}';
//     } else if (nextPrayer == Prayer.none && nextPrayerTime == null) {
//       // Calculate remaining time until Fajr time
//       final now = DateTime.now();
//       final fajrTime = prayerTimes.fajr;
//       Duration remainingDuration;

//       if (now.isBefore(fajrTime)) {
//         // If current time is before Fajr, carlculate emaining time until Fajr
//         remainingDuration = fajrTime.difference(now);
//       } else {
//         // If current time is after Fajr, calculate remaining time until next day's Fajr
//         final tomorrowFajr = prayerTimes.fajr.add(Duration(days: 1));
//         remainingDuration = tomorrowFajr.difference(now);
//       }

//       final remainingHours = _convertToArabicNumbers(remainingDuration.inHours);
//       final remainingMinutes =
//           _convertToArabicNumbers(remainingDuration.inMinutes.remainder(60));
//       final remainingSeconds =
//           _convertToArabicNumbers(remainingDuration.inSeconds.remainder(60));

//       final formattedRemainingTime =
//           '$remainingHours:$remainingMinutes:$remainingSeconds';
//       remainingTime = formattedRemainingTime;
//     }

//     _prayerTimes = prayerTimes;
//     if (nextPrayer == Prayer.none && nextPrayerTime == null) {
//       _nextPrayer =
//           'الفجر'; // If next prayer is not available, assume it's Fajr
//     } else {
//       _nextPrayer = nextPrayer.toString().split('.').last;
//       if (_nextPrayer == 'sunrise') {
//         _nextPrayer = 'الشروق';
//       } else if (_nextPrayer == 'dhuhr') {
//         _nextPrayer = 'الظهر';
//       } else if (_nextPrayer == 'asr') {
//         _nextPrayer = 'العصر';
//       } else if (_nextPrayer == 'maghrib') {
//         _nextPrayer = 'المغرب';
//       } else if (_nextPrayer == 'isha') {
//         _nextPrayer = 'العشاء';
//       } else {
//         _nextPrayer = 'الفجر';
//       }
//     }
//     _remainingTime = remainingTime;
//   }

//   String selectedCity = '';

//   Widget buildSearchAlertDialog(BuildContext context, Size size) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Drawer(
//         backgroundColor: Color.fromARGB(255, 29, 48, 36),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             SizedBox(
//               height: size.height / 6.5,
//               child: DrawerHeader(
//                 decoration: BoxDecoration(
//                   color: Color.fromARGB(255, 29, 48, 36),
//                 ),
//                 child: Text(
//                   'أختر المدينة',
//                   style: TextStyle(
//                       color: Colors.white, fontSize: size.height / 23),
//                 ),
//               ),
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: size.width / 20),
//               child: TypeAheadField<String>(
//                 textFieldConfiguration: TextFieldConfiguration(
//                   keyboardType: TextInputType.name,
//                   autofocus: false,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: size.height / 35,
//                   ),
//                   decoration: InputDecoration(
//                     hintStyle: TextStyle(
//                         color: Colors.white, fontSize: size.height / 35),
//                     hintText: 'البحث عن المدينة',
//                   ),
//                   controller: _textEditingController,
//                 ),
//                 suggestionsCallback: (pattern) {
//                   // Replace this with your logic to filter cities based on the pattern
//                   return cities
//                       .where((cityData) => cityData.name
//                           .toLowerCase()
//                           .contains(pattern.toLowerCase()))
//                       .map((cityData) => cityData.name)
//                       .toList();
//                 },
//                 itemBuilder: (context, suggestion) {
//                   return ListTile(
//                     title: Text(
//                       suggestion,
//                       style: TextStyle(
//                         fontSize: size.height / 37,
//                       ),
//                     ),
//                   );
//                 },
//                 onSuggestionSelected: (selected) {
//                   setState(() {
//                     selectedCity = selected;
//                     _textEditingController.text = selectedCity;
//                   });
//                 },
//               ),
//             ),
//             SizedBox(height: size.height / 35),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 ElevatedButton(
//                   style: ButtonStyle(
//                     backgroundColor: WidgetStatePropertyAll(Colors.white),
//                     padding: WidgetStatePropertyAll(EdgeInsets.symmetric(
//                         horizontal: size.height / 21,
//                         vertical: size.height / 150)),
//                     textStyle: WidgetStatePropertyAll(TextStyle(
//                       fontSize: size.height / 40,
//                       fontWeight: FontWeight.bold,
//                     )),
//                     foregroundColor: WidgetStatePropertyAll(Colors.black),
//                   ),
//                   onPressed: () {
//                     Navigator.of(context).pop(); // Close the AlertDialog
//                   },
//                   child: Text("إلغاء"),
//                 ),
//                 ElevatedButton(
//                   style: ButtonStyle(
//                     backgroundColor: WidgetStatePropertyAll(Colors.white),
//                     padding: WidgetStatePropertyAll(EdgeInsets.symmetric(
//                         horizontal: size.height / 25,
//                         vertical: size.height / 150)),
//                     textStyle: WidgetStatePropertyAll(TextStyle(
//                       fontSize: size.height / 40,
//                       fontWeight: FontWeight.bold,
//                     )),
//                     foregroundColor: WidgetStatePropertyAll(Colors.black),
//                   ),
//                   onPressed: () {
//                     if (selectedCity != '') {
//                       final cityData = cities.firstWhere(
//                           (cityData) => cityData.name == selectedCity);
//                       final parts = selectedCity.split(', ');
//                       setState(() {
//                         city = parts[0];
//                         country = parts[1];
//                         myLatitude = cityData.latitude;
//                         myLongitude = cityData.longitude;
//                         saveCity(city);
//                         saveLatitude(myLatitude);
//                         saveLongitude(myLongitude);
//                       });
//                       // Fetch prayer times for the selected city and country
//                       getPrayerTimes(city, myLatitude, myLongitude);
//                       Navigator.of(context).pop(); // Close the AlertDialog
//                       SettingsState().loadNotification();
//                       if (notificationSwitch == true) {
//                         myNotifications();
//                       } else {
//                         NotificationService().cancelAllNotifications();
//                       }
//                     }
//                   },
//                   child: Text("أختيار"),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     Size size = MediaQuery.of(context).size;
//     return Scaffold(
//       resizeToAvoidBottomInset:
//           false, // Add this line to prevent resizing when the keyboard appears
//       extendBodyBehindAppBar: true,
//       drawer: buildSearchAlertDialog(context, size),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         actions: [
//           IconButton(
//               onPressed: () {
//                 Navigator.push(context,
//                     MaterialPageRoute(builder: (context) => Settings()));
//               },
//               icon: Icon(Icons.settings))
//         ],
//         title: Text(
//           // city,
//           '$city, $country',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: size.height / 30,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//       body: Container(
//         decoration: BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/homePage.jpeg'),
//             fit: BoxFit.fill, // Set the fit property to BoxFit.cover
//           ),
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             // Top part of the screen with current time, remaining time, and progress
//             buildTopPart(size),
//             Text(
//               // Get the HijriDate
//               '$dayAR $monthNameAR $yearAR',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: size.height / 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             // Bottom part of the screen with prayer list
//             buildPrayerList(size),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget buildTopPart(Size size) {
//     return SizedBox(
//       // color: Colors.amberAccent,
//       height: size.height / 2.5, // Total height
//       width: size.width / 2,
//       child: Column(
//         children: [
//           SizedBox(height: size.height / 9), // Space at the top
//           Expanded(
//             child: SingleChildScrollView(
//               child: CircularPercentIndicator(
//                 footer: null,
//                 header: null,
//                 // fillColor: Colors.redAccent,
//                 radius: size.height / 7,
//                 lineWidth: size.height / 50,
//                 arcType: ArcType.FULL,
//                 percent: _progressValue,
//                 arcBackgroundColor: Colors.grey.withOpacity(0.3),
//                 startAngle: 270,
//                 circularStrokeCap: CircularStrokeCap.round,
//                 progressColor: Colors.green,
//                 center: Column(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     SizedBox(height: size.height / 20),
//                     Text(
//                       _nextPrayer,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: size.height / 19,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       _remainingTime,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: size.height / 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       'الوقت المتبقي',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: size.height / 33,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget buildPrayerList(Size size) {
//     return Expanded(
//       child: SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: size.width / 10),
//           child: Column(
//             children: List.generate(prayerNames.length, (index) {
//               String prayerName = prayerNamesAR[index];
//               String prayerTime = '';

//               if (index == 0) {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.fajr.hour)}:${_convertToArabicNumbers(_prayerTimes.fajr.minute)}';
//               } else if (index == 1) {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.sunrise.hour)}:${_convertToArabicNumbers(_prayerTimes.sunrise.minute)}';
//               } else if (index == 2) {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.dhuhr.hour)}:${_convertToArabicNumbers(_prayerTimes.dhuhr.minute)}';
//               } else if (index == 3) {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.asr.hour)}:${_convertToArabicNumbers(_prayerTimes.asr.minute)}';
//               } else if (index == 4) {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.maghrib.hour)}:${_convertToArabicNumbers(_prayerTimes.maghrib.minute)}';
//               } else {
//                 prayerTime =
//                     '${_convertToArabicNumbers(_prayerTimes.isha.hour)}:${_convertToArabicNumbers(_prayerTimes.isha.minute)}';
//               }
//               return Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   Text(
//                     prayerTime,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: size.height / 25,
//                     ),
//                   ),
//                   Text(
//                     prayerName,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: size.height / 25,
//                     ),
//                   ),
//                 ],
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
// }
