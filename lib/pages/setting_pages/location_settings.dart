import 'package:bang/pages/setting_pages/locations.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LocationSettings extends StatefulWidget {
  const LocationSettings({super.key});

  @override
  State<LocationSettings> createState() => _LocationSettingsPageState();
}

class _LocationSettingsPageState extends State<LocationSettings> {
  int selectedCityIndex = defaultCityIndex();

  @override
  void initState() {
    super.initState();
    _loadSelectedCityIndex();
  }

  Future<void> _loadSelectedCityIndex() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getInt('selected_city_index');
    final safeIndex = (saved == null || saved < 0 || saved >= kurdishCities.length)
        ? defaultCityIndex()
        : saved;

    setState(() => selectedCityIndex = safeIndex);
  }

  Future<void> _saveSelectedCityIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selected_city_index', index);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('ضبط المنطقة', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
      body: SafeArea(
        child: Container(
          height: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/islamicBackgrownd.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: ListView.builder(
            itemCount: kurdishCities.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  elevation: 0.5,
                  color: Colors.black,
                  child: ListTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          kurdishCities[index].name,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: size.width / 25,
                          ),
                        ),
                      ],
                    ),
                    leading: Radio<int>(
                      groupValue: selectedCityIndex,
                      value: index,
                      activeColor: Colors.white,
                      fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                        if (states.contains(WidgetState.disabled)) {
                          return Colors.white.withOpacity(.32);
                        }
                        return Colors.white;
                      }),
                      onChanged: (value) async {
                        if (value == null) return;
                        setState(() => selectedCityIndex = value);
                        await _saveSelectedCityIndex(value);

                        // Optional: go back immediately after choosing
                        // Navigator.pop(context);
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
