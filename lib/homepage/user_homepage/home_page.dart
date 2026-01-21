import 'package:blooddonationappclient/allRequest/all_request.dart';
import 'package:blooddonationappclient/homepage/user_homepage/actual_home_page.dart';

import 'package:blooddonationappclient/splash/logo.dart';
import 'package:blooddonationappclient/profile/profile.dart';

import 'package:blooddonationappclient/request/request.dart';
import 'package:blooddonationappclient/searchDonor/search_donor.dart';
import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? profiles;
  int currentPage = 0;
  // @override
  // void initState() {
  //   super.initState();
  //   _loadProfile();
  // }

  // Future<void> _loadProfile() async {
  //   final auth = context.read<AuthProvider>();
  //   final userId = auth.user?.id;
  //   debugPrint(userId.toString());
  //   if (userId == null) {
  //     setState(() {
  //       loading = false;
  //     });
  //     return;
  //   }
  //   debugPrint("Auth userId: $userId");
  //   final data = await _supabase
  //       .from('profiles')
  //       .select()
  //       .eq('id', userId)
  //       .maybeSingle();
  //   debugPrint("Profile query result: $data");
  //   setState(() {
  //     profiles = data;
  //     loading = false;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    // final auth = context.watch<AuthProvider>();
    // final profile = auth.profile;
    // bool loading = auth.loading;

    List<Widget> pages = [
      ActualHomePage(),
      SearchDonor(),
      AllRequest(),
      MyProfile(),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            MyLogo(size: 40),
            SizedBox(width: 8),
            Text("LifeBlood"),
          ],
        ),
      ),
      body: Scaffold(
        body: pages[currentPage],
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const Request()),
            );
          },
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),

        bottomNavigationBar: BottomNavigationBar(
          onTap: (value) {
            setState(() {
              currentPage = value;
            });
          },
          currentIndex: currentPage,
          iconSize: 35,
          selectedFontSize: 0,
          unselectedFontSize: 0,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                Icons.home,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.verified_user,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.bloodtype,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: 'All Requests',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.dashboard,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
