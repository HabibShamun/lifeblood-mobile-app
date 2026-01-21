import 'package:blooddonationappclient/homepage/user_homepage/activities_card.dart';
import 'package:blooddonationappclient/homepage/user_homepage/slider.dart';
import 'package:blooddonationappclient/provider/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ActualHomePage extends StatefulWidget {
  const ActualHomePage({super.key});

  @override
  State<ActualHomePage> createState() => _ActualHomePageState();
}

class _ActualHomePageState extends State<ActualHomePage> {
  final supabase = Supabase.instance.client;

  List<dynamic> donations = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchMyDonations();
  }

  Future<void> _fetchMyDonations() async {
    final auth = context.read<AuthProvider>();
    final currentUserId = auth.user?.id;

    try {
      final response = await supabase
          .from('donations')
          .select()
          .eq('donor_id', currentUserId!)
          .eq('status', 'done')
          .order('created_at', ascending: false);

      setState(() {
        donations = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Failed to load donations";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          const HomeSlider(),

          const SizedBox(height: 20),
          Text(
            'My Donations',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          if (isLoading)
            const CircularProgressIndicator()
          else if (errorMessage != null)
            Text(errorMessage!)
          else if (donations.isEmpty)
            const Text("No completed donations yet")
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: donations.length,
              itemBuilder: (context, index) {
                final donation = donations[index];
                final createdAt = DateTime.parse(donation['created_at']);

                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 16,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.favorite, color: Colors.red),
                    title: Text(
                      "Donation for Request #${donation['request_id']}",
                    ),
                    subtitle: Text(
                      "Completed on: "
                      "${createdAt.day}/${createdAt.month}/${createdAt.year}",
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 30),

          Text(
            'Our Activities',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              MyActivities(cardText: 'Donate Blood', icon: Icons.favorite),
              SizedBox(width: 20),
              MyActivities(cardText: 'Request Blood', icon: Icons.bloodtype),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              MyActivities(cardText: 'View Requests', icon: Icons.list_alt),
              SizedBox(width: 20),
              MyActivities(cardText: 'Search Donor', icon: Icons.people),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
