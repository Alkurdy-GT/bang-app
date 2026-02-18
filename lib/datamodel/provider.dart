import 'package:flutter/material.dart';

//.........................................................................application provider
class Variables with ChangeNotifier {
  // String moAzinName = 'مشاري بن راشد العفاسي';
  // String get moAzinNameGetter => moAzinName;
  // getMoAzin(int index) {
  //   for (int i = 0; i < cardDataList.length; i++) {
  //     if (cardDataList[index]==i) {
  //       moAzinName = cardDataList[i].title;
  //       break;
  //     } else {
  //       moAzinName = 'مشاري بن راشد العفاسي';
  //     }
  //   }
  // }

  bool sound = true;
  bool get soundGetter => sound;
  saveSound(bool sounds) {
    sound = sounds;
    notifyListeners();
  }

  bool vibration = true;
  bool get vibrationGetter => vibration;
  saveVibration(bool vibrations) {
    vibration = vibrations;
    notifyListeners();
  }

  bool notification = true;
  bool get notificationGetter => sound;
  saveNotification(bool notifications) {
    notification = notifications;
    notifyListeners();
  }

  void saveCity(String newCity) {}

  void saveNotificationsIcons(bool newNotif1, bool newNotif2, bool newNotif3,
      bool newNotif4, bool newNotif5, bool newNotif6) {}
}
