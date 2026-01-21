import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RequestManagement extends StatefulWidget {
  const RequestManagement({super.key});

  @override
  State<RequestManagement> createState() => _RequestManagementState();
}

class _RequestManagementState extends State<RequestManagement> {
  final SupabaseClient supabase = Supabase.instance.client;

  List<Map<String, dynamic>> requests = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => loading = true);

    try {
      final data = await supabase
          .from('blood_requests')
          .select()
          .order('created_at', ascending: false);
      requests = List<Map<String, dynamic>>.from(data as List);
    } catch (e) {
      debugPrint("Error loading requests: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading requests: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _deleteRequest(String id) async {
    try {
      await supabase.from('blood_requests').delete().eq('id', id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request deleted successfully")),
      );
      await _loadRequests();
    } catch (e) {
      debugPrint("Error deleting request: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting request: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Request Management'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadRequests,
              child: requests.isEmpty
                  ? const Center(child: Text("No requests found"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final status = req['status'] ?? 'pending';

                        final bloodGroup = req['bloodGroup'] ?? 'N/A';
                        final hospitalName = req['hospitalName'] ?? 'Unknown';
                        final hospitalAddress = req['hospitalAddress'] ?? '';
                        final city = req['city'] ?? '';
                        final phone = req['phoneNumber'] ?? '';
                        final neededByRaw = req['neededBy'];
                        final neededBy = neededByRaw != null
                            ? DateTime.tryParse(
                                neededByRaw,
                              )?.toLocal().toString().split(' ').first
                            : 'Unknown';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text("$bloodGroup needed"),
                            subtitle: Text(
                              "Hospital: $hospitalName\n"
                              "Address: $hospitalAddress\n"
                              "City: $city\n"
                              "Phone: $phone\n"
                              "Needed by: $neededBy\n"
                              "Status: $status",
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Delete Request',
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Confirm Delete"),
                                  content: const Text(
                                    "Are you sure you want to delete this request?",
                                  ),
                                  actions: [
                                    TextButton(
                                      child: const Text("Cancel"),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                    TextButton(
                                      child: const Text("Delete"),
                                      onPressed: () {
                                        Navigator.pop(context);
                                        _deleteRequest(req['id']);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
