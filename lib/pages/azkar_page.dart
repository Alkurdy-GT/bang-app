// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:bang/pages/azkar_tabs/readAzkars.dart';
import 'package:flutter/material.dart';

class AzkarPage extends StatefulWidget {
  const AzkarPage({super.key});

  @override
  State<AzkarPage> createState() => _AzkarPageState();
}

class _AzkarPageState extends State<AzkarPage> {
  //my tabs
  // List<Widget> myTabs = [
  //   //azkar sabah tab
  //   MyTab(
  //     iconPath: 'assets/morning.png',
  //     namePath: 'أذكار الصباح',
  //   ),

  //   //azkar masaa tab
  //   MyTab(
  //     iconPath: 'assets/moon.png',
  //     namePath: 'أذكار المساء',
  //   ),

  //   //other azkar tab
  //   MyTab(
  //     iconPath: 'assets/tasbih.png',
  //     namePath: 'أذكار',
  //   ),
  // ];
  final List<String> items = [
    'أذكار الصباح',
    'أذكار المساء',
    'أسماء الله',
    'أذكار النوم',
    'أذكار بعد الصلاة',
    'أذكار الإستيقاظ من النوم',
    'تسابيح',
    // 'أذكار الصلاة',
  ];

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    // second design without tabs>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
            image: DecorationImage(
          image: AssetImage('assets/homePage.jpeg'),
          fit: BoxFit.fill,
        )),
        child: Padding(
          padding: EdgeInsets.only(
              left: size.width / 15,
              right: size.width / 10,
              top: size.height / 13,
              bottom: size.height / 14),
          child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (BuildContext context, int index) {
                return ListTile(
                  title: Container(
                      padding: EdgeInsets.only(
                          right: size.width / 10,
                          top: size.height / 150,
                          bottom: size.height / 150),
                      decoration: BoxDecoration(
                          color: Colors.white12,
                          border: Border.all(),
                          borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(size.width / 50),
                            child: Icon(
                              Icons.keyboard_arrow_left_rounded,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            items[index],
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: size.width / 23,
                                fontWeight: FontWeight.bold),
                            textDirection: TextDirection.rtl,
                          ),
                          // IconButton(onPressed: () {

                          // }, 
                          // icon: Icon(Icons.play_arrow, color: Colors.white,))
                        ],
                      )),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ReadAzkars(index, items[index]))),
                );
              }),
        ),
      ),
    );
    // first design with tabs>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
    // return DefaultTabController(
    //   length: myTabs.length,
    //   child: Scaffold(
    //     appBar: null,
    //     body: Container(
    //       decoration: BoxDecoration(
    //         image: DecorationImage(
    //           opacity: .3,
    //           image: AssetImage('assets/tabBackground.jpg'),
    //           fit: BoxFit.cover,
    //         )
    //       ),
    //       child: Column(
    //         crossAxisAlignment: CrossAxisAlignment.stretch,
    //         children: [
    //           //tab bar
    //           TabBar(tabs: myTabs),
    //           //tab bar view
    //           Expanded(
    //             child: TabBarView(
    //               children: [

    //                 AzkarSabah(),

    //                 AzkarMasaa(),

    //                 OtherAzkar(),

    //               ],
    //             )
    //           )
    //         ],
    //       ),
    //     ),
    //   ),
    // );
  }
}
