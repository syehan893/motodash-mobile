import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motodash/app/routes/router.dart';
import 'package:motodash/config.dart';
import 'package:motodash/core/injection/injection.dart';
import 'package:motodash/views/providers/provider.dart';
import 'package:motodash/views/screens/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  String supabaseUrlKey = Config.supabaseKey;
  String supabaseAnonKey = Config.supabaseAnonKey;

  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    Supabase.initialize(
      url: supabaseUrlKey,
      anonKey: supabaseAnonKey,
    ),
    configureDependencies(),
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: Brightness.dark,
          statusBarIconBrightness: Brightness.dark),
    );
    print("== 2 ==");
    return GlobalStateProvider(
      child: MaterialApp.router(
        routerConfig: router,
        theme: ThemeData(),
      ),
      //  child: Tes()
      
    );
  }
}

class Tes extends StatefulWidget {
  const Tes({super.key});

  @override
  State<Tes> createState() => _TesState();
}

class _TesState extends State<Tes> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("======"),),
    );
  }
}