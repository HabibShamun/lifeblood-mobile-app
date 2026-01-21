import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserManagement extends StatefulWidget {
  const UserManagement({super.key});

  @override
  State<UserManagement> createState() => _UserManagementState();
}

class _UserManagementState extends State<UserManagement> {
  final SupabaseClient supabase = Supabase.instance.client;

  List<Map<String, dynamic>> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => loading = true);
    try {
      final data = await supabase
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      users = List<Map<String, dynamic>>.from(data as List);
    } catch (e) {
      debugPrint("Error loading users: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading users: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _toggleStatus(String id, String currentStatus) async {
    final newStatus = currentStatus == 'active' ? 'disabled' : 'active';
    try {
      await supabase
          .from('profiles')
          .update({'status': newStatus})
          .eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User status updated to $newStatus")),
      );
      await _loadUsers();
    } catch (e) {
      debugPrint("Error updating status: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error updating status: $e")));
    }
  }

  Future<void> _deleteUser(String id) async {
    try {
      await supabase.from('profiles').delete().eq('id', id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User deleted successfully")),
      );
      await _loadUsers();
    } catch (e) {
      debugPrint("Error deleting user: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error deleting user: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('User Management'),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadUsers,
              child: users.isEmpty
                  ? const Center(child: Text("No users found"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        final name = user['userName'] ?? 'Unknown';
                        final email = user['email'] ?? 'N/A';
                        final status = user['status'] ?? 'active';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            title: Text(name),
                            subtitle: Text(email),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    status == 'active'
                                        ? Icons.toggle_on
                                        : Icons.toggle_off,
                                    color: status == 'active'
                                        ? Colors.green
                                        : Colors.grey,
                                    size: 32,
                                  ),
                                  tooltip: 'Toggle Status',
                                  onPressed: () =>
                                      _toggleStatus(user['id'], status),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  tooltip: 'Delete User',
                                  onPressed: () => showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Confirm Delete"),
                                      content: const Text(
                                        "Are you sure you want to delete this user?",
                                      ),
                                      actions: [
                                        TextButton(
                                          child: const Text("Cancel"),
                                          onPressed: () =>
                                              Navigator.pop(context),
                                        ),
                                        TextButton(
                                          child: const Text("Delete"),
                                          onPressed: () {
                                            Navigator.pop(context);
                                            _deleteUser(user['id']);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
