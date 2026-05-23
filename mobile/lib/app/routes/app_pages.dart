import 'package:get/get.dart';

import '../modules/auth/login_page.dart';
import '../modules/home/home_page.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(name: Routes.login, page: () => LoginPage()),
    GetPage(name: Routes.home, page: () => HomePage()),
  ];
}
