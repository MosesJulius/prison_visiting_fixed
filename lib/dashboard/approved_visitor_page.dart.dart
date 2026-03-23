// lib/approved_visitors_page.dart
// ignore_for_file: use_build_context_synchronously, unused_import, unused_field

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class Visitor {
  final int id;
  final String visitorId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String inmateName;
  final String inmateId;

  Visitor({
    required this.id,
    required this.visitorId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    required this.inmateName,
    required this.inmateId,
  });

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'],
      visitorId: json['visitorId'] ?? 'unknown',
      firstName: json['firstName'] ?? 'unknown',
      lastName: json['lastName'] ?? 'unknown',
      phoneNumber: json['phoneNumber'] ?? 'unknown',
      email: json['email'] ?? 'unknown',
      inmateName: json['inmateName'] ?? 'unknown',
      inmateId: json['inmateId'] ?? 'unknown',
    );
  }

  String get fullName => '$firstName $lastName';
}

class ApprovedVisitorsPage extends StatefulWidget {
  const ApprovedVisitorsPage({super.key});

  @override
  State<ApprovedVisitorsPage> createState() => _ApprovedVisitorsPageState();
}

class _ApprovedVisitorsPageState extends State<ApprovedVisitorsPage> {
  late Future<List<Visitor>> _futureVisitors;

  String? _userRole;
  bool _isAdmin = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkAuthenticationAndRole();
  }

  Future<void> _checkAuthenticationAndRole() async {
    final token = await AuthService.getToken();
    final role = await AuthService.getUserRole();
    setState(() {
      _userRole = role;
      final normalizedRole = (role ?? '').toUpperCase();
      _isAdmin = normalizedRole == 'ADMIN' || normalizedRole == 'ROLE_ADMIN';
      _isLoading = false;
    });
    if (token == null || !_isAdmin) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
      }
    } else {
      _futureVisitors = fetchApprovedVisitors();
    }
  }

  Future<List<Visitor>> fetchApprovedVisitors() async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/approvedVisitor/approvedVisitor/getting',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Visitor.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load approved visitors');
      }
    } catch (e) {
      throw Exception('Failed to load approved visitors: $e');
    }
  }

  Future<void> _deleteVisitor(int id) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/approvedVisitor/delete/$id',
        method: 'DELETE',
      );

      if (response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor deleted successfully')),
        );
        setState(() {
          _futureVisitors = _futureVisitors.then(
            (visitors) =>
                visitors.where((visitor) => visitor.id != id).toList(),
          );
        });
      } else if (response.statusCode == 404) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Visitor not found.')));
      } else if (response.statusCode == 400) {
        String errorMsg = 'Bad request.';
        try {
          final errorJson = json.decode(response.body);
          if (errorJson is Map && errorJson['message'] != null) {
            errorMsg = errorJson['message'];
          }
        } catch (_) {}
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete visitor: $errorMsg')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Network error: $e')));
    }
  }

  Widget _buildTotalApprovedCard(int total) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.verified, size: 40, color: Colors.blue),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Total Approved Visitors',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  total.toString(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Approved Visitors')),
        body: const Center(
          child: Text(
            'Access denied. Admins only.',
            style: TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Approved Visitors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _futureVisitors = fetchApprovedVisitors();
              });
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Visitor>>(
        future: _futureVisitors,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No approved visitors found'));
          } else {
            final visitors = snapshot.data!;
            return Column(
              children: [
                _buildTotalApprovedCard(visitors.length),
                Expanded(
                  child: ListView.builder(
                    itemCount: visitors.length,
                    itemBuilder: (context, index) {
                      final visitor = visitors[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        child: ListTile(
                          title: Text(visitor.fullName),
                          subtitle: Text(
                            'ID: ${visitor.visitorId}\nEmail: ${visitor.email}\nPhone: ${visitor.phoneNumber}\nInmate: ${visitor.inmateName}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Visitor'),
                                  content: const Text(
                                    'Are you sure you want to delete this visitor?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                _deleteVisitor(visitor.id);
                              }
                            },
                          ),
                        ),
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
}
