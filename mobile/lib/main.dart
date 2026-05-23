import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/core/initial_binding.dart';
import 'app/core/theme.dart';
import 'app/core/token_store.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const DevAddaApp());
}

class DevAddaApp extends StatelessWidget {
  const DevAddaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'DevAdda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: InitialBinding(),
      initialRoute: TokenStore.isLoggedIn ? Routes.home : Routes.login,
      getPages: AppPages.routes,
    );
  }
}
