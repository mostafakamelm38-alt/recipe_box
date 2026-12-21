import 'package:flutter/material.dart';

/// First screen of the app. It only shows the logo while the router guard
/// waits for the saved session to be read from shared_preferences.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // The local asset registered in pubspec.yaml.
            Image.asset('assets/images/logo.png', width: 110, height: 110),
            const SizedBox(height: 16),
            Text('Recipe Box', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 24),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
