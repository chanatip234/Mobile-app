import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ActivityScreen extends StatefulWidget {
  @override
  _ActivityScreenState createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TextEditingController weightController = TextEditingController();
  TextEditingController waterController = TextEditingController();
  TextEditingController sleepController = TextEditingController();
  TextEditingController mealController = TextEditingController();

  Map<String, dynamic> healthLogs = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? logs = prefs.getString('healthLogs');
    if (logs != null) {
      setState(() {
        healthLogs = jsonDecode(logs);
      });
    }
  }

  Future<void> _saveLog() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];

    healthLogs[today] = {
      "weight": double.tryParse(weightController.text) ?? 0,
      "water": double.tryParse(waterController.text) ?? 0,
      "sleep": double.tryParse(sleepController.text) ?? 0,
      "meals": int.tryParse(mealController.text) ?? 0,
    };

    await prefs.setString('healthLogs', jsonEncode(healthLogs));

    weightController.clear();
    waterController.clear();
    sleepController.clear();
    mealController.clear();

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("บันทึกสุขภาพวันนี้เรียบร้อยแล้ว!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Activity"),
        backgroundColor: Colors.grey[100],
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.black,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(text: "บันทึกสุขภาพ"),
            Tab(text: "ประวัติ"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRecordForm(),
          _buildLogHistory(),
        ],
      ),
    );
  }

  Widget _buildRecordForm() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _buildInputField(weightController, "น้ำหนักปัจจุบัน (kg)", TextInputType.number),
          SizedBox(height: 12),
          _buildInputField(waterController, "ดื่มน้ำวันนี้ (ลิตร)", TextInputType.number),
          SizedBox(height: 12),
          _buildInputField(sleepController, "นอนหลับวันนี้ (ชั่วโมง)", TextInputType.number),
          SizedBox(height: 12),
          _buildInputField(mealController, "มื้ออาหารที่รับประทาน (มื้อ)", TextInputType.number),
          SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveLog,
              child: Text("บันทึกข้อมูล", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, TextInputType inputType) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildLogHistory() {
    if (healthLogs.isEmpty) {
      return Center(
        child: Text("ยังไม่มีข้อมูลที่บันทึก", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: healthLogs.length,
      itemBuilder: (context, index) {
        String date = healthLogs.keys.elementAt(index);
        var log = healthLogs[date];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 8),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            title: Text("วันที่: $date", style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              "น้ำหนัก: ${log["weight"]} kg\nดื่มน้ำ: ${log["water"]} ลิตร\nนอนหลับ: ${log["sleep"]} ชม.\nอาหาร: ${log["meals"]} มื้อ",
            ),
            tileColor: Colors.white,
          ),
        );
      },
    );
  }
}