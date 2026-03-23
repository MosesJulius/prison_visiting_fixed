// ignore_for_file: use_build_context_synchronously, unused_field, unused_import

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class AddPrisonerScreen extends StatefulWidget {
  const AddPrisonerScreen({super.key});

  @override
  State<AddPrisonerScreen> createState() => _AddPrisonerScreenState();
}

class _AddPrisonerScreenState extends State<AddPrisonerScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _inmateIdController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _admissionDateController =
      TextEditingController();
  final TextEditingController _releaseDateController = TextEditingController();
  final TextEditingController _cellBlockController = TextEditingController();
  final TextEditingController _offenseController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _securityLevel = 'Medium';
  String _visitPrivilege = 'Standard';
  bool _medicalRestrictions = false;
  bool _disciplinaryStatus = false;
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
    }
  }

  Future<void> _submitPrisoner() async {
    final prisoner = {
      "inmateId": _inmateIdController.text,
      "firstName": _firstNameController.text,
      "lastName": _lastNameController.text,
      "dob": _dobController.text,
      "admissionDate": _admissionDateController.text,
      "releaseDate": _releaseDateController.text,
      "cellBlock": _cellBlockController.text,
      "securityLevel": _securityLevel,
      "visitPrivilege": _visitPrivilege,
      "offense": _offenseController.text,
      "medicalRestrictions": _medicalRestrictions,
      "disciplinaryStatus": _disciplinaryStatus,
      "notes": _notesController.text,
    };

    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/prisoner/prisoner/adding',
        method: 'POST',
        body: prisoner,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inmate saved successfully')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save inmate: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    _inmateIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dobController.dispose();
    _admissionDateController.dispose();
    _releaseDateController.dispose();
    _cellBlockController.dispose();
    _offenseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat(
          'yyyy-MM-dd',
        ).format(picked); // <-- format date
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
        appBar: AppBar(title: const Text('Add New Inmate')),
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
        title: const Text('Add New Inmate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _submitPrisoner();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              const Text(
                'Basic Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 16),

              // Inmate ID
              TextFormField(
                controller: _inmateIdController,
                decoration: const InputDecoration(
                  labelText: 'Inmate ID*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.confirmation_number),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter inmate ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Name Row
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name*',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter first name';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(
                        labelText: 'Last Name*',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter last name';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Date of Birth
              TextFormField(
                controller: _dobController,
                decoration: const InputDecoration(
                  labelText: 'Date of Birth*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context, _dobController),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select date of birth';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Prison Details Section
              const Text(
                'Prison Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 16),

              // Admission and Release Dates
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _admissionDateController,
                      decoration: const InputDecoration(
                        labelText: 'Admission Date*',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range),
                      ),
                      readOnly: true,
                      onTap: () =>
                          _selectDate(context, _admissionDateController),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select admission date';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _releaseDateController,
                      decoration: const InputDecoration(
                        labelText: 'Expected Release Date',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range),
                      ),
                      readOnly: true,
                      onTap: () => _selectDate(context, _releaseDateController),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Cell Number and Security Level
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cellBlockController,
                      decoration: const InputDecoration(
                        labelText: 'Cell/Block Number*',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.home_work),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter cell/block number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _securityLevel,
                      decoration: const InputDecoration(
                        labelText: 'Security Level*',
                        border: OutlineInputBorder(),
                      ),
                      items:
                          <String>[
                            'Minimum',
                            'Medium',
                            'Maximum',
                            'Supermax',
                          ].map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _securityLevel = newValue!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Visit Privileges
              DropdownButtonFormField<String>(
                value: _visitPrivilege,
                decoration: const InputDecoration(
                  labelText: 'Visit Privileges*',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people_alt),
                ),
                items:
                    <String>[
                      'None',
                      'Restricted',
                      'Standard',
                      'Extended',
                      'Unlimited',
                    ].map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _visitPrivilege = newValue!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Offense Information
              const Text(
                'Offense Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 16),

              TextFormField(
                controller: _offenseController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Convicted Offense(s)*',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter offense information';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Special Status Section
              const Text(
                'Special Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              const SizedBox(height: 16),

              SwitchListTile(
                title: const Text('Medical Restrictions'),
                value: _medicalRestrictions,
                onChanged: (bool value) {
                  setState(() {
                    _medicalRestrictions = value;
                  });
                },
                secondary: const Icon(Icons.medical_services),
              ),
              SwitchListTile(
                title: const Text('Disciplinary Status'),
                value: _disciplinaryStatus,
                onChanged: (bool value) {
                  setState(() {
                    _disciplinaryStatus = value;
                  });
                },
                secondary: const Icon(Icons.warning),
              ),
              const SizedBox(height: 16),

              // Additional Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional Notes',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _submitPrisoner();
                    }
                  },
                  child: const Text('Save Inmate Record'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
