import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/constants.dart';

class VisitorCard extends StatelessWidget {
  final Map<String, dynamic> visitor;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onView;

  const VisitorCard({
    super.key,
    required this.visitor,
    required this.onApprove,
    required this.onReject,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (visitor['status']) {
      case 'Approved':
        statusColor = Colors.green;
        break;
      case 'Pending':
        statusColor = Colors.orange;
        break;
      case 'Rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: AssetImage(visitor['image']),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visitor['name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Relation: ${visitor['relation']}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    visitor['status'],
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: statusColor,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Last Visit: ${visitor['lastVisit']}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                Text(
                  'Total Visits: ${visitor['totalVisits']}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (visitor['status'] == 'Pending') ...[
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: onReject,
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: visitor['status'] == 'Pending'
                        ? kPrimaryColor
                        : Colors.grey,
                  ),
                  onPressed: visitor['status'] == 'Pending' ? onApprove : null,
                  child: Text(
                    visitor['status'] == 'Pending' ? 'Approve' : 'Approved',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.visibility),
                  color: kPrimaryColor,
                  onPressed: onView,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
