import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/screen/navigation_drawer_screen.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  // Example schedule data: days and available time slots
  final List<Map<String, dynamic>> schedule = const [
    {
      'day': 'Monday',
      'slots': ['09:00 - 10:00', '10:30 - 11:30', '14:00 - 15:00'],
    },
    {
      'day': 'Tuesday',
      'slots': ['09:00 - 10:00', '11:00 - 12:00', '15:00 - 16:00'],
    },
    {
      'day': 'Wednesday',
      'slots': ['10:00 - 11:00', '13:00 - 14:00'],
    },
    {
      'day': 'Thursday',
      'slots': ['09:30 - 10:30', '12:00 - 13:00', '16:00 - 17:00'],
    },
    {
      'day': 'Friday',
      'slots': ['09:00 - 10:00', '11:00 - 12:00', '14:00 - 15:00'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visiting Schedule')),
      drawer: NavigationDrawerSScreen(),
      body: ListView.builder(
        itemCount: schedule.length,
        itemBuilder: (context, index) {
          final daySchedule = schedule[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ExpansionTile(
              title: Text(
                daySchedule['day'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              children: [
                ...daySchedule['slots'].map<Widget>(
                  (slot) => ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(slot),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
