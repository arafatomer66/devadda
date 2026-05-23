import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme.dart';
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
    return Obx(() {
      final isProfile = c.tab.value == 3;
      return Scaffold(
        extendBodyBehindAppBar: isProfile,
        appBar: isProfile
            ? null
            : AppBar(
                title: c.tab.value == 0
                    ? ShaderMask(
                        shaderCallback: (r) =>
                            AppTheme.brandGradient.createShader(r),
                        child: const Text('DevAdda',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 24)),
                      )
                    : Text(_titles[c.tab.value]),
                actions: [
                  if (c.tab.value == 0)
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                  const SizedBox(width: 6),
                ],
              ),
        body: IndexedStack(index: c.tab.value, children: _pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppTheme.ink.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: c.tab.value,
            onDestinationSelected: (i) => c.tab.value = i,
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore, color: AppTheme.indigo),
                  label: 'Discover'),
              NavigationDestination(
                  icon: Icon(Icons.dynamic_feed_outlined),
                  selectedIcon:
                      Icon(Icons.dynamic_feed, color: AppTheme.indigo),
                  label: 'Feed'),
              NavigationDestination(
                  icon: Icon(Icons.event_outlined),
                  selectedIcon: Icon(Icons.event, color: AppTheme.indigo),
                  label: 'Events'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person, color: AppTheme.indigo),
                  label: 'Profile'),
            ],
          ),
        ),
      );
    });
  }
}
