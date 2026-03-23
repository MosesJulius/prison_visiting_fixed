// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/register_visitor.dart';
import 'package:prison_visiting_fixed/registered_visitor_service.dart';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:http/http.dart' as http; // Add this import if not present

class RegisteredVisitorPage extends StatefulWidget {
  const RegisteredVisitorPage({super.key});

  @override
  State<RegisteredVisitorPage> createState() => _RegisteredVisitorPageState();
}

class _RegisteredVisitorPageState extends State<RegisteredVisitorPage> {
  late Future<List<RegisteredVisitor>> _visitorsFuture;
  List<RegisteredVisitor> _visitorsList = [];

  @override
  void initState() {
    super.initState();
    _loadRegisteredVisitors();
  }

  void _loadRegisteredVisitors() {
    setState(() {
      _visitorsFuture = RegisteredVisitorService.getAllRegisteredVisitors()
          .then((visitors) {
            _visitorsList = visitors;
            return visitors;
          });
    });
  }

  Future<void> _deleteVisitor(int id) async {
    try {
      final response = await http.delete(
        Uri.parse(
          '${ApiConfig.baseUrl}/register/register/delete/$id',
        ),
        headers: {'Accept': 'application/json'},
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _visitorsList.removeWhere((visitor) => visitor.id == id);
          _visitorsFuture = Future.value(_visitorsList);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor deleted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete visitor: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error deleting visitor: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.list_alt, size: 28),
            SizedBox(width: 10),
            Text('Registered Visitors'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRegisteredVisitors,
            tooltip: 'Refresh list',
          ),
        ],
      ),
      body: FutureBuilder<List<RegisteredVisitor>>(
        future: _visitorsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading visitors...'),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          } else {
            final visitors = snapshot.data ?? [];
            return Column(
              children: [
                _buildTotalVisitorsCard(visitors.length),
                Expanded(
                  child: visitors.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.people_outline,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text('No registered visitors found'),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.refresh),
                                label: const Text('Refresh'),
                                onPressed: _loadRegisteredVisitors,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: visitors.length,
                          itemBuilder: (context, index) {
                            final visitor = visitors[index];
                            return VisitorCard(
                              visitor: visitor,
                              onDelete: () =>
                                  _showDeleteConfirmationDialog(visitor.id),
                            );
                          },
                        ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildTotalVisitorsCard(int count) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.people, size: 36, color: Colors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Total Registered Visitors',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    count.toString(),
                    style: const TextStyle(
                      fontSize: 28,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(int id) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete this visitor?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete'),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteVisitor(id);
              },
            ),
          ],
        );
      },
    );
  }
}

// Update VisitorCard to accept onDelete callback
class VisitorCard extends StatelessWidget {
  final RegisteredVisitor visitor;
  final VoidCallback? onDelete;

  const VisitorCard({super.key, required this.visitor, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitor.fullName ?? 'unknown',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ID: ${visitor.id}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Email: ${visitor.email}'),
            Text('Phone: ${visitor.contactNumber ?? 'N/A'}'),
          ],
        ),
      ),
    );
  }
}
