import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/component/drawer_item.dart';
import 'package:prison_visiting_fixed/component/drawer_items.dart';
import 'package:prison_visiting_fixed/screen/home_screen.dart';
import 'package:prison_visiting_fixed/screen/navigation_provider.dart';
import 'package:prison_visiting_fixed/screen/request_visit.dart';
import 'package:prison_visiting_fixed/screen/schedule_screen.dart';
import 'package:prison_visiting_fixed/screen/signin_screen.dart';
import 'package:provider/provider.dart';

class NavigationDrawerSScreen extends StatelessWidget {
  final EdgeInsets padding = EdgeInsets.symmetric(horizontal: 20.0);

  NavigationDrawerSScreen({super.key});

  bool get isCollapsed => false;

  get icon => isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safeArea = EdgeInsets.only(
      top: MediaQuery.of(context).viewPadding.top,
    );

    final NavigationProvider provider = Provider.of<NavigationProvider>(
      context,
    );
    final bool isCollapsed = provider.isCollapsed;
    // ignore: sized_box_for_whitespace
    return Container(
      width: isCollapsed ? MediaQuery.of(context).size.width * 0.6 : null,
      child: Drawer(
        // Remove elevation and Material transparency
        child: Container(
          color: Colors.blueGrey[900], // Restore to a solid background color
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 24.0).add(safeArea),
                width: double.infinity,
                color: Colors.white12,
                child: buildHeader(isCollapsed),
              ),
              buildList(
                items: itemFirst,
                isCollapsed: isCollapsed,
                padding: null,
              ),
              Spacer(),
              buildCollapsedIcon(context, isCollapsed),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

Widget buildList({
  required List<DrawerItem> items,
  required bool isCollapsed,
  required dynamic padding,
}) => ListView.separated(
  padding: isCollapsed ? EdgeInsets.zero : padding,
  shrinkWrap: true,
  primary: false,
  itemCount: items.length,
  separatorBuilder: (context, index) => SizedBox(height: 16),
  itemBuilder: (context, index) {
    final item = items[index];

    return buildMenuItem(
      isCollapsed: isCollapsed,
      text: item.title,
      icon: item.icon,
      onClicked: () => selectedItem(context, index),
    );
  },
);

void selectedItem(BuildContext context, int index) {
  navigateTo(page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (context) => page));

  Navigator.of(context).pop();

  switch (index) {
    case 0:
      navigateTo(HomeScreen());
      break;
  }
  switch (index) {
    case 1:
      navigateTo(ScheduleScreen());
      break;
  }
  switch (index) {
    case 2:
      navigateTo(RequestVisit());
      break;
  }
  switch (index) {
    case 3:
      navigateTo(SigninScreen());
      break;
  }
  switch (index) {
    case 4:
      navigateTo(HomeScreen());
      break;
  }
}

Widget buildHeader(bool isCollapsed) => Row(
  children: [
    const SizedBox(width: 24),
    FlutterLogo(size: 48),
    const SizedBox(width: 16),
    Text(
      'Visitor Dashboard',
      style: TextStyle(
        fontSize: 20,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
  ],
);

Widget buildCollapsedIcon(BuildContext context, bool isCollapsed) {
  final double size = 52.0;
  final icon = isCollapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios;
  final alignment = isCollapsed ? Alignment.center : Alignment.centerLeft;
  final margin = isCollapsed ? null : EdgeInsets.only(right: 16.0);
  return Container(
    alignment: alignment,
    margin: margin,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        // ignore: sized_box_for_whitespace
        child: Container(
          width: size,
          height: size,
          child: Icon(icon, color: Colors.white),
        ),
        onTap: () {
          final provider = Provider.of<NavigationProvider>(
            context,
            listen: false,
          );
          provider.toggleDrawer();
        },
      ),
    ),
  );
}

Widget buildMenuItem({
  required bool isCollapsed,
  required String text,
  required IconData icon,
  VoidCallback? onClicked,
}) {
  final color = Colors.white;
  final leading = Icon(icon, color: color);
  return Material(
    color: Colors.transparent,
    child: isCollapsed
        ? ListTile(
            title: Text(text, style: TextStyle(color: color, fontSize: 16.0)),
            onTap: onClicked,
          )
        : ListTile(
            leading: leading,
            title: Text(text, style: TextStyle(color: color, fontSize: 16.0)),
            onTap: onClicked,
          ),
  );
}
