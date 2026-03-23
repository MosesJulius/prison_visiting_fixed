import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/constants.dart';

class UpcomingVisitsTable extends StatelessWidget {
  const UpcomingVisitsTable({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Upcoming Visits (Next 7 Days)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Visit ID')),
                  DataColumn(label: Text('Visitor')),
                  DataColumn(label: Text('Inmate')),
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Time')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: List<DataRow>.generate(
                  5,
                  (index) => DataRow(
                    cells: [
                      DataCell(Text('VIS-00${index + 1}')),
                      DataCell(Text('Visitor ${index + 1}')),
                      DataCell(Text('Inmate ${index + 1}')),
                      DataCell(Text('2023-06-${15 + index}')),
                      DataCell(Text('${10 + index}:00 AM')),
                      DataCell(
                        Chip(
                          label: Text(
                            ['Approved', 'Pending', 'Cancelled'][index % 3],
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: [
                            Colors.green,
                            Colors.orange,
                            Colors.red,
                          ][index % 3],
                        ),
                      ),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.visibility,
                                size: 18,
                                color: kPrimaryColor,
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                size: 18,
                                color: Colors.blue,
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.cancel,
                                size: 18,
                                color: Colors.red,
                              ),
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: const Text('View All Upcoming Visits'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
