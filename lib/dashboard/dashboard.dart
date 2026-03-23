// ignore_for_file: non_constant_identifier_names, no_logic_in_create_state, deprecated_member_use, body_might_complete_normally_catch_error, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:prison_visiting_fixed/component/app_drawer.dart';
import 'package:prison_visiting_fixed/component/visitor_requests_table.dart';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:prison_visiting_fixed/dashboard/approved_visitor_page.dart.dart';
import 'package:prison_visiting_fixed/dashboard/banned_visitors_page.dart';
import 'package:prison_visiting_fixed/dashboard/inmate_list_page.dart';
import 'package:prison_visiting_fixed/dashboard/registered_visitor_page.dart';
import 'package:prison_visiting_fixed/dashboard/staff_list_page.dart';
import 'package:prison_visiting_fixed/dashboard/visitors_list_page.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/screen/admin_login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardContent(),
    const VisitorsListPage(),
    const StaffListPage(),
    const InmateListPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prison Visit Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService.logout(context)
                  .then(
                    (_) => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AdminLoginScreen(),
                      ),
                      (route) => false,
                    ),
                  )
                  .catchError((error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Logout failed: $error'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  });
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: AppDrawer(
        onTabSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Visitors'),
          BottomNavigationBarItem(icon: Icon(Icons.badge), label: 'Staff'),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_box),
            label: 'Inmates',
          ),
        ],
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Reports panel
          const ReportPanel(),
          const SizedBox(height: 24),
          // Registered Visitors Card
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegisteredVisitorPage(),
                ),
              );
            },
            child: VisitorStatusCard(
              icon: Icons.how_to_reg,
              title: 'Registered Visitors',
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              // Approved Visitors Card
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ApprovedVisitorsPage(),
                      ),
                    );
                  },
                  child: VisitorStatusCard(
                    icon: Icons.verified,
                    title: 'Approved Visitors',
                    color: Colors.blue,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Banned Visitors Card
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BannedVisitorsPage(),
                      ),
                    );
                  },
                  child: VisitorStatusCard(
                    icon: Icons.block,
                    title: 'Banned Visitors',
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Your existing dashboard content
          const VisitorRequestsTable(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class VisitorStatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const VisitorStatusCard({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(12),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class VisitorsTab extends StatelessWidget {
  const VisitorsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text(''));
  }
}

class StaffTab extends StatelessWidget {
  const StaffTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text(''));
  }
}

class InmatesTab extends StatelessWidget {
  const InmatesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text(''));
  }
}

class ReportPanel extends StatefulWidget {
  const ReportPanel({super.key});

  @override
  State<ReportPanel> createState() => _ReportPanelState();
}

class _ReportPanelState extends State<ReportPanel> {
  DateTimeRange? _dateRange;
  bool _isLoading = false;
  String _errorMessage = '';

  int _totalStaff = 0;
  int _totalInmates = 0;
  int _totalVisitors = 0;

  @override
  void initState() {
    super.initState();
    // Default to last 30 days
    final DateTime now = DateTime.now();
    _dateRange = DateTimeRange(
      start: now.subtract(const Duration(days: 30)),
      end: now,
    );
  }

  Future<void> _pickDateRange() async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 5);
    final DateTime lastDate = DateTime(now.year + 1, 12, 31);

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: _dateRange,
    );

    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  Future<void> _generateAndSendReport() async {
    if (_dateRange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date range first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Fetch staff list to count staff
      final staffResponse = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/staff/staff/getting',
        method: 'GET',
      );

      int staffCount = 0;
      if (staffResponse.statusCode == 200) {
        final List<dynamic> staffData = json.decode(staffResponse.body);
        staffCount = staffData.length;
      }

      // Fetch inmates list to count inmates
      final inmatesResponse = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/prisoner/prisoner/getting',
        method: 'GET',
      );

      int inmatesCount = 0;
      if (inmatesResponse.statusCode == 200) {
        final List<dynamic> inmatesData = json.decode(inmatesResponse.body);
        inmatesCount = inmatesData.length;
      }

      // Fetch approved visitors to count total visitors
      final approvedVisitorsResponse = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/approvedVisitor/approvedVisitor/getting',
        method: 'GET',
      );

      int visitorsCount = 0;
      if (approvedVisitorsResponse.statusCode == 200) {
        final List<dynamic> visitorsData = json.decode(
          approvedVisitorsResponse.body,
        );
        visitorsCount = visitorsData.length;
      }

      setState(() {
        _totalStaff = staffCount;
        _totalInmates = inmatesCount;
        _totalVisitors = visitorsCount;
      });

      // Generate report content
      final String reportContent = _generateReportContent();

      // Send report via email
      await _sendReportEmail(reportContent);

      setState(() {
        _isLoading = false;
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Report generated and sent successfully for ${_dateRange!.start.toLocal().toString().split(' ').first} to ${_dateRange!.end.toLocal().toString().split(' ').first}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error generating report: ${e.toString()}';
      });

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate report: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _generateReportContent() {
    final String startDate = _dateRange!.start
        .toLocal()
        .toString()
        .split(' ')
        .first;
    final String endDate = _dateRange!.end
        .toLocal()
        .toString()
        .split(' ')
        .first;
    final String generatedDate = DateTime.now().toLocal().toString().split(
      '.',
    )[0];

    return '''
PRISON VISIT ADMINISTRATION SYSTEM
REPORT GENERATED ON: $generatedDate
REPORT PERIOD: $startDate to $endDate

SUMMARY STATISTICS:
==================

1. STAFF MANAGEMENT
   - Total Staff Members: $_totalStaff

2. INMATE MANAGEMENT  
   - Total Inmates: $_totalInmates

3. VISITOR MANAGEMENT
   - Total Approved Visitors: $_totalVisitors

REPORT DETAILS:
==============

This report provides a comprehensive overview of the prison visit administration system 
for the specified date range. The data includes current totals for staff members, 
inmates, and approved visitors in the system.

Generated by: Prison Visit Admin Dashboard
System: Flutter Web Application
Backend: Spring Boot API

---
End of Report
    ''';
  }

  Future<void> _sendReportEmail(String reportContent) async {
    try {
      // Get admin email from stored preferences
      final adminEmail = await AuthService.getUserEmail();

      if (adminEmail == null) {
        throw Exception('Admin email not found');
      }

      final String startDate = _dateRange!.start
          .toLocal()
          .toString()
          .split(' ')
          .first;
      final String endDate = _dateRange!.end
          .toLocal()
          .toString()
          .split(' ')
          .first;

      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/email/send-report',
        method: 'POST',
        body: {
          'toEmail': adminEmail,
          'subject':
              'Prison Visit Administration Report - $startDate to $endDate',
          'reportContent': reportContent,
          'reportType': 'dashboard_summary',
          'dateRange': {'start': startDate, 'end': endDate},
          'statistics': {
            'totalStaff': _totalStaff,
            'totalInmates': _totalInmates,
            'totalVisitors': _totalVisitors,
          },
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to send email: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Email service error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Generate & Send Report',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dateRange == null
                            ? 'No date range selected'
                            : '${_dateRange!.start.toLocal().toString().split(' ').first} — ${_dateRange!.end.toLocal().toString().split(' ').first}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: _isLoading ? null : _pickDateRange,
                  icon: const Icon(Icons.date_range),
                  label: const Text('Select Range'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _generateAndSendReport,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.email),
                  label: _isLoading
                      ? const Text('Sending...')
                      : const Text('Generate & Send'),
                ),
              ],
            ),
            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (_isLoading) ...[
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating and sending report...'),
                  ],
                ),
              ),
            ] else if (_totalStaff > 0 ||
                _totalInmates > 0 ||
                _totalVisitors > 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Last Generated Report:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            context: context,
                            icon: Icons.badge,
                            color: Colors.purple,
                            label: 'Total Staff',
                            value: _totalStaff.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatTile(
                            context: context,
                            icon: Icons.security,
                            color: Colors.orange,
                            label: 'Total Inmates',
                            value: _totalInmates.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatTile(
                            context: context,
                            icon: Icons.people,
                            color: Colors.teal,
                            label: 'Total Visitors',
                            value: _totalVisitors.toString(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Click "Generate & Send" to create a report and send it to your email address.',
                        style: TextStyle(color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 28, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
