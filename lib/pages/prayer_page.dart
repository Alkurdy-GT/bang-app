import 'dart:async';
import 'package:bang/pages/setting_pages/locations.dart';
import 'package:bang/pages/settings.dart';
import 'package:bang/pages/tabs/noty.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:adhan_dart/adhan_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';

class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});

  @override
  State<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  Position? _position;
  PrayerTimes? _prayerTimes;
  Timer? _countdownTimer;
  Duration _timeToNext = Duration.zero;
  String _nextPrayerName = '';
  String _selectedCityName = kurdishCities[defaultCityIndex()].name;

  late tz.Location _tzLocation;

  final Map<String, String> prayerNamesAR = {
    'fajr': 'الفجر',
    'dhuhr': 'الظهر',
    'asr': 'العصر',
    'maghrib': 'المغرب',
    'isha': 'العشاء',
  };

  String _getArabicPrayerName(Prayer prayer) {
    final rawName = prayer.name;
    final baseName = rawName.replaceAll('After', '').replaceAll('Before', '');
    return prayerNamesAR[baseName] ?? baseName;
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<bool> _userChoseCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('selected_city_index') != null;
  }

  Future<void> _initialize() async {
    tzdata.initializeTimeZones();
    _tzLocation = tz.getLocation('Asia/Baghdad'); // same for all Kurdish cities

    // 1) Load saved city (or last GPS)
    _position = await _loadLocationFromPrefs();
    if (_position != null) {
      await _calculatePrayerTimes();
      _startCountdownTimer();
    }

    // 2) Only use GPS if user did NOT pick a city
    final choseCity = await _userChoseCity();
    if (!choseCity) {
      await _getLocation();
      if (_position != null) {
        await _calculatePrayerTimes();
      }
    }
  }

  Future<void> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) return;

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }
    }

    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low);

    _position = position;
    await _saveLocationToPrefs(position);
  }

  Future<void> _saveLocationToPrefs(Position position) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('lat', position.latitude);
    await prefs.setDouble('lon', position.longitude);
  }

  Future<Position?> _loadLocationFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    final selectedCityIndex = prefs.getInt('selected_city_index');
    if (selectedCityIndex != null &&
        selectedCityIndex >= 0 &&
        selectedCityIndex < kurdishCities.length) {
      final city = kurdishCities[selectedCityIndex];

      setState(() {
        _selectedCityName = city.name;
      });

      return Position(
        latitude: city.lat,
        longitude: city.lon,
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        timestamp: DateTime.now(),
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
    }

    // fallback: last GPS stored
    final lat = prefs.getDouble('lat');
    final lon = prefs.getDouble('lon');
    if (lat == null || lon == null) return null;

    setState(() {
      _selectedCityName =
          kurdishCities[defaultCityIndex()].name; // default label
    });

    return Position(
      latitude: lat,
      longitude: lon,
      accuracy: 0,
      altitude: 0,
      heading: 0,
      speed: 0,
      speedAccuracy: 0,
      timestamp: DateTime.now(),
      altitudeAccuracy: 0,
      headingAccuracy: 0,
    );
  }

  Future<void> _calculatePrayerTimes() async {
    if (_position == null) return;

    final coordinates = Coordinates(_position!.latitude, _position!.longitude);
    final params = CalculationMethodParameters.egyptian();
    params.madhab = Madhab.shafi;

// Use this syntax to avoid the undefined_setter error
    params.adjustments[Prayer.fajr] = 8;
    params.adjustments[Prayer.dhuhr] = 7;
    params.adjustments[Prayer.asr] = 6;
    params.adjustments[Prayer.maghrib] = 6;
    params.adjustments[Prayer.isha] = 5;

    final now = tz.TZDateTime.from(DateTime.now(), _tzLocation);

    final pt = PrayerTimes(
      coordinates: coordinates,
      date: now,
      calculationParameters: params,
    );

    setState(() {
      _prayerTimes = pt;
    });
    // after setState, schedule notifications once using today's times
    final fajr = tz.TZDateTime.from(pt.timeForPrayer(Prayer.fajr), _tzLocation);
    final dhuhr =
        tz.TZDateTime.from(pt.timeForPrayer(Prayer.dhuhr), _tzLocation);
    final asr = tz.TZDateTime.from(pt.timeForPrayer(Prayer.asr), _tzLocation);
    final maghrib =
        tz.TZDateTime.from(pt.timeForPrayer(Prayer.maghrib), _tzLocation);
    final isha = tz.TZDateTime.from(pt.timeForPrayer(Prayer.isha), _tzLocation);

    await NotifyService.instance.reschedulePrayerNotifications(
      fajr: fajr,
      dhuhr: dhuhr,
      asr: asr,
      maghrib: maghrib,
      isha: isha,
    );
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_prayerTimes == null) return;

      final nowLocal = tz.TZDateTime.from(DateTime.now(), _tzLocation);

      final nextPrayer = _prayerTimes!.nextPrayer();
      final nextUtc = _prayerTimes!.timeForPrayer(nextPrayer);
      final nextLocal = tz.TZDateTime.from(nextUtc, _tzLocation);

      final diff = nextLocal.difference(nowLocal);

      setState(() {
        _timeToNext = diff.isNegative ? Duration.zero : diff;
        _nextPrayerName = _getArabicPrayerName(nextPrayer);
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final countdown = "${_timeToNext.inHours.toString().padLeft(2, '0')}:"
        "${(_timeToNext.inMinutes % 60).toString().padLeft(2, '0')}:"
        "${(_timeToNext.inSeconds % 60).toString().padLeft(2, '0')}";

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const Settings()),
              );

              _position = await _loadLocationFromPrefs();
              await _calculatePrayerTimes();
              _startCountdownTimer();
            },
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/homePage.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        child: _prayerTimes == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).padding.top + 80,
                    ),
                    Text(
                      'المنطقة: $_selectedCityName',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.height / 45,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'الصلاة القادمة: $_nextPrayerName',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.height / 35,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'الوقت المتبقي: $countdown',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.height / 30,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${DateFormat.jm().format(DateTime.now())}  :الوقت الحالي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.height / 40,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ...[
                      Prayer.fajr,
                      Prayer.dhuhr,
                      Prayer.asr,
                      Prayer.maghrib,
                      Prayer.isha
                    ].map((prayer) {
                      final utcTime = _prayerTimes!.timeForPrayer(prayer);
                      final localTime =
                          tz.TZDateTime.from(utcTime, _tzLocation);
                      final label = _getArabicPrayerName(prayer);

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat.jm().format(localTime),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: size.height / 35,
                                ),
                              ),
                              Text(
                                label,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: size.height / 35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
      ),
    );
  }
}
