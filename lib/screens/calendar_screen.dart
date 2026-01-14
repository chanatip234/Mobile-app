import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  Map<String, dynamic> healthLogs = {};
  Map<String, dynamic> moodLogs = {};
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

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
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Calendar"),
        backgroundColor: Colors.grey[100],
        elevation: 0,
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.yellow[200],
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(height: 20),
          _buildSelectedDayLog()
        ],
      ),
    );
  }

  Widget _buildSelectedDayLog() {
    if (_selectedDay == null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          "เลือกวันที่เพื่อดูข้อมูล",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );
    }

    String selectedDateKey = _selectedDay!.toIso8601String().split('T')[0];
    var log = healthLogs[selectedDateKey];
    var mood = moodLogs[selectedDateKey];

    if (log == null && mood == null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          "ไม่มีข้อมูลสำหรับวันนี้",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (mood != null) ...[
                Text("\u2022 อารมณ์: ${mood["mood"]}", style: TextStyle(fontSize: 16)),
                if (mood["activities"] != null && (mood["activities"] as List).isNotEmpty) ...[
                  Text("\u2022 กิจกรรม: ${(mood["activities"] as List).join(", ")}", style: TextStyle(fontSize: 16)),
                ],
                if (mood["note"] != null && (mood["note"] as String).isNotEmpty) ...[
                  Text("\u2022 โน้ต: ${mood["note"]}", style: TextStyle(fontSize: 16)),
                ],
                SizedBox(height: 8),
              ],
              if (log != null) ...[
                Text("\u2022 น้ำหนัก: ${log["weight"]} kg", style: TextStyle(fontSize: 16)),
                Text("\u2022 ดื่มน้ำ: ${log["water"]} ลิตร", style: TextStyle(fontSize: 16)),
                Text("\u2022 นอนหลับ: ${log["sleep"]} ชั่วโมง", style: TextStyle(fontSize: 16)),
                Text("\u2022 อาหาร: ${log["meals"]} มื้อ", style: TextStyle(fontSize: 16)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
