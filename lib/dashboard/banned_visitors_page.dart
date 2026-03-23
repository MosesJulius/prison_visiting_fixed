// ignore_for_file: library_private_types_in_public_api, prefer_final_fields, unused_local_variable, unused_element, use_build_context_synchronously, avoid_print, unused_field, unused_import

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:http/http.dart' as http;
import 'package:prison_visiting_fixed/banned_visitor_service.dart';

class BannedVisitor {
  final int id;
  final String visitorId;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;

  BannedVisitor({
    required this.id,
    required this.visitorId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
  });

  factory BannedVisitor.fromJson(Map<String, dynamic> json) {
    return BannedVisitor(
      id: json['id'],
      visitorId: json['visitorId'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      phone: json['phone'],
      email: json['email'],
    );
  }

  String get fullName => '$firstName $lastName';
}

class BannedVisitorsPage extends StatefulWidget {
  const BannedVisitorsPage({super.key});

  @override
  _BannedVisitorsPageState createState() => _BannedVisitorsPageState();
}

class _BannedVisitorsPageState extends State<BannedVisitorsPage> {
  List<BannedVisitor> _bannedVisitors = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _searchQuery = '';
  String _filterReason = 'All';
  String? _userRole;
  bool _isAdmin = false;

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
    });
    if (token == null || !_isAdmin) {
      // Not authenticated or not admin, redirect to login or show error
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
      }
    } else {
      _fetchBannedVisitors();
    }
  }

  Future<void> _fetchBannedVisitors() async {
    if (!_isAdmin) return;
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Use configured API base URL
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/getting',
        method: 'GET',
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _bannedVisitors = data
              .map((json) => BannedVisitor.fromJson(json))
              .toList();
          _isLoading = false;
        });
      } else {
        throw Exception(
          'Failed to load banned visitors: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading banned visitors: ${e.toString()}';
      });
    }
  }

  Future<void> _deleteBannedVisitor(int id) async {
    if (!_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only admin can delete banned visitors.')),
      );
      return;
    }
    try {
      // Use configured API base URL
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/delete/$id',
        method: 'DELETE',
      );

      if (response.statusCode == 200) {
        setState(() {
          _bannedVisitors.removeWhere((visitor) => visitor.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Banned visitor removed successfully')),
        );
      } else {
        throw Exception('Failed to delete: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error removing banned visitor: $e')),
      );
    }
  }

  Future<void> _editBannedVisitor(BannedVisitor visitor) async {
    if (!_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only admin can edit banned visitors.')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Editing banned visitor: ${visitor.fullName}')),
    );
  }

  Future<void> _showDeleteConfirmationDialog(int id) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Removal'),
          content: const Text(
            'Are you sure you want to remove this banned visitor?',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Remove'),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteBannedVisitor(id);
              },
            ),
          ],
        );
      },
    );
  }

  List<BannedVisitor> get _filteredVisitors {
    return _bannedVisitors.where((visitor) {
      final matchesSearch =
          '${visitor.fullName} ${visitor.phone} ${visitor.email}'
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      final matchesFilter = _filterReason == 'All'
          ? true
          : visitor.email.toLowerCase().contains(_filterReason.toLowerCase());
      return matchesSearch && matchesFilter;
    }).toList();
  }

  Widget _buildSummaryCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 5,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Total Banned Visitors',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  'Total Banned',
                  _bannedVisitors.length.toString(),
                  Icons.people,
                  Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 30, color: color),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[700]),
        const SizedBox(width: 4),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(value),
      ],
    );
  }

  Widget _buildVisitorCard(BannedVisitor visitor) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 5,
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.red[800],
                  child: Text(
                    visitor.firstName.substring(0, 1) +
                        visitor.lastName.substring(0, 1),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visitor.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
                Chip(
                  label: const Text(
                    'BANNED',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoItem(Icons.phone, 'Phone', visitor.phone),
            const SizedBox(height: 4),
            _buildInfoItem(Icons.email, 'Email', visitor.email),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _showDeleteConfirmationDialog(visitor.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendBannedEmail(String email, String fullName) async {
    try {
      final message =
          'Dear $fullName, you have been banned from visiting. Please contact the administration for more information.';

      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/send-email',
        method: 'POST',
        body: {'email': email, 'message': message},
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Banned email sent successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send email: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error sending email: $e')));
    }
  }

  // Debug method to test API endpoint
  Future<void> _testApiEndpoint() async {
    try {
      print('🔍 [DEBUG] Testing API endpoint...');

      // Test 1: Check if we can reach the server
      final testResponse = await http.get(
        Uri.parse('${ApiConfig.baseUrl.replaceAll('/api/v1', '')}/health'),
        headers: {'Content-Type': 'application/json'},
      );
      print('🔍 [DEBUG] Server health check: ${testResponse.statusCode}');

      // Test 2: Check JWT token
      final token = await AuthService.getToken();
      print('🔍 [DEBUG] JWT Token exists: ${token != null}');
      if (token != null) {
        print('🔍 [DEBUG] JWT Token length: ${token.length}');
        print('🔍 [DEBUG] JWT Token preview: ${token.substring(0, 50)}...');
      }

      // Test 3: Try the actual endpoint
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/getting',
        method: 'GET',
      );

      print('🔍 [DEBUG] API Response: ${response.statusCode}');
      print('🔍 [DEBUG] Response body: ${response.body}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API Test: ${response.statusCode} - ${response.body}'),
          backgroundColor: response.statusCode == 200
              ? Colors.green
              : Colors.red,
        ),
      );
    } catch (e) {
      print('🔍 [DEBUG] API Test Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('API Test Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Banned Visitors')),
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
        title: const Text('Banned Visitors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchBannedVisitors,
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isLoading && _errorMessage.isEmpty) _buildSummaryCard(),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage.isNotEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          else if (_filteredVisitors.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  'No banned visitors found',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            )
          else
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchBannedVisitors,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: _filteredVisitors.length,
                  itemBuilder: (context, index) {
                    final visitor = _filteredVisitors[index];
                    return _buildVisitorCard(visitor);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
