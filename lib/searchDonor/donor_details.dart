import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DonorDetails extends StatefulWidget {
  final String id;

  const DonorDetails({super.key, required this.id});

  @override
  State<DonorDetails> createState() => _DonorDetailsState();
}

class _DonorDetailsState extends State<DonorDetails> {
  Map<String, dynamic>? donor;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadDonor();
  }

  Future<void> _loadDonor() async {
    final supabase = Supabase.instance.client;
    try {
      final response = await supabase
          .from('profiles')
          .select()
          .eq('id', widget.id)
          .maybeSingle();

      setState(() {
        donor = response;
        loading = false;
      });
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Donor Details"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : donor == null
          ? const Center(child: Text("Donor not found"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    donor!['userName'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Chip(
                    label: Text(
                      donor!['bloodGroup'] ?? 'N/A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),

                  const SizedBox(height: 24),

                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.email, color: Colors.red),
                      title: const Text("Email"),
                      subtitle: Text(donor!['email'] ?? 'N/A'),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.location_city,
                        color: Colors.red,
                      ),
                      title: const Text("City"),
                      subtitle: Text(donor!['city'] ?? 'N/A'),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.home, color: Colors.redAccent),
                      title: const Text("Address"),
                      subtitle: Text(donor!['address'] ?? 'N/A'),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.info, color: Colors.red),
                      title: const Text("Status"),
                      subtitle: Text(donor!['status'] ?? 'N/A'),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.phone, color: Colors.red),
                      title: const Text("Phone"),
                      subtitle: Text(donor!['phoneNumber'] ?? 'N/A'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
