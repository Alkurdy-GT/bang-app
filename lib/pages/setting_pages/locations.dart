class CityLocation {
  final String name;
  final double lat;
  final double lon;
  final bool isDefault;

  const CityLocation(this.name, this.lat, this.lon, {this.isDefault = false});
}

const List<CityLocation> kurdishCities = [
  // Kurdistan Region
  CityLocation('هولير', 36.1911, 44.0092),
  CityLocation('دهوك', 36.8667, 42.9833, isDefault: true),
  CityLocation('السليمانية', 35.5610, 45.4400),
  CityLocation('حلبجة', 35.1770, 45.9860),
  CityLocation('زاخو', 37.1445, 42.6872),
  CityLocation('رانيا', 36.2550, 44.8830),
  CityLocation('سوران', 36.6532, 44.5441),
  CityLocation('كويسنجق', 36.0833, 44.6283),
  CityLocation('قلعة دزة', 36.1914, 45.0886),
  CityLocation('جمجمال', 35.5333, 44.8333),

  // Central Iraq
  CityLocation('بغداد', 33.3152, 44.3661),
  CityLocation('الفلوجة', 33.3491, 43.7850),
  CityLocation('الرمادي', 33.4206, 43.3077),
  CityLocation('سامراء', 34.1980, 43.8743),
  CityLocation('تكريت', 34.6071, 43.6784),
  CityLocation('بعقوبة', 33.7466, 44.6437),
  CityLocation('الحلة', 32.4721, 44.4217),
  CityLocation('الكوت', 32.5128, 45.8183),
  CityLocation('الديوانية', 31.9929, 44.9255),

  // South Iraq
  CityLocation('النجف', 31.9996, 44.3197),
  CityLocation('كربلاء', 32.6160, 44.0249),
  CityLocation('البصرة', 30.5085, 47.7804),
  CityLocation('الناصرية', 31.0466, 46.2663),
  CityLocation('العمارة', 31.8417, 47.1512),
  CityLocation('السماوة', 31.3092, 45.2803),

  // North Iraq
  CityLocation('الموصل', 36.3350, 43.1189),
  CityLocation('تلعفر', 36.3790, 42.4515),
  CityLocation('سنجار', 36.3242, 41.8750),
  CityLocation('الحمدانية', 36.2700, 43.3730),
  CityLocation('كركوك', 35.4681, 44.3922),
];

int defaultCityIndex() {
  final i = kurdishCities.indexWhere((c) => c.isDefault);
  return i == -1 ? 0 : i;
}
