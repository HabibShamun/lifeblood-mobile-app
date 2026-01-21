import 'package:blooddonationappclient/searchDonor/donor_details.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SearchDonor extends StatefulWidget {
  const SearchDonor({super.key});

  @override
  State<SearchDonor> createState() => _SearchDonorState();
}

class _SearchDonorState extends State<SearchDonor> {
  String? _bloodType;
  String? _selectedDivision;
  List<Map<String, dynamic>> donors = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final supabase = Supabase.instance.client;
    try {
      final response = await supabase
          .from('profiles')
          .select()
          .eq('status', 'active');

      setState(() {
        donors = List<Map<String, dynamic>>.from(response);
        loading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> bloodGroups = [
      'All',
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
      'All',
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

    final filteredDonors = donors.where((donor) {
      final matchesBlood =
          _bloodType == null ||
          _bloodType == 'All' ||
          donor['bloodGroup'] == _bloodType;
      final matchesDivision =
          _selectedDivision == null ||
          _selectedDivision == 'All' ||
          donor['city'] == _selectedDivision;
      return matchesBlood && matchesDivision;
    }).toList();

    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : donors.isEmpty
          ? const Center(child: Text("No donors found"))
          : Column(
              children: [
                const Text(
                  "Search Donor",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Blood Group',
                            border: border,
                            focusedBorder: border,
                          ),
                          initialValue: _bloodType,
                          items: bloodGroups.map((group) {
                            return DropdownMenuItem(
                              value: group,
                              child: Text(group),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _bloodType = value);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Division',
                            border: border,
                            focusedBorder: border,
                          ),
                          initialValue: _selectedDivision,
                          items: divisions.map((division) {
                            return DropdownMenuItem(
                              value: division,
                              child: Text(division),
                            );
                          }).toList(),
                          onChanged: (division) {
                            setState(() => _selectedDivision = division);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: filteredDonors.length,
                    itemBuilder: (context, index) {
                      final donor = filteredDonors[index];
                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: const Icon(Icons.person),
                          title: Text(donor['userName'] ?? 'Unknown'),
                          subtitle: Text(
                            "Blood Group: ${donor['bloodGroup'] ?? 'N/A'}\nCity: ${donor['city'] ?? 'N/A'}",
                          ),
                          trailing: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DonorDetails(id: donor['id']),
                                ),
                              );
                            },
                            child: const Text('Details'),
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
}
