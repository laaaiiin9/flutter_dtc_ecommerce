// Root application widget configuration.
import 'package:app/app/router.dart';
import 'package:app/app/routes.dart';
import 'package:app/app/theme.dart';
import 'package:flutter/material.dart';

class DTCApp extends StatelessWidget {
  const DTCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HomeEase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
