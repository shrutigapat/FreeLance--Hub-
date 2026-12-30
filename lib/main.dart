import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'models/project.dart';
import 'screens/auth_screen.dart';
import 'screens/app_shell.dart';
import 'screens/home_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/page_screens.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FreelanceHubApp());
}

class FreelanceHubApp extends StatefulWidget {
  const FreelanceHubApp({super.key});

  @override
  State<FreelanceHubApp> createState() => _FreelanceHubAppState();
}

class _FreelanceHubAppState extends State<FreelanceHubApp> {
  late Future<void> _databaseReady;

  @override
  void initState() {
    super.initState();
    _databaseReady = _initializeDatabase();
  }

  Future<void> _initializeDatabase() async {
    if (!kIsWeb) return;
    await projectStore.initialize();
    await applicationStore.initialize();
    await messageStore.initialize();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'FreelanceHub',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialRoute: '/',
    routes: {
      '/': (_) => const HomeScreen(),
      '/auth': (_) => const AuthScreen(),
      '/register': (_) => const AuthScreen(showRegisterInitially: true),
      '/student-dashboard': (_) => const DashboardScreen(isClient: false),
      '/client-dashboard': (_) => const DashboardScreen(isClient: true),
      '/browse': (_) => const BrowseProjectsScreen(),
      '/applications': (_) => const ApplicationsScreen(),
      '/saved': (_) => const SavedProjectsScreen(),
      '/post-project': (_) => const PostProjectScreen(),
      '/my-projects': (_) => const MyProjectsScreen(),
      '/messages': (_) => const MessagesScreen(),
      '/profile': (_) => const ProfileScreen(),
      '/settings': (_) => const SettingsScreen(),
      '/about': (_) => const AboutScreen(),
    },
    onGenerateRoute: (settings) {
      if (settings.name == '/project' || settings.name == '/apply') {
        final project = settings.arguments is Project
            ? settings.arguments! as Project
            : mockProjects.first;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => settings.name == '/project'
              ? ProjectDetailsScreen(project: project)
              : ApplyScreen(project: project),
        );
      }
      return null;
    },
    builder: (context, child) => FutureBuilder<void>(
      future: _databaseReady,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return DatabaseStartupError(
            error: snapshot.error!,
            onRetry: () {
              setState(() => _databaseReady = _initializeDatabase());
            },
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return child ?? const SizedBox.shrink();
      },
    ),
  );
}

class DatabaseStartupError extends StatelessWidget {
  const DatabaseStartupError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_rounded, size: 48),
            const SizedBox(height: 16),
            const Text(
              'FreelanceHub could not open its local SQLite database.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            SelectableText('$error', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    ),
  );
}
