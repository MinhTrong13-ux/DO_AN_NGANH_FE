import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/storage/local_storage.dart';
import 'core/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorage.init();
  runApp(const AgritechApp());
}

class AgritechApp extends StatelessWidget {
  const AgritechApp({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Nông Nghiệp Số',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: Colors.green,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      debugShowCheckedModeBanner: false,

      initialRoute: AppRoutes.getInitialRoute(),
      getPages: AppRoutes.routes,
    );
  }
}