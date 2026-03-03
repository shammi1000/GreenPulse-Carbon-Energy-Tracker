import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'state/log_store.dart';
import 'widgets/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GreenPulseApp());
}

class GreenPulseApp extends StatelessWidget {
  const GreenPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LogStore()..init()),
      ],
      child: Consumer<LogStore>(
        builder: (context, store, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'GreenPulse',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: store.themeMode,
            home: const AppShell(),
          );
        },
      ),
    );
  }
}
