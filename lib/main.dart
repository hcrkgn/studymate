import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/auth_service.dart';
import 'services/group_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(StudyMateApp());
}

/// Root widget wiring authentication state, REST API services, and theme.
class StudyMateApp extends StatefulWidget {
  final AuthService? authService;
  final GroupService? groupService;

  const StudyMateApp({
    super.key,
    this.authService,
    this.groupService,
  });

  @override
  State<StudyMateApp> createState() => _StudyMateAppState();
}

class _StudyMateAppState extends State<StudyMateApp> {
  late final AuthService _authService;
  late final GroupService _groupService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _groupService = widget.groupService ?? GroupService(_authService.apiClient);
    _authService.restoreSession();
  }

  @override
  void dispose() {
    if (widget.authService == null) {
      _authService.dispose();
    }
    if (widget.groupService == null) {
      _groupService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyMate',
      theme: AppTheme.lightTheme,
      home: ListenableBuilder(
        listenable: _authService,
        builder: (context, _) {
          if (_authService.isInitializing) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.groups_rounded,
                      size: 56,
                      color: AppTheme.primaryColor,
                    ),
                    SizedBox(height: 16),
                    CircularProgressIndicator(),
                  ],
                ),
              ),
            );
          }

          if (!_authService.isAuthenticated) {
            return LoginScreen(authService: _authService);
          }

          return MainShell(
            authService: _authService,
            groupService: _groupService,
          );
        },
      ),
    );
  }
}
