import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class BMICalculatorScreen extends StatefulWidget {
  @override
  _BMICalculatorScreenState createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  bool isMale = true;
  double height = 170;
  int weight = 70;
  int age = 25;

  void calculateBMI() async {
    double bmi = weight / ((height / 100) * (height / 100));
    String category = getBMICategory(bmi);

    await saveBMIToLogs(bmi);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("ผลลัพธ์ BMI"),
          content: Text(
            "BMI ของคุณคือ: ${bmi.toStringAsFixed(1)}\nสถานะ: $category",
            style: TextStyle(fontSize: 18),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("ตกลง"),
            ),
          ],
        );
      },
    );
  }

  Future<void> saveBMIToLogs(double bmi) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split('T')[0];

    String? healthData = prefs.getString('healthLogs');
    Map<String, dynamic> healthLogs = healthData != null ? jsonDecode(healthData) : {};

    var todayLog = healthLogs[today] ?? {};
    todayLog["bmi"] = bmi.toStringAsFixed(1);

    healthLogs[today] = todayLog;

    await prefs.setString('healthLogs', jsonEncode(healthLogs));
  }

  String getBMICategory(double bmi) {
    if (bmi < 18.5) return "น้ำหนักต่ำกว่าเกณฑ์";
    if (bmi < 24.9) return "น้ำหนักปกติ";
    if (bmi < 29.9) return "น้ำหนักเกิน";
    return "อ้วน";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("BMI CALCULATOR"),
        centerTitle: true,
        backgroundColor: Colors.grey[300],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildGenderCard(Icons.female, "Female", !isMale),
                _buildGenderCard(Icons.male, "Male", isMale),
              ],
            ),
            SizedBox(height: 30),
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  Text("HEIGHT", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text("${height.round()} cm", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.purple)),
                  Slider(
                    value: height,
                    min: 100,
                    max: 220,
                    activeColor: Colors.purple,
                    onChanged: (value) {
                      setState(() {
                        height = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildWeightAgeControl("WEIGHT", weight, () {
                  setState(() => weight++);
                }, () {
                  setState(() => weight--);
                }),
                _buildWeightAgeControl("AGE", age, () {
                  setState(() => age++);
                }, () {
                  setState(() => age--);
                }),
              ],
            ),
            Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.purple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: calculateBMI,
                child: Text("Calculate BMI", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildGenderCard(IconData icon, String label, bool selected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          isMale = (label == "Male");
        });
      },
      child: Container(
        width: 130,
        height: 130,
        decoration: BoxDecoration(
          color: selected ? Colors.purple[100] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.purple, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.purple),
            SizedBox(height: 10),
            Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightAgeControl(String label, int value, VoidCallback onIncrement, VoidCallback onDecrement) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text("$value", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onDecrement,
                icon: Icon(Icons.remove_circle, color: Colors.purple, size: 32),
              ),
              IconButton(
                onPressed: onIncrement,
                icon: Icon(Icons.add_circle, color: Colors.purple, size: 32),
              ),
            ],
          )
        ],
      ),
    );
  }
}
