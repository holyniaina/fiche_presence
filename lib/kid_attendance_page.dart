import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'dart:convert';

class KidAttendancePage extends StatefulWidget {
  final Map<String, dynamic> kid;

  const KidAttendancePage({
    super.key,
    required this.kid,
  });

  @override
  State<KidAttendancePage> createState() => _KidAttendancePageState();
}

class _KidAttendancePageState extends State<KidAttendancePage> {
  final Map<String, bool> attendance = {};

  @override
  void initState() {
    super.initState();
    loadAttendance();
  }

  List<DateTime> getSundays() {
    final now = DateTime.now();

    final firstDay = DateTime(now.year - 1, 10, 1); // October last year
    final lastDay = DateTime(now.year, 8, 31);      // August this year

    List<DateTime> sundays = [];

    DateTime day = firstDay;

    while (day.weekday != DateTime.sunday) {
      day = day.add(const Duration(days: 1));
    }

    while (!day.isAfter(lastDay)) {
      sundays.add(day);
      day = day.add(const Duration(days: 7));
    }

    return sundays;
  }

  Future<void> loadAttendance() async {
    for (final sunday in getSundays()) {
      final dateKey =
          "${sunday.year}-${sunday.month.toString().padLeft(2, '0')}-${sunday.day.toString().padLeft(2, '0')}";

      attendance[dateKey] =
      await DatabaseHelper.instance.getAttendance(
        widget.kid['id'],
        dateKey,
      );
    }

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> saveAttendance() async {
    for (final entry in attendance.entries) {
      await DatabaseHelper.instance.saveAttendance(
        widget.kid['id'],
        entry.key,
        entry.value,
      );
    }

    if (!mounted) return;
/*
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Attendance saved!"),
      ),
    );

    Navigator.pop(context);*/
    Navigator.pop(context);
    /* Convert attendance map to JSON
    final jsonAttendance = jsonEncode({
      "kidId": widget.kid['id'],
      "kidName": widget.kid['name'],
      "attendance": attendance,
    });*/
    // Show popup
    /*showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Attendance JSON"),
          content: SingleChildScrollView(
            child: Text(
              jsonAttendance,
              style: const TextStyle(
                fontSize: 12,
                fontFamily: "monospace",
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // close popup
                Navigator.pop(context); // go back
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );*/
  }

  @override
  Widget build(BuildContext context) {
    final sundays = getSundays();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kid['name']),
      ),
      body: ListView.builder(
        itemCount: sundays.length,
        itemBuilder: (context, index) {
          final date = sundays[index];

          final dateKey =
              "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

          return CheckboxListTile(
            title: Text(
              "${date.day}/${date.month}/${date.year}",
            ),
            value: attendance[dateKey] ?? false,
            onChanged: (value) {
              setState(() {
                attendance[dateKey] = value ?? false;
              });
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: saveAttendance,
            child: const Text("Save"),
          ),
        ),
      ),
    );
  }
}