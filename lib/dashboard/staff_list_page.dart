// ignore_for_file: library_private_types_in_public_api, non_constant_identifier_names, use_build_context_synchronously, unused_field

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:prison_visiting_fixed/dashboard/add_staff_screen.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class Staff {
  final int id;
  final String staffId;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String securityClearance;
  final bool hasAdminAccess;

  Staff({
    required this.id,
    required this.staffId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.securityClearance,
    required this.hasAdminAccess,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'],
      staffId: json['staffId'] ?? 'N/A',
      firstName: json['firstName'] ?? 'Unknown',
      lastName: json['lastName'] ?? 'Unknown',
      email: json['email'] ?? 'No email',
      role: json['role'] ?? 'Unknown',
      securityClearance: json['securityClearance'] ?? 'N/A',
      hasAdminAccess: json['hasAdminAccess'] ?? false,
    );
  }
}

class StaffListPage extends StatefulWidget {
  const StaffListPage({super.key});

  @override
  _StaffListPageState createState() => _StaffListPageState();
}

class _StaffListPageState extends State<StaffListPage> {
  List<Staff> _staffList = [];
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
      _fetchStaff();
    }
  }

  Future<void> _fetchStaff() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Use configured API base URL
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/staff/staff/getting',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _staffList = data.map((json) => Staff.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        throw Exception(
          'Failed to load staff. Server responded with ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred: ${e.toString()}';
      });
    }
  }

  Future<void> _deleteStaff(int id) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/staff/staff/delete/$id',
        method: 'DELETE',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _staffList.removeWhere((staff) => staff.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Staff deleted successfully')),
        );
      } else if (response.statusCode == 404) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Staff not found')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete staff: ${response.statusCode}'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting staff: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_authLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Staff Management')),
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
          'Staff Management',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchStaff,
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 0, 171, 238),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddStaffScreen()),
          ).then((_) => _fetchStaff());
        },
        child: const Text(
          'Add Staff',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              _errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _fetchStaff, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_staffList.isEmpty) {
      return const Center(child: Text('No staff members found'));
    }

    return Column(
      children: [
        _buildStatsCard(),
        Expanded(
          child: ListView.builder(
            itemCount: _staffList.length,
            itemBuilder: (context, index) {
              final staff = _staffList[index];
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(
                  '${staff.firstName} ${staff.lastName}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(staff.role),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditStaffPage(
                              staffData: {
                                'id': staff.id,
                                'staffId': staff.staffId,
                                'firstName': staff.firstName,
                                'lastName': staff.lastName,
                                'email': staff.email,
                                'role': staff.role,
                                'securityClearance': staff.securityClearance,
                                'hasAdminAccess': staff.hasAdminAccess,
                              },
                            ),
                          ),
                        );
                        if (result == true) {
                          _fetchStaff(); // Refresh the list after editing
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _showDeleteDialog(staff),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              Icons.people,
              'Total Staff',
              _staffList.length.toString(),
            ),
            _buildStatItem(
              Icons.admin_panel_settings,
              'Admins',
              _staffList.where((s) => s.hasAdminAccess).length.toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 40, color: Colors.blue),
        const SizedBox(height: 8),
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _showDeleteDialog(Staff staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff'),
        content: Text(
          'Are you sure you want to delete ${staff.firstName} ${staff.lastName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteStaff(staff.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class AddStaffForm extends StatelessWidget {
  const AddStaffForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Staff')),
      body: const Center(
        child: Text('Add staff form will be implemented here'),
      ),
    );
  }
}

class EditStaffPage extends StatefulWidget {
  final Map<String, dynamic> staffData;

  const EditStaffPage({super.key, required this.staffData});

  @override
  State<EditStaffPage> createState() => _EditStaffPageState();
}

class _EditStaffPageState extends State<EditStaffPage> {
  late final TextEditingController _staffIdController;
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  String? _role;
  String? _securityClearance;
  bool _hasAdminAccess = false;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();

  final List<String> _roles = [
    'Guard',
    'Supervisor',
    'Admin',
    'Medical Staff',
    'Counselor',
  ];
  final List<String> _clearanceLevels = [
    'Level 1',
    'Level 2',
    'Level 3',
    'Level 4',
  ];

  @override
  void initState() {
    super.initState();
    _staffIdController = TextEditingController(
      text: widget.staffData['staffId']?.toString() ?? '',
    );
    _firstNameController = TextEditingController(
      text: widget.staffData['firstName'] ?? '',
    );
    _lastNameController = TextEditingController(
      text: widget.staffData['lastName'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.staffData['email'] ?? '',
    );
    _role = widget.staffData['role'];
    _securityClearance = widget.staffData['securityClearance'];
    _hasAdminAccess = widget.staffData['hasAdminAccess'] ?? false;
  }

  @override
  void dispose() {
    _staffIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      final updatedStaff = {
        'id': widget.staffData['id'],
        'staffId': _staffIdController.text,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'role': _role,
        'securityClearance': _securityClearance,
        'hasAdminAccess': _hasAdminAccess,
      };

      try {
        final response = await http.put(
          Uri.parse(
            '${ApiConfig.baseUrl}/staff/staff/update/${widget.staffData['id']}',
          ),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(updatedStaff),
        );

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Staff updated successfully')),
          );
          Navigator.pop(context, true); // Return success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update staff: ${response.body}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Staff'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _submitForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _staffIdController,
                decoration: const InputDecoration(
                  labelText: 'Staff ID',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter staff ID'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter first name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Last Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter last name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: _roles
                    .map(
                      (Guard) =>
                          DropdownMenuItem(value: Guard, child: Text(Guard)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _role = value),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select a role'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _securityClearance,
                decoration: const InputDecoration(
                  labelText: 'Security Clearance',
                  border: OutlineInputBorder(),
                ),
                items: _clearanceLevels
                    .map(
                      (level) =>
                          DropdownMenuItem(value: level, child: Text(level)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _securityClearance = value),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please select security clearance'
                    : null,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Admin Access'),
                value: _hasAdminAccess,
                onChanged: (value) => setState(() => _hasAdminAccess = value),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
