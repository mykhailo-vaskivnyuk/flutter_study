import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/providers/storage_page_providers.dart';
import 'package:flutter_app_first/my/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.prefs});

  final SharedPreferencesAsync? prefs;

  @override
  Widget build(BuildContext context) {
    return StoragePageProviders(
      prefs: prefs ?? SharedPreferencesAsync(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        routerConfig: routerConfig,
      ),
    );
  }
}
