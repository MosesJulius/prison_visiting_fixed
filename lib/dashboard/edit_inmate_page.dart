// ignore_for_file: use_build_context_synchronously, unused_import, unused_field

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:prison_visiting_fixed/dashboard/inmate_list_page.dart';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';

class EditInmatePage extends StatefulWidget {
  final Inmate inmate;

  const EditInmatePage({super.key, required this.inmate});

  @override
  State<EditInmatePage> createState() => _EditInmatePageState();
}

class _EditInmatePageState extends State<EditInmatePage> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _inmateIdController;
  late final TextEditingController _cellBlockController;
  late final TextEditingController _offenseController;
  late String _securityLevel;
  late String _visitPrivilege;
  late DateTime _admissionDate;
  late DateTime? _releaseDate;
  late bool _medicalRestrictions;
  late bool _disciplinaryStatus;
  final _formKey = GlobalKey<FormState>();

  String? _userRole;
  bool _isAdmin = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.inmate.firstName);
    _lastNameController = TextEditingController(text: widget.inmate.lastName);
    _inmateIdController = TextEditingController(
      text: widget.inmate.inmateId.toString(),
    );
    _cellBlockController = TextEditingController(text: widget.inmate.cellBlock);
    _offenseController = TextEditingController(text: widget.inmate.offense);
    _securityLevel = widget.inmate.securityLevel;
    _visitPrivilege = widget.inmate.visitPrivilege;
    _admissionDate = widget.inmate.admissionDate;
    _releaseDate = widget.inmate.releaseDate;
    _medicalRestrictions = widget.inmate.medicalRestrictions;
    _disciplinaryStatus = widget.inmate.disciplinaryStatus;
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
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await AuthService.authenticatedRequest(
          '${ApiConfig.baseUrl}/prisoner/prisoner/update/${widget.inmate.id}',
          method: 'PUT',
          body: {
            'firstName': _firstNameController.text,
            'lastName': _lastNameController.text,
            'inmateId': _inmateIdController.text,
            'cellBlock': _cellBlockController.text,
            'securityLevel': _securityLevel,
            'visitPrivilege': _visitPrivilege,
            'offense': _offenseController.text,
            'admissionDate': _admissionDate.toIso8601String(),
            'releaseDate': _releaseDate?.toIso8601String(),
            'medicalRestrictions': _medicalRestrictions,
            'disciplinaryStatus': _disciplinaryStatus,
          },
        );

        if (response.statusCode == 200) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Inmate updated successfully')),
          );
        } else {
          throw Exception('Failed to update inmate: ${response.statusCode}');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating inmate: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isAdmission) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isAdmission
          ? _admissionDate
          : _releaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isAdmission) {
          _admissionDate = picked;
        } else {
          _releaseDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Inmate')),
        body: const Center(
          child: Text(
            'Access denied. Admins only.',
            style: TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('Edit ${widget.inmate.fullName}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required field' : null,
              ),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Required field' : null,
              ),
              TextFormField(
                controller: _inmateIdController,
                decoration: const InputDecoration(labelText: 'Inmate ID'),
                maxLength: 10,
                validator: (value) => value == null || value.isEmpty
                    ? 'Required field'
                    : value.length > 10
                    ? 'Inmate ID must not exceed 10 characters'
                    : null,
              ),
              TextFormField(
                controller: _cellBlockController,
                decoration: const InputDecoration(labelText: 'Cell Block'),
              ),
              TextFormField(
                controller: _offenseController,
                decoration: const InputDecoration(labelText: 'Offense'),
              ),
              DropdownButton<String>(
                value: _securityLevel,
                items: const [
                  DropdownMenuItem(value: "Minimum", child: Text("Minimum")),
                  DropdownMenuItem(value: "Medium", child: Text("Medium")),
                  DropdownMenuItem(value: "Maximum", child: Text("Maximum")),
                  DropdownMenuItem(value: "Supermax", child: Text("Supermax")),
                ],
                onChanged: (value) =>
                    setState(() => _securityLevel = value ?? 'Medium'),
                elevation: 2,
              ),
              DropdownButtonFormField<String>(
                value: _visitPrivilege,
                decoration: const InputDecoration(labelText: 'Visit Privilege'),
                items: const [
                  DropdownMenuItem(value: "None", child: Text("None")),
                  DropdownMenuItem(
                    value: "Restricted",
                    child: Text("Restricted"),
                  ),
                  DropdownMenuItem(value: "Standard", child: Text("Standard")),
                  DropdownMenuItem(value: "Extended", child: Text("Extended")),
                  DropdownMenuItem(
                    value: "Unlimited",
                    child: Text("Unlimited"),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _visitPrivilege = value ?? 'Standard'),
                elevation: 2,
              ),
              ListTile(
                title: const Text('Admission Date'),
                subtitle: Text(
                  '${_admissionDate.day}/${_admissionDate.month}/${_admissionDate.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context, true),
              ),
              ListTile(
                title: const Text('Release Date (optional)'),
                subtitle: Text(
                  _releaseDate == null
                      ? 'Not set'
                      : '${_releaseDate!.day}/${_releaseDate!.month}/${_releaseDate!.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context, false),
              ),
              SwitchListTile(
                title: const Text('Medical Restrictions'),
                value: _medicalRestrictions,
                onChanged: (value) =>
                    setState(() => _medicalRestrictions = value),
              ),
              SwitchListTile(
                title: const Text('Disciplinary Status'),
                value: _disciplinaryStatus,
                onChanged: (value) =>
                    setState(() => _disciplinaryStatus = value),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Update Inmate'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _inmateIdController.dispose();
    _cellBlockController.dispose();
    _offenseController.dispose();
    super.dispose();
  }
}
