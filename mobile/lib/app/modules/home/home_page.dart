import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../discover/discover_page.dart';
import '../events/events_page.dart';
import '../feed/feed_page.dart';
import '../profile/profile_page.dart';

class HomeController extends GetxController {
  final tab = 0.obs;
}

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final c = Get.put(HomeController());

  late final _pages = [
    DiscoverPage(),
    FeedPage(),
    EventsPage(),
    ProfilePage(),
  ];

  static const _titles = ['Discover', 'Feed', 'Events', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          appBar: AppBar(
            title: Text(
              c.tab.value == 0 ? 'DevAdda' : _titles[c.tab.value],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: IndexedStack(index: c.tab.value, children: _pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: c.tab.value,
            onDestinationSelected: (i) => c.tab.value = i,
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Discover'),
              NavigationDestination(
                  icon: Icon(Icons.dynamic_feed_outlined),
                  selectedIcon: Icon(Icons.dynamic_feed),
                  label: 'Feed'),
              NavigationDestination(
                  icon: Icon(Icons.event_outlined),
                  selectedIcon: Icon(Icons.event),
                  label: 'Events'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile'),
            ],
          ),
        ));
  }
}
