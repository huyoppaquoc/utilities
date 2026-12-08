import 'package:flutter/material.dart';

import 'screens/utility_home_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const UtilityHubApp());
}

class UtilityHubApp extends StatelessWidget {
  const UtilityHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Little Tools',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const UtilityHomePage(),
    );
  }
}
