import 'package:flutter/material.dart';

import '../models/utility.dart';
import '../theme/app_theme.dart';
import '../widgets/app_chrome.dart';
import '../widgets/utility_navigation.dart';
import '../widgets/utility_workspace.dart';

class UtilityHomePage extends StatefulWidget {
  const UtilityHomePage({super.key});

  @override
  State<UtilityHomePage> createState() => _UtilityHomePageState();
}

class _UtilityHomePageState extends State<UtilityHomePage> {
  Utility _selected = Utility.base64;

  void _select(Utility utility) {
    setState(() => _selected = utility);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 20 : 40,
                    vertical: compact ? 22 : 34,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppHeader(),
                      const SizedBox(height: 52),
                      Text(
                        'The little things, handled.',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontSize: compact ? 29 : 36),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'A few handy tools for the everyday bits of building.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 34),
                      if (compact) ...[
                        MobileUtilityNavigation(
                          selected: _selected,
                          onSelect: _select,
                        ),
                        const SizedBox(height: 18),
                        UtilityWorkspace(utility: _selected),
                      ] else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 244,
                              child: DesktopUtilityNavigation(
                                selected: _selected,
                                onSelect: _select,
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: UtilityWorkspace(utility: _selected),
                            ),
                          ],
                        ),
                      const SizedBox(height: 28),
                      const AppFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
