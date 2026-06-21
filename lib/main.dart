import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/auth/auth_screen.dart';
import 'screens/home_shell.dart';
import 'services/app_state.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HangoApp());
}

class HangoApp extends StatelessWidget {
  const HangoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..restoreSession(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'HanGo',
        theme: AppTheme.light(),
        home: Consumer<AppState>(
          builder: (context, state, _) {
            if (state.isBooting) {
              return const _BootView();
            }
            return state.isAuthenticated
                ? const HomeShell()
                : const AuthScreen();
          },
        ),
      ),
    );
  }
}

class _BootView extends StatelessWidget {
  const _BootView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    );
  }
}
