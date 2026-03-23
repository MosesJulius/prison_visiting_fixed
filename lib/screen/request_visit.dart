// ignore_for_file: use_build_context_synchronously, curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:prison_visiting_fixed/screen/navigation_drawer_screen.dart';
import 'package:prison_visiting_fixed/visit_request_model.dart';
import 'package:prison_visiting_fixed/request_api_service.dart';

class RequestVisit extends StatefulWidget {
  const RequestVisit({super.key});

  @override
  State<RequestVisit> createState() => _RequestVisitState();
}

class _RequestVisitState extends State<RequestVisit> {
  final _formKey = GlobalKey<FormState>();

  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _idNumber = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _inmateId = TextEditingController();
  final _inmateName = TextEditingController();
  final _purpose = TextEditingController();
  final _visitDate = TextEditingController();

  String relationship = 'Family';
  String timeOfDay = 'Morning';
  String visitType = 'In-person';
  bool agreedToTerms = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _idNumber.dispose();
    _email.dispose();
    _phone.dispose();
    _inmateId.dispose();
    _inmateName.dispose();
    _purpose.dispose();
    _visitDate.dispose();
    super.dispose();
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: GoogleFonts.openSans(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey[800],
        ),
      ),
    );
  }

  TextStyle _labelStyle() =>
      GoogleFonts.openSans(fontSize: 16, fontWeight: FontWeight.w600);

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType inputType = TextInputType.text,
    int? maxLength,
    String? Function(String?)? customValidator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: inputType,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.blueGrey[50],
        ),
        validator:
            customValidator ??
            (value) => value == null || value.isEmpty
                ? "Please fill out this field"
                : null,
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> options,
    String value,
    void Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.blueGrey[50],
        ),
        onChanged: onChanged,
        items: options
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
      ),
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.blueGrey[50],
        ),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            controller.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          }
        },
        validator: (value) =>
            value == null || value.isEmpty ? "Choose a date" : null,
      ),
    );
  }

  Widget _buildRadio(String label) {
    return Row(
      children: [
        Radio<String>(
          value: label,
          groupValue: visitType,
          onChanged: (value) => setState(() => visitType = value!),
        ),
        Text(label),
      ],
    );
  }

  Widget _rowInputs(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && agreedToTerms) {
      try {
        final request = VisitRequest(
          firstName: _firstName.text,
          lastName: _lastName.text,
          idNumber: _idNumber.text,
          email: _email.text,
          phone: _phone.text,
          relationship: relationship,
          inmateId: _inmateId.text,
          inmateName: _inmateName.text,
          visitDate: _visitDate.text,
          timeOfDay: timeOfDay,
          visitType: visitType,
          purpose: _purpose.text,
          agreedToTerms: agreedToTerms,
        );

        final success = await VisitRequestApiService.submitVisitRequest(
          request,
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Visit request submitted successfully!"),
            ),
          );
          _formKey.currentState?.reset();
          setState(() {
            agreedToTerms = false;
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
    } else if (!agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You must agree to the terms to continue"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request a Visit"),
        backgroundColor: const Color.fromARGB(255, 156, 161, 192),
        elevation: 2,
      ),
      drawer: NavigationDrawerSScreen(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle("👤 About You"),
                      _rowInputs(
                        _buildTextField("First Name", _firstName),
                        _buildTextField("Last Name", _lastName),
                      ),
                      _rowInputs(
                        _buildTextField(
                          "ID or Passport Number",
                          _idNumber,
                          maxLength: 20,
                          customValidator: (value) {
                            if (value == null || value.isEmpty)
                              return "Please fill out this field";
                            if (value.length > 20)
                              return "ID number must not exceed 20 characters";
                            return null;
                          },
                        ),
                        _buildTextField(
                          "Email",
                          _email,
                          inputType: TextInputType.emailAddress,
                        ),
                      ),
                      _rowInputs(
                        _buildTextField(
                          "Phone Number (+Country Code)",
                          _phone,
                          inputType: TextInputType.phone,
                          maxLength: 14,
                          customValidator: (value) {
                            if (value == null || value.isEmpty)
                              return "Please fill out this field";
                            final phone = value.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );
                            if (!value.startsWith('+'))
                              return "Include country code (e.g. +251)";
                            if (phone.length < 11)
                              return "Phone number must be country code + 10 digits";
                            if (phone.length > 13)
                              return "Phone number must not exceed country code + 10 digits";
                            return null;
                          },
                        ),
                        _buildDropdown(
                          "Your Relationship",
                          ["Family", "Friend", "Lawyer"],
                          relationship,
                          (value) => setState(() => relationship = value!),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _sectionTitle("🏛 Inmate Info"),
                      _rowInputs(
                        _buildTextField(
                          "Inmate ID",
                          _inmateId,
                          maxLength: 10,
                          customValidator: (value) {
                            if (value == null || value.isEmpty)
                              return "Please fill out this field";
                            if (value.length > 10)
                              return "Inmate ID must not exceed 10 characters";
                            return null;
                          },
                        ),
                        _buildTextField("Inmate Full Name", _inmateName),
                      ),
                      const SizedBox(height: 24),
                      _sectionTitle("📅 Visit Details"),
                      _rowInputs(
                        _buildDateField("Preferred Date", _visitDate),
                        _buildDropdown(
                          "Preferred Time",
                          ["Morning", "Afternoon", "Evening"],
                          timeOfDay,
                          (value) => setState(() => timeOfDay = value!),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text("Visit Type", style: _labelStyle()),
                      Row(children: [_buildRadio("In-person")]),
                      const SizedBox(height: 24),
                      _sectionTitle("✍️ Purpose of Visit"),
                      _buildTextField(
                        "Tell us why you're visiting",
                        _purpose,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Checkbox(
                            value: agreedToTerms,
                            onChanged: (val) =>
                                setState(() => agreedToTerms = val!),
                          ),
                          Expanded(
                            child: Text(
                              "I agree to follow the prison's rules and guidelines.",
                              style: GoogleFonts.openSans(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      if (!agreedToTerms)
                        const Padding(
                          padding: EdgeInsets.only(left: 12.0),
                          child: Text(
                            "You must agree to continue.",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  122,
                                  188,
                                  226,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _submitForm,
                              child: const Text(
                                "Submit Request",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  122,
                                  188,
                                  226,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                _formKey.currentState?.reset();
                                _firstName.clear();
                                _lastName.clear();
                                _idNumber.clear();
                                _email.clear();
                                _phone.clear();
                                _inmateId.clear();
                                _inmateName.clear();
                                _purpose.clear();
                                _visitDate.clear();
                                setState(() {
                                  relationship = 'Family';
                                  timeOfDay = 'Morning';
                                  visitType = 'In-person';
                                  agreedToTerms = false;
                                });
                              },
                              child: const Text(
                                "Reset Form",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
