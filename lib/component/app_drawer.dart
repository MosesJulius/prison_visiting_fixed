import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/constants.dart';
import 'package:prison_visiting_fixed/dashboard/add_prisoner_screen.dart';
import 'package:prison_visiting_fixed/dashboard/add_staff_screen.dart';
import 'package:prison_visiting_fixed/dashboard/banned_visitors_page.dart';
import 'package:prison_visiting_fixed/dashboard/inmate_list_page.dart';
import 'package:prison_visiting_fixed/dashboard/staff_list_page.dart';
import 'package:prison_visiting_fixed/dashboard/visitors_list_page.dart';
import 'package:prison_visiting_fixed/screen/signin_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required Null Function(int index) onTabSelected});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: kPrimaryColor),
            child: const Text(
              'Prison Visit Admin',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ExpansionTile(
            leading: const Icon(Icons.people),
            title: const Text('Visitor Management'),
            children: [
              ListTile(
                title: const Text('All Visitors'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => VisitorsListPage()),
                  );
                },
              ),
              ListTile(
                title: const Text('Banned Visitors'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BannedVisitorsPage(),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: const Icon(Icons.badge),
            title: const Text('Staff Management'),
            children: [
              ListTile(
                title: const Text('All Staff'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StaffListPage(),
                    ),
                  );
                },
              ),
              ListTile(
                title: const Text('Add Staff'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddStaffScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: const Icon(Icons.account_box),
            title: const Text('Inmate Management'),
            children: [
              ListTile(
                title: const Text('All Inmates'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const InmateListPage(),
                    ),
                  );
                },
              ),
              ListTile(
                title: const Text('Add Inmate'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddPrisonerScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Security Settings'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('System Settings'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SigninScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
