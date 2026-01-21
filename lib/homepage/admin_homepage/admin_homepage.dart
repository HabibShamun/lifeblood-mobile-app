import 'package:blooddonationappclient/homepage/admin_homepage/request_management.dart';
import 'package:blooddonationappclient/homepage/admin_homepage/user_managent.dart';
import 'package:blooddonationappclient/provider/auth_provider.dart';
import 'package:blooddonationappclient/splash/logo.dart';
import 'package:blooddonationappclient/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final SupabaseClient supabase = Supabase.instance.client;

  int userCount = 0;
  int requestCount = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => loading = true);

    try {
      final userData = await supabase.from('profiles').select();
      userCount = (userData as List).length;

      final requestData = await supabase.from('blood_requests').select();
      requestCount = (requestData as List).length;
    } catch (e) {
      debugPrint("Error loading dashboard: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _signOut() async {
    final auth = context.read<AuthProvider>();
    await auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.profile;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MyLogo(size: 40),
            const SizedBox(width: 8),
            const Text('LifeBlood', style: TextStyle(color: Colors.white)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: _signOut,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: Colors.red.shade50,
                      child: ListTile(
                        leading: const Icon(Icons.admin_panel_settings),
                        title: Text(profile?['userName'] ?? 'Admin'),
                        subtitle: Text('Role: ${profile?['role'] ?? 'admin'}'),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.people),
                        title: Text('Total Users: $userCount'),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.bloodtype),
                        title: Text('Total Blood Requests: $requestCount'),
                      ),
                    ),
                    const SizedBox(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.manage_accounts),
                            label: const Text(
                              "Manage Users",
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const UserManagement(),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.list_alt),
                            label: const Text(
                              "Manage Requests",
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RequestManagement(),
                                ),
                              );
                            },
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
}
