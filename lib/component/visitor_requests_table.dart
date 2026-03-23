// ignore_for_file: avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';

// 1. Model for VisitorRequest
class VisitorRequest {
  final int id;
  final String visitorName;
  final String idNumber;
  final String requestDate;
  final String status;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String inmateName;
  final String inmateId;

  VisitorRequest({
    required this.id,
    required this.visitorName,
    required this.idNumber,
    required this.requestDate,
    required this.status,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.inmateName,
    required this.inmateId,
  });

  factory VisitorRequest.fromJson(Map<String, dynamic> json) {
    return VisitorRequest(
      id: json['id'],
      visitorName: '${json['firstName']} ${json['lastName']}',
      idNumber: json['idNumber'].toString(),
      requestDate: json['visitDate'] ?? '',
      status: json['status'] ?? 'Pending',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
      inmateName: json['inmateName'] ?? '',
      inmateId: json['inmateId']?.toString() ?? '',
    );
  }
}

class VisitorRequestsTable extends StatefulWidget {
  const VisitorRequestsTable({super.key});

  @override
  State<VisitorRequestsTable> createState() => _VisitorRequestsTableState();
}

class _VisitorRequestsTableState extends State<VisitorRequestsTable> {
  List<VisitorRequest> _requests = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final response = await AuthService.authenticatedRequest(
        'http://localhost:8080/api/v1/request/getting',
        method: 'GET',
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _requests = data
              .map((json) => VisitorRequest.fromJson(json))
              .where((request) => request.status == 'Pending')
              .toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load requests: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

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
              'Pending Visitor Requests',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_error.isNotEmpty)
              Center(
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Center(child: Text('Request ID'))),
                    DataColumn(label: Center(child: Text('Visitor Name'))),
                    DataColumn(label: Center(child: Text('ID Number'))),
                    DataColumn(label: Center(child: Text('Request Date'))),
                    DataColumn(label: Center(child: Text('Status'))),
                    DataColumn(label: Center(child: Text('Actions'))),
                  ],
                  rows: _requests.map((req) {
                    return DataRow(
                      cells: [
                        DataCell(Center(child: Text('REQ-${req.id}'))),
                        DataCell(Center(child: Text(req.visitorName))),
                        DataCell(Center(child: Text(req.idNumber))),
                        DataCell(Center(child: Text(req.requestDate))),
                        DataCell(
                          Center(
                            child: Chip(
                              label: Text(
                                req.status,
                                style: const TextStyle(color: Colors.white),
                              ),
                              backgroundColor: _statusColor(req.status),
                            ),
                          ),
                        ),
                        DataCell(
                          Center(
                            child: IconButton(
                              icon: const Icon(
                                Icons.visibility,
                                size: 18,
                                color: kPrimaryColor,
                              ),
                              onPressed: () {
                                // Show visitor details dialog
                                _showVisitorDetails(req);
                              },
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  // Navigate to full visitor requests page
                  Navigator.pushNamed(context, '/visitor-requests');
                },
                child: const Text('View All Requests'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVisitorDetails(VisitorRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Visitor Details - ${request.visitorName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${request.visitorName}'),
            Text('ID Number: ${request.idNumber}'),
            Text('Email: ${request.email}'),
            Text('Phone: ${request.phoneNumber}'),
            Text('Inmate: ${request.inmateName}'),
            Text('Request Date: ${request.requestDate}'),
            Text('Status: ${request.status}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
