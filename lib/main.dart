import 'package:flutter/material.dart';
import 'study_planner_screen.dart';

void main() {
  runApp(StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Planner Generator',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: StudyPlannerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
