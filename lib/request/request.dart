import 'package:blooddonationappclient/provider/auth_provider.dart';
import 'package:blooddonationappclient/splash/logo.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Request extends StatefulWidget {
  const Request({super.key});

  @override
  State<Request> createState() => _RequestState();
}

class _RequestState extends State<Request> {
  String? _bloodType;
  String? _selectedDivision;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _hospitalName = TextEditingController();
  final TextEditingController _hospitalAddress = TextEditingController();
  final TextEditingController _neededBy = TextEditingController();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> bloodGroups = [
      'A+',
      'A-',
      'B+',
      'B-',
      'AB+',
      'AB-',
      'O+',
      'O-',
    ];
    final List<String> divisions = [
      'Dhaka',
      'Chattogram',
      'Sylhet',
      'Rajshahi',
      'Khulna',
      'Barisal',
      'Rangpur',
      'Mymensingh',
    ];
    const border = OutlineInputBorder(
      borderSide: BorderSide(color: Color.fromRGBO(225, 225, 225, 1)),
      borderRadius: BorderRadius.horizontal(
        left: Radius.circular(10),
        right: Radius.circular(10),
      ),
    );
    Future<void> sendRequest() async {
      final auth = context.read<AuthProvider>();
      final userId = auth.profile?['id'];
      final phoneNumber = auth.profile?['phoneNumber'];

      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        }
        return;
      }

      final supabase = Supabase.instance.client;
      try {
        await supabase.from('blood_requests').insert({
          'bloodGroup': _bloodType,
          'hospitalName': _hospitalName.text.trim(),
          'hospitalAddress': _hospitalAddress.text.trim(),
          'city': _selectedDivision,
          'neededBy': DateTime.parse(
            _neededBy.text.trim(),
          ).toIso8601String().split('T').first,
          'requestedBy': userId,
          'requesterNumber': phoneNumber,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Blood request submitted successfully"),
            ),
          );
          _hospitalName.clear();
          _hospitalAddress.clear();
          _neededBy.clear();
          setState(() {
            _bloodType = null;
            _selectedDivision = null;
          });
        }
      } catch (e) {
        debugPrint(e.toString());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error submitting request: $e")),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Text("Request"),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const SizedBox(height: 30),
              MyLogo(size: 60),
              const SizedBox(height: 10),
              Text(
                "Request Blood",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _hospitalName,
                      decoration: const InputDecoration(
                        labelText: 'Hospital Name',
                        hintText: 'Enter hospital name',
                        border: border,
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _hospitalAddress,
                      decoration: const InputDecoration(
                        labelText: 'Hospital Address',
                        hintText: 'Enter hospital address',
                        border: border,
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      initialValue: _bloodType,
                      decoration: const InputDecoration(
                        labelText: 'Blood Group',
                        border: border,
                      ),
                      items: bloodGroups.map((blood) {
                        return DropdownMenuItem(
                          value: blood,
                          child: Text(blood),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _bloodType = value),
                      validator: (value) =>
                          value == null ? 'Please select blood group' : null,
                    ),
                    const SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedDivision,
                      decoration: const InputDecoration(
                        labelText: 'Division',
                        border: border,
                      ),
                      items: divisions.map((division) {
                        return DropdownMenuItem(
                          value: division,
                          child: Text(division),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _selectedDivision = value),
                      validator: (value) =>
                          value == null ? 'Please select division' : null,
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _neededBy,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Needed By (Date)',
                        hintText: 'e.g. 2026-01-10',
                        border: border,
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => _isLoading = true);
                          await sendRequest();
                          if (mounted) {
                            setState(() => _isLoading = false);
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Submit Request',
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
