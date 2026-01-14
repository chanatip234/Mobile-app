import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MoodDetailScreen extends StatefulWidget {
  final String selectedMood;

  MoodDetailScreen({required this.selectedMood});

  @override
  _MoodDetailScreenState createState() => _MoodDetailScreenState();
}

class _MoodDetailScreenState extends State<MoodDetailScreen> {
  List<String> selectedActivities = [];
  TextEditingController noteController = TextEditingController();

  final List<Map<String, dynamic>> activities = [
    {"label": "Family", "icon": Icons.family_restroom},
    {"label": "Friends", "icon": Icons.group},
    {"label": "Exercise", "icon": Icons.fitness_center},
    {"label": "Relax", "icon": Icons.spa},
    {"label": "Movies", "icon": Icons.movie},
    {"label": "Gaming", "icon": Icons.sports_esports},
    {"label": "Read", "icon": Icons.book},
    {"label": "Sleep Early", "icon": Icons.bedtime},
    {"label": "Eat Healthy", "icon": Icons.restaurant},
    {"label": "Shopping", "icon": Icons.shopping_cart},
  ];

  Future<void> _saveMoodDetails() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];

    Map<String, dynamic> fullMoodData = {
      "mood": widget.selectedMood,
      "activities": selectedActivities,
      "note": noteController.text,
    };

    String? moodData = prefs.getString('moodLogs');
    Map<String, dynamic> moodLogs = moodData != null ? jsonDecode(moodData) : {};

    moodLogs[today] = fullMoodData;

    await prefs.setString('moodLogs', jsonEncode(moodLogs));

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("บันทึกอารมณ์และกิจกรรมเรียบร้อยแล้ว!")),
    );
  }

  void _toggleActivity(String label) {
    setState(() {
      if (selectedActivities.contains(label)) {
        selectedActivities.remove(label);
      } else {
        selectedActivities.add(label);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("กิจกรรมของคุณ"),
        backgroundColor: Colors.grey[100],
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("คุณทำอะไรบ้างวันนี้?", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: activities.map((activity) {
                bool isSelected = selectedActivities.contains(activity["label"]);
                return GestureDetector(
                  onTap: () => _toggleActivity(activity["label"]),
                  child: Chip(
                    label: Text(activity["label"]),
                    avatar: Icon(activity["icon"], color: isSelected ? Colors.white : Colors.black),
                    backgroundColor: isSelected ? Colors.blueAccent : Colors.grey[200],
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 30),
            Text("เพิ่มเติม (โน้ต)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                hintText: "เขียนความรู้สึกหรือเหตุการณ์เพิ่มเติม...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              maxLines: 4,
            ),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveMoodDetails,
                child: Text("บันทึก", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
