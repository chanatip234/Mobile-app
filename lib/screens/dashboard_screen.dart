import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'mood_detail_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic> healthLogs = {};
  Map<String, dynamic> moodLogs = {};
  String todayMood = "";

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? healthData = prefs.getString('healthLogs');
    String? moodData = prefs.getString('moodLogs');

    setState(() {
      if (healthData != null) {
        healthLogs = jsonDecode(healthData);
      }
      if (moodData != null) {
        moodLogs = jsonDecode(moodData);
        todayMood = moodLogs[_todayKey()]?['mood'] ?? "";
      }
    });
  }

  String _todayKey() {
    return DateTime.now().toIso8601String().split('T')[0];
  }

  String _generateInsight() {
    String today = _todayKey();
    var todayLog = healthLogs[today];

    if (todayLog == null) {
      return "เริ่มบันทึกสุขภาพเพื่อรับคำแนะนำวันนี้นะ!";
    }

    if ((todayLog["water"] ?? 0) < 1.5) {
      return "วันนี้คุณดื่มน้ำน้อย ดื่มน้ำเพิ่มเพื่อสุขภาพที่ดีนะ!";
    } else if ((todayLog["sleep"] ?? 0) < 7) {
      return "วันนี้คุณนอนหลับน้อย พยายามพักผ่อนให้เพียงพอนะ!";
    } else if ((todayLog["meals"] ?? 0) < 3) {
      return "อย่าลืมทานอาหารให้ครบ 3 มื้อนะ!";
    } else {
      return "สุดยอดเลย! วันนี้คุณดูแลตัวเองได้ดีมาก ๆ แล้ว!";
    }
  }

  void _navigateToMoodDetail(String mood) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MoodDetailScreen(selectedMood: mood),
      ),
    ).then((_) => _loadLogs());
  }

  @override
  Widget build(BuildContext context) {
    String today = _todayKey();
    var todayLog = healthLogs[today];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Dashboard"),
        backgroundColor: Colors.grey[100],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "วันนี้คุณรู้สึกอย่างไรบ้าง?",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMoodIcon(Icons.sentiment_very_dissatisfied, "แย่มาก"),
                  _buildMoodIcon(Icons.sentiment_dissatisfied, "ไม่ดี"),
                  _buildMoodIcon(Icons.sentiment_neutral, "เฉยๆ"),
                  _buildMoodIcon(Icons.sentiment_satisfied, "ดี"),
                  _buildMoodIcon(Icons.sentiment_very_satisfied, "เยี่ยม!"),
                ],
              ),
              if (todayMood.isNotEmpty) ...[
                SizedBox(height: 12),
                Center(
                  child: Text("อารมณ์วันนี้: $todayMood", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
              SizedBox(height: 30),
              Text(
                "สถานะสุขภาพวันนี้",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              _buildStatusCard("น้ำที่ดื่ม", todayLog != null ? "${todayLog["water"]} ลิตร" : "ไม่มีข้อมูล", Icons.local_drink, Colors.blueAccent),
              _buildStatusCard("การนอนหลับ", todayLog != null ? "${todayLog["sleep"]} ชั่วโมง" : "ไม่มีข้อมูล", Icons.nightlight_round, Colors.indigo),
              _buildStatusCard("อาหาร", todayLog != null ? "${todayLog["meals"]} มื้อ" : "ไม่มีข้อมูล", Icons.restaurant, Colors.orangeAccent),
              SizedBox(height: 30),
              Text(
                "คำแนะนำวันนี้",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.yellow[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _generateInsight(),
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodIcon(IconData icon, String label) {
    return GestureDetector(
      onTap: () => _navigateToMoodDetail(label),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[200],
            child: Icon(icon, size: 32, color: Colors.black87),
          ),
          SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 12))
        ],
      ),
    );
  }

  Widget _buildStatusCard(String title, String subtitle, IconData icon, Color color) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        tileColor: Colors.white,
      ),
    );
  }
}
