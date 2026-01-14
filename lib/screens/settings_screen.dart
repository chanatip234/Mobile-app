import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ เพิ่ม FirebaseAuth
import 'auth_wrapper.dart'; // ✅ เพื่อกลับไปหน้า AuthWrapper

class SettingsScreen extends StatefulWidget {
  final Function(bool) toggleTheme;

  SettingsScreen({required this.toggleTheme});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;

  Future<void> _resetHealthData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('healthLogs');
    await prefs.remove('weightHistory');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("รีเซ็ตข้อมูลสุขภาพเรียบร้อยแล้ว!")),
    );
  }

  void _toggleNotifications(bool value) {
    setState(() {
      notificationsEnabled = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(notificationsEnabled ? "เปิดการแจ้งเตือนแล้ว" : "ปิดการแจ้งเตือนแล้ว")),
    );
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => AuthWrapper()),
      (Route<dynamic> route) => false,
    );
  }

  void _confirmSignOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ยืนยันการออกจากระบบ'),
        content: Text('คุณต้องการออกจากระบบหรือไม่?'),
        actions: [
          TextButton(
            child: Text('ยกเลิก'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text('ออกจากระบบ'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _signOut();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Settings"),
        backgroundColor: Colors.grey[100],
        elevation: 0,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          ListTile(
            leading: Icon(Icons.refresh, color: Colors.purple),
            title: Text("รีเซ็ตข้อมูลสุขภาพ", style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _resetHealthData,
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.notifications, color: Colors.orange),
            title: Text("การแจ้งเตือนสุขภาพ", style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Switch(
              value: notificationsEnabled,
              onChanged: _toggleNotifications,
              activeColor: Colors.black,
            ),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("ออกจากระบบ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            onTap: _confirmSignOut,
          ),
        ],
      ),
    );
  }
}
