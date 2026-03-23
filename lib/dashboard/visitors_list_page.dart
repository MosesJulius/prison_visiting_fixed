// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously, unused_element, avoid_print, unused_import, unused_field

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class Visitor {
  final int id;
  final String visitorId;
  final String firstName;
  final String lastName;
  final String relation;
  final String status;
  final DateTime? lastVisitDate;
  final int totalVisits;
  final String inmateName;
  final String inmateId;
  final String phoneNumber;
  final String email;

  Visitor({
    required this.id,
    required this.visitorId,
    required this.firstName,
    required this.lastName,
    required this.relation,
    required this.status,
    this.lastVisitDate,
    required this.totalVisits,
    required this.inmateName,
    required this.inmateId,
    required this.phoneNumber,
    required this.email,
  });

  factory Visitor.fromJson(Map<String, dynamic> json) {
    return Visitor(
      id: json['id'],
      visitorId: json['visitorId'] ?? 'N/A',
      firstName: json['firstName'] ?? 'Unknown',
      lastName: json['lastName'] ?? 'Unknown',
      relation: json['relationship'] ?? 'Unknown',
      status: json['status'] ?? 'Pending',
      lastVisitDate: json['lastVisitDate'] != null
          ? DateTime.parse(json['lastVisitDate'])
          : null,
      totalVisits: json['totalVisits'] ?? 0,
      inmateName: json['inmateName'] ?? 'Unknown',
      inmateId: json['inmateId'] ?? 'N/A',
      phoneNumber: json['phone'] ?? 'Not provided',
      email: json['email'] ?? 'Not provided',
    );
  }

  String get fullName => '$firstName $lastName';
  String get formattedLastVisit => lastVisitDate != null
      ? DateFormat('MMM dd, yyyy').format(lastVisitDate!)
      : 'Never';
}

class VisitorsListPage extends StatefulWidget {
  const VisitorsListPage({super.key});

  @override
  _VisitorsListPageState createState() => _VisitorsListPageState();
}

class _VisitorsListPageState extends State<VisitorsListPage> {
  List<Visitor> _visitors = [];
  bool _isLoading = true;
  String _errorMessage = '';

  String? _userRole;
  bool _isAdmin = false;
  bool _authLoading = true;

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
      _authLoading = false;
    });
    if (token == null || !_isAdmin) {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.signin);
      }
    } else {
      _fetchVisitors();
    }
  }

  Future<void> _fetchVisitors() async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/request/getting',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        setState(() {
          _visitors = jsonData.map((json) => Visitor.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load visitors: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<bool> _approveVisitor(Visitor visitor) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/approvedVisitor/approve',
        method: 'POST',
        body: {
          'firstName': visitor.firstName,
          'lastName': visitor.lastName,
          'phoneNumber': visitor.phoneNumber,
          'email': visitor.email,
          'visitorId': visitor.visitorId,
          'inmateName': visitor.inmateName,
          'inmateId': visitor.inmateId,
        },
      );
      if (response.statusCode == 200) {
        await _updateRequestStatus(visitor.id, 'Approved');
        setState(() {
          _visitors.removeWhere((v) => v.id == visitor.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${visitor.fullName} approved and moved to approved visitors!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to approve visitor: ${response.body}'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
      return false;
    }
  }

  Future<bool> _rejectVisitor(Visitor visitor) async {
    try {
      final bannedResponse = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/adding',
        method: 'POST',
        body: {
          'visitorId': visitor.visitorId,
          'firstName': visitor.firstName,
          'lastName': visitor.lastName,
          'phone': visitor.phoneNumber,
          'email': visitor.email,
        },
      );

      if (bannedResponse.statusCode != 200) {
        throw Exception(
          'Failed to add to banned visitors: ${bannedResponse.body}',
        );
      }

      await _updateRequestStatus(visitor.id, 'Rejected');
      await _sendRejectionEmail(
        visitor.email,
        visitor.fullName,
        visitor.inmateName,
      );

      setState(() {
        _visitors.removeWhere((v) => v.id == visitor.id);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${visitor.fullName} has been rejected and banned.'),
          backgroundColor: Colors.red,
        ),
      );
      return true;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error rejecting visitor: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }
  }

  Future<void> _updateRequestStatus(int requestId, String status) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/request/update/$requestId',
        method: 'PUT',
        body: {'status': status},
      );

      if (response.statusCode != 200) {
        print('Failed to update request status: ${response.body}');
        throw Exception(
          'Failed to update request status: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error updating request status: $e');
      rethrow;
    }
  }

  Future<void> _sendRejectionEmail(
    String email,
    String visitorName,
    String inmateName,
  ) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/bannedVisitor/send-rejection-email',
        method: 'POST',
        body: {
          'email': email,
          'visitorName': visitorName,
          'inmateName': inmateName,
        },
      );

      if (response.statusCode != 200) {
        print('Failed to send rejection email: ${response.body}');
      }
    } catch (e) {
      print('Error sending rejection email: $e');
    }
  }

  Future<void> _showRejectConfirmationDialog(Visitor visitor) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Rejection'),
          content: Text(
            'Are you sure you want to reject ${visitor.fullName}?\n\n'
            'This action will:\n'
            '• Add the visitor to the banned list\n'
            '• Update the request status to "Rejected"\n'
            '• Send a rejection email notification\n\n'
            'This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                Navigator.of(context).pop();
                final rejected = await _rejectVisitor(visitor);
                if (rejected) {
                  _fetchVisitors(); // Refresh the list
                }
              },
              child: const Text('Reject & Ban'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVisitorCard(Visitor visitor) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              visitor.fullName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text('Relation: ${visitor.relation}'),
            Text('Status: ${visitor.status}'),
            Text('Last Visit: ${visitor.formattedLastVisit}'),
            Text('Inmate: ${visitor.inmateName}'),
            Text('Phone: ${visitor.phoneNumber}'),
            Text('Email: ${visitor.email}'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text('Approve'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () async {
                    // Show confirmation dialog for approval
                    final confirmed = await _showApproveConfirmationDialog(
                      visitor,
                    );
                    if (confirmed) {
                      await _approveVisitor(visitor);
                    }
                  },
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.close, color: Colors.white),
                  label: const Text('Reject'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () async {
                    await _showRejectConfirmationDialog(visitor);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showApproveConfirmationDialog(Visitor visitor) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirm Approval'),
              content: Text(
                'Are you sure you want to approve ${visitor.fullName}?\n\n'
                'This action will:\n'
                '• Move the visitor to the approved visitors list\n'
                '• Update the request status to "Approved"\n'
                '• Remove this request from the pending list\n\n'
                'The visitor will be notified of their approval.',
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.green),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Approve'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Widget _buildTotalVisitorCard() {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.people, size: 40, color: Colors.blue),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Requests',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _visitors.length.toString(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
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
    if (_authLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Visitor Applications')),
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
        title: const Text(
          'Visitor Applications',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchVisitors,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchVisitors,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _buildTotalVisitorCard(),
                Expanded(
                  child: ListView.builder(
                    itemCount: _visitors.length,
                    itemBuilder: (context, index) =>
                        _buildVisitorCard(_visitors[index]),
                  ),
                ),
              ],
            ),
    );
  }
}
