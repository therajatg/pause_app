import 'package:flutter/material.dart';
import 'package:pause_app/app_selection_screen.dart';

void main() {
  runApp(
    MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: AppSelectionScreen(),
    ),
  );
}


//AppSelectionScreen