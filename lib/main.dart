import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  runApp(const AuraApp());
}

class AuraApp extends StatefulWidget {
  const AuraApp({super.key});

  @override
  State<AuraApp> createState() => _AuraAppState();
}

class _AuraAppState extends State<AuraApp> {
  late final AppProvider _appProvider;
  late final _router = createAppRouter(_appProvider);

  @override
  void initState() {
    super.initState();
    _appProvider = AppProvider();
  }

  @override
  void dispose() {
    _appProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppProvider>.value(
      value: _appProvider,
      child: MaterialApp.router(
        title: 'Aura Clothing',
        debugShowCheckedModeBanner: false,
        theme: AuraTheme.themeData,
        routerConfig: _router,
      ),
    );
  }
}
