// ignore_for_file: use_build_context_synchronously, unused_import, unused_field

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:prison_visiting_fixed/dashboard/add_prisoner_screen.dart';
import 'package:prison_visiting_fixed/dashboard/edit_inmate_page.dart';
import 'package:prison_visiting_fixed/services/auth_service.dart';
import 'package:prison_visiting_fixed/constants.dart';

class Inmate {
  final int id;
  final int inmateId;
  final String firstName;
  final String lastName;
  final String cellBlock;
  final String securityLevel;
  final String visitPrivilege;
  final String offense;
  final DateTime admissionDate;
  final DateTime? releaseDate;
  final bool medicalRestrictions;
  final bool disciplinaryStatus;

  Inmate({
    required this.id,
    required this.inmateId,
    required this.firstName,
    required this.lastName,
    required this.cellBlock,
    required this.securityLevel,
    required this.visitPrivilege,
    required this.offense,
    required this.admissionDate,
    this.releaseDate,
    required this.medicalRestrictions,
    required this.disciplinaryStatus,
  });

  factory Inmate.fromJson(Map<String, dynamic> json) {
    return Inmate(
      id: json['id'],
      inmateId: json['inmateId'] ?? 'N/A',
      firstName: json['firstName'] ?? 'Unknown',
      lastName: json['lastName'] ?? 'Unknown',
      cellBlock: json['cellBlock'] ?? 'Unknown',
      securityLevel: json['securityLevel'] ?? 'Medium',
      visitPrivilege: json['visitPrivilege'] ?? 'Standard',
      offense: json['offense'] ?? 'Not specified',
      admissionDate: DateTime.parse(json['admissionDate']),
      releaseDate: json['releaseDate'] != null
          ? DateTime.parse(json['releaseDate'])
          : null,
      medicalRestrictions: json['medicalRestrictions'] ?? false,
      disciplinaryStatus: json['disciplinaryStatus'] ?? false,
    );
  }

  String get fullName => '$firstName $lastName';
  String get formattedAdmissionDate =>
      '${admissionDate.day}/${admissionDate.month}/${admissionDate.year}';
  String get formattedReleaseDate => releaseDate != null
      ? '${releaseDate!.day}/${releaseDate!.month}/${releaseDate!.year}'
      : 'Life';
}

class InmateListPage extends StatefulWidget {
  const InmateListPage({super.key});

  @override
  State<InmateListPage> createState() => _InmateListPageState();
}

class _InmateListPageState extends State<InmateListPage> {
  List<Inmate> _inmates = [];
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
      _fetchInmates();
    }
  }

  Future<void> _fetchInmates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/prisoner/prisoner/getting',
        method: 'GET',
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _inmates = data.map((json) => Inmate.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load inmates: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading inmates: ${e.toString()}';
      });
    }
  }

  Future<void> _deleteInmate(int id) async {
    try {
      final response = await AuthService.authenticatedRequest(
        '${ApiConfig.baseUrl}/prisoner/prisoner/delete/$id',
        method: 'DELETE',
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        await _fetchInmates();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inmate deleted successfully')),
        );
      } else if (response.statusCode == 404) {
        await _fetchInmates();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inmate already deleted.')),
        );
      } else {
        throw Exception('Failed to delete inmate: ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting inmate: ${e.toString()}')),
      );
    }
  }

  Widget _buildTotalInmateCard() {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Align(
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 40, color: Colors.blue),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Inmates',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _inmates.length.toString(),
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
        appBar: AppBar(title: const Text('Inmate Management')),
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
          'Inmate Management',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchInmates),
        ],
      ),
      floatingActionButton: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 0, 171, 238),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPrisonerScreen()),
          ).then((_) => _fetchInmates());
        },
        child: const Text(
          'Add Inmate',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
              child: Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            )
          : _inmates.isEmpty
          ? const Center(child: Text('No inmates found'))
          : Column(
              children: [
                _buildTotalInmateCard(),
                Expanded(
                  child: ListView.builder(
                    itemCount: _inmates.length,
                    itemBuilder: (context, index) {
                      final inmate = _inmates[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          title: Text(
                            inmate.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ID: ${inmate.inmateId}'),
                              Text('Cell Block: ${inmate.cellBlock}'),
                              Text(
                                'Admission: ${inmate.formattedAdmissionDate}',
                              ),
                              Text('Release: ${inmate.formattedReleaseDate}'),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditInmatePage(inmate: inmate),
                                    ),
                                  );
                                  _fetchInmates();
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _showDeleteDialog(inmate),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showDeleteDialog(Inmate inmate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete ${inmate.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteInmate(inmate.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
