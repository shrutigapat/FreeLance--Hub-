import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/project.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const BrandMark(),
      actions: [
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/messages'),
          icon: const Icon(Icons.chat_bubble_outline),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFFE8F0FF),
            child: Text(
              'SG',
              style: TextStyle(
                color: AppTheme.blue,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
    drawer: NavigationDrawer(title: title),
    body: Row(
      children: [
        if (MediaQuery.sizeOf(context).width >= 900)
          SizedBox(
            width: 245,
            child: NavigationDrawer(title: title, permanent: true),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: child,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class NavigationDrawer extends StatefulWidget {
  const NavigationDrawer({
    super.key,
    required this.title,
    this.permanent = false,
  });
  final String title;
  final bool permanent;

  @override
  State<NavigationDrawer> createState() => _NavigationDrawerState();
}

class _NavigationDrawerState extends State<NavigationDrawer> {
  bool _isNavigating = false;

  @override
  Widget build(BuildContext context) => Drawer(
    child: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 16, 25),
            child: widget.permanent
                ? const Text(
                    'WORKSPACE',
                    style: TextStyle(
                      color: AppTheme.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      letterSpacing: 1,
                    ),
                  )
                : const BrandMark(),
          ),
          Expanded(
            child: ListView(
              children: [
                _nav(
                  context,
                  'Dashboard',
                  Icons.grid_view_rounded,
                  '/student-dashboard',
                ),
                _nav(
                  context,
                  'Browse projects',
                  Icons.search_rounded,
                  '/browse',
                ),
                _nav(
                  context,
                  'My applications',
                  Icons.assignment_outlined,
                  '/applications',
                ),
                _nav(
                  context,
                  'Saved projects',
                  Icons.bookmark_border_rounded,
                  '/saved',
                ),
                const Divider(),
                _nav(
                  context,
                  'Post a project',
                  Icons.add_circle_outline,
                  '/post-project',
                ),
                _nav(
                  context,
                  'My projects',
                  Icons.folder_open_outlined,
                  '/my-projects',
                ),
                _nav(
                  context,
                  'Messages',
                  Icons.chat_bubble_outline,
                  '/messages',
                ),
                const Divider(),
                _nav(
                  context,
                  'Profile & portfolio',
                  Icons.person_outline,
                  '/profile',
                ),
                _nav(context, 'Settings', Icons.settings_outlined, '/settings'),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () => _navigate('/'),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 14),
        ],
      ),
    ),
  );
  Widget _nav(
    BuildContext context,
    String label,
    IconData icon,
    String route,
  ) => ListTile(
    leading: Icon(
      icon,
      color: widget.title == label ? AppTheme.blue : AppTheme.muted,
    ),
    title: Text(label),
    selected: widget.title == label,
    selectedTileColor: const Color(0xFFEFF4FF),
    onTap: () => _navigate(route),
  );

  void _navigate(String route) {
    if (_isNavigating) return;
    if (widget.title == _labelForRoute(route)) return;
    _isNavigating = true;

    final navigator = Navigator.of(context);
    if (widget.permanent) {
      // Keep the current route in the stack so navigation is safe even when
      // the sidebar is rendered from the app's first active route.
      navigator.pushNamed(route);
      return;
    }

    // Atomically close the drawer and open the selected page.
    navigator.popAndPushNamed(route);
  }

  String _labelForRoute(String route) {
    const labels = {
      '/student-dashboard': 'Dashboard',
      '/browse': 'Browse projects',
      '/applications': 'My applications',
      '/saved': 'Saved projects',
      '/post-project': 'Post a project',
      '/my-projects': 'My projects',
      '/messages': 'Messages',
      '/profile': 'Profile & portfolio',
      '/settings': 'Settings',
      '/': '',
    };
    return labels[route] ?? '';
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.isClient});
  final bool isClient;
  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Dashboard',
      child: ValueListenableBuilder<List<Project>>(
        valueListenable: projectStore,
        builder: (context, projects, _) => ValueListenableBuilder<List<Application>>(
          valueListenable: applicationStore,
          builder: (context, applications, _) {
            final activeProjects = projects
                .where(
                  (project) => project.ownerId == 1 && project.status == 'Open',
                )
                .length;
            final stats = isClient
                ? [
                    [
                      'Active projects',
                      '$activeProjects',
                      Icons.folder_copy_outlined,
                    ],
                    [
                      'New applications',
                      '${applicationStore.clientApplicationCount}',
                      Icons.people_outline,
                    ],
                    ['Total spent', '₹42,500', Icons.payments_outlined],
                  ]
                : [
                    [
                      'Applied projects',
                      '${applications.length}',
                      Icons.send_outlined,
                    ],
                    ['Profile views', '248', Icons.visibility_outlined],
                    [
                      'Total earned',
                      '₹28,400',
                      Icons.account_balance_wallet_outlined,
                    ],
                  ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(
                  title: 'Good Morning',
                  subtitle: isClient
                      ? 'Manage your projects and find great student talent.'
                      : 'Here is what is happening with your freelance journey.',
                ),
                const SizedBox(height: 25),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: stats
                      .map(
                        (x) => _Stat(
                          label: x[0] as String,
                          value: x[1] as String,
                          icon: x[2] as IconData,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    const Text(
                      'Recommended for you',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/browse'),
                      child: const Text('View all'),
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 410,
                    mainAxisExtent: 300,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: projects.length > 2 ? 2 : projects.length,
                  itemBuilder: (_, i) => ProjectCard(
                    project: projects[i],
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/project',
                      arguments: projects[i],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.icon});
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(19),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.blue),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
