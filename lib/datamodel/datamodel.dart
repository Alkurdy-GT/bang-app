class AzkarItem {
  String zikr;
  String numberOfTimes;
  String benefitOfIt;
  String additionalInfo;

  AzkarItem(
      this.zikr, this.numberOfTimes, this.benefitOfIt, this.additionalInfo);
}

class Azkars {
  String name;
  List<Map<String, String>> zikr;

  Azkars(this.name, this.zikr);
}

class MoAzin {
  final String title;
  bool isHighlighted;
  String sound;
  bool playing;

  MoAzin(this.title, this.isHighlighted, this.sound, this.playing);
}

class Location {
  final String location;
  bool isHighlighted;

  Location(this.location, this.isHighlighted);
}
