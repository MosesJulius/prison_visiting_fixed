// lib/screens/registered_visitors/widgets/visitor_card.dart
import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/register_visitor.dart';

class VisitorCard extends StatelessWidget {
  final RegisteredVisitor visitor;

  const VisitorCard({super.key, required this.visitor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FullName: ${visitor.fullName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Email: ${visitor.email}'),
            const SizedBox(height: 4),
            Text('Password: ${visitor.password}'),
          ],
        ),
      ),
    );
  }
}
