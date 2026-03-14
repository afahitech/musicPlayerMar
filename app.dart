
import 'package:flutter/material.dart';

import 'media_player_screen.dart';
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Media Player',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MediaPlayerScreen(),
    );
  }
}
