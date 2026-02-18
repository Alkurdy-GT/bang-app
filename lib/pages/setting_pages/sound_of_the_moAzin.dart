import 'package:bang/pages/settings.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../datamodel/datamodel.dart';

final List<MoAzin> cardDataList = [
  MoAzin('مشاري بن راشد العفاسي (الفجر)', true,
      'mshari_bn_rashid_alafasi_fajr.mp3', false),
  MoAzin('رابح بن دراح الجزائري', false, 'rabh_bn_darah_aljazairi.mp3', false),
  MoAzin('أحمد الكردي', false, 'ahmed_alkurdy.mp3', false),
  MoAzin('عبدالباصد عبدالصمد', false, 'abdolmbasit_abdolsamad.mp3', false),
  MoAzin('عبدالمنعم عبدالمبدئ', false, 'abdolmonam_abdolmabdai.mp3', false),
  MoAzin('علي بن احمد مكة', false, 'ali_bn_ahmad_maka.mp3', false),
  MoAzin('منصورالزهراني', false, 'mansor_alzahrani.mp3', false),
  MoAzin('ناصر القطامي', false, 'nasir_alqatami.mp3', false),
  MoAzin('محسن كارا التركي', false, 'Muhsin_Kara_Suudi_Arabistan.mp3', false),
];

int selectedRadioIndex = 0;

class MoAzinSettingPage extends StatefulWidget {
  const MoAzinSettingPage({super.key});
  @override
  State<MoAzinSettingPage> createState() => MoAzinSettingPageState();
}

class MoAzinSettingPageState extends State<MoAzinSettingPage> {
  final AudioPlayer _player = AudioPlayer();

  int? _currentPlayingIndex; // which item is currently playing

  @override
  void initState() {
    super.initState();
    loadMoAzinData(); // Load the saved value from SharedPreferences

    _player.playerStateStream.listen((state) async {
    if (state.processingState == ProcessingState.completed) {
      await _player.stop();

      if (!mounted) return;
      setState(() {
        _currentPlayingIndex = null;
        for (final item in cardDataList) {
          item.playing = false;
        }
      });
    }
  });

  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  loadMoAzinData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedRadioIndex = prefs.getInt('MoAzin') ??
          0; // Get the saved value or use 0 as default
    });
  }

  saveMoAzinData(int newIndex) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setInt('MoAzin', newIndex);
  }

  // final assetsAudioPlayer = AssetsAudioPlayer();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white, //change your color here
        ),
        backgroundColor: Colors.black,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'ضبط المؤذن',
              style: TextStyle(color: Colors.white),
            ),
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
            itemCount: cardDataList.length,
            itemBuilder: (BuildContext context, int index) {
              final moazin = cardDataList[index];

              // is this the currently playing item?
              final bool isThisPlaying = _currentPlayingIndex == index;
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Card(
                  elevation: 0.5,
                  // color: Colors.orangeAccent[200],
                  color: Colors.black,
                  child: ListTile(
                      title: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            cardDataList[index].title,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: size.width / 25),
                          ),
                        ],
                      ),
                      leading: Radio(
                        groupValue: selectedRadioIndex,
                        value: index,
                        activeColor: Colors.white,
                        fillColor: WidgetStateProperty.resolveWith<Color>(
                            (Set<WidgetState> states) {
                          if (states.contains(WidgetState.disabled)) {
                            return Colors.white.withOpacity(.32);
                          }
                          return Colors.white;
                        }),
                        onChanged: (value) {
                          setState(() {
                            selectedRadioIndex = value!;
                            saveMoAzinData(
                                value); // Save the new value to SharedPreferences
                            for (int i = 0; i < cardDataList.length; i++) {
                              cardDataList[i].isHighlighted = i == value;
                            }
                          });
                        },
                      ),
                      // trailing: Controls(audioPlayer: _audioPlayer),
                      trailing: IconButton(
                        icon: cardDataList[index].playing
                            ? const Icon(Icons.pause, color: Colors.white)
                            : const Icon(Icons.play_arrow, color: Colors.white),
                        onPressed: () async {
                          // Restart global sound switch from settings
                          if (!soundSwitch) {
                            // Optional: show a message instead of silently doing nothing
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('الرجاء تفعيل الصوت من الإعدادات')),
                            );
                            return;
                          }

                          // save the old value BEFORE we change anything
                          final bool wasPlaying = cardDataList[index].playing;

                          setState(() {
                            for (int i = 0; i < cardDataList.length; i++) {
                              cardDataList[i].playing = false;
                            }
                            cardDataList[index].playing =
                                !wasPlaying; //toggle this one
                          });

                          if (wasPlaying) {
                            // It was playing -> stop it
                            await _player.stop();
                            setState(() {
                            _currentPlayingIndex = null;
                            });
                          } else {
                            // it was NOT playing -> stop any other audio and play this one
                            await _player.stop();
                            await _player.setAsset(
                                'sounds/${cardDataList[index].sound}');
                            await _player.play();
                            setState(() {
                              _currentPlayingIndex = index;
                            });

                          }

                          
                        },
                      )),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
