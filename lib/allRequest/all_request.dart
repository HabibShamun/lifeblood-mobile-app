import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AllRequest extends StatelessWidget {
  const AllRequest({super.key});

  Future<void> volunteer(BuildContext context, dynamic requestId) async {
    final supabase = Supabase.instance.client;
    final userId = supabase.auth.currentUser?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You must be logged in to volunteer")),
      );
      return;
    }

    try {
      await supabase.from('donations').insert({
        'request_id': requestId,
        'donor_id': userId,
        'created_at': DateTime.now().toIso8601String(),
      });

      await supabase
          .from('blood_requests')
          .update({'status': 'inprogress'})
          .eq('id', requestId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You volunteered successfully")),
      );
    } catch (e) {
      debugPrint("Error volunteering: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> markDone(BuildContext context, dynamic requestId) async {
    final supabase = Supabase.instance.client;

    try {
      await supabase
          .from('blood_requests')
          .update({'status': 'done'})
          .eq('id', requestId);

      await supabase
          .from('donations')
          .update({'status': 'done'})
          .eq('request_id', requestId);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Request marked as done")));
    } catch (e) {
      debugPrint("Error marking done: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> deleteRequest(BuildContext context, dynamic requestId) async {
    final supabase = Supabase.instance.client;

    try {
      await supabase.from('blood_requests').delete().eq('id', requestId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request deleted successfully")),
      );
    } catch (e) {
      debugPrint("Error deleting request: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final currentUserId = supabase.auth.currentUser?.id;

    final stream = supabase
        .from('blood_requests')
        .stream(primaryKey: ['id'])
        .order('created_at');

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: stream,
      initialData: const [],
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final requests = snapshot.data!;
        if (requests.isEmpty) {
          return const Center(child: Text("No blood requests found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];

            final bloodGroup = request['bloodGroup'] ?? '';
            final hospitalName = request['hospitalName'] ?? '';
            final hospitalAddress = request['hospitalAddress'] ?? '';
            final city = request['city'] ?? '';
            final phone = request['requesterNumber'] ?? '';
            final status = request['status'] ?? 'pending';
            final requestedBy = request['requestedBy'];

            final neededByRaw = request['neededBy'];
            final neededBy = neededByRaw != null
                ? DateTime.tryParse(
                    neededByRaw,
                  )?.toLocal().toString().split(' ').first
                : 'Unknown';

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.bloodtype, color: Colors.red),
                      title: Text("$bloodGroup needed"),
                      subtitle: Text(
                        "$hospitalName\n"
                        "Address: $hospitalAddress\n"
                        "City: $city\n"
                        "Phone: $phone\n"
                        "Needed by: $neededBy\n"
                        "Status: $status",
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Builder(
                        builder: (_) {
                          if (status == 'pending' &&
                              requestedBy != currentUserId) {
                            return TextButton(
                              onPressed: () {
                                final requestId = request['id'];
                                volunteer(context, requestId);
                              },
                              child: const Text(
                                "Volunteer",
                                style: TextStyle(color: Colors.red),
                              ),
                            );
                          } else if (status == 'inprogress' &&
                              requestedBy == currentUserId) {
                            return TextButton(
                              onPressed: () {
                                final requestId = request['id'];
                                markDone(context, requestId);
                              },
                              child: const Text(
                                "Mark Done",
                                style: TextStyle(color: Colors.green),
                              ),
                            );
                          } else if (status == 'pending' &&
                              requestedBy == currentUserId) {
                            return TextButton(
                              onPressed: () {
                                final requestId = request['id'];
                                deleteRequest(context, requestId);
                              },
                              child: const Text(
                                "Delete",
                                style: TextStyle(color: Colors.grey),
                              ),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
