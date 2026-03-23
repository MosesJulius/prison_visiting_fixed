// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously, unused_import, unused_field

import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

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

  String? _userRole;
  bool _isAdmin = false;
  bool _authLoading = true;

  final _formKey = GlobalKey<FormState>();

  final List<String> _roles = ['Manager', 'Supervisor', 'Employee', 'Intern'];
  final List<String> _clearanceLevels = [
    'None',
    'Basic',
    'Confidential',
    'Secret',
    'Top Secret',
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
    }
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
        final response = await AuthService.authenticatedRequest(
          '${ApiConfig.baseUrl}/staff/staff/update/${widget.staffData['id']}',
          method: 'PUT',
          body: updatedStaff,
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
    if (_authLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Staff')),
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
                decoration: const InputDecoration(labelText: 'Staff ID'),
                maxLength: 10,
                validator: (value) => value == null || value.isEmpty
                    ? 'Required field'
                    : value.length > 10
                    ? 'Staff ID must not exceed 10 characters'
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
                      (role) =>
                          DropdownMenuItem(value: role, child: Text(role)),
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
