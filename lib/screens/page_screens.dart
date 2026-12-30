import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../database/database_export_service.dart';
import '../data/mock_data.dart';
import '../models/project.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'app_shell.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'My applications',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          title: 'My applications',
          subtitle: 'Track every opportunity you have applied for.',
        ),
        const SizedBox(height: 24),
        ValueListenableBuilder<List<Application>>(
          valueListenable: applicationStore,
          builder: (context, applications, _) => Column(
            children: applications
                .map(
                  (a) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(child: Text(a.project.client[0])),
                      title: Text(
                        a.project.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${a.project.client} · Applied ${a.appliedOn}',
                      ),
                      trailing: Chip(label: Text(a.status)),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    ),
  );
}

class SavedProjectsScreen extends StatelessWidget {
  const SavedProjectsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Saved projects',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          title: 'Saved projects',
          subtitle: 'Opportunities you want to come back to.',
        ),
        const SizedBox(height: 24),
        Card(
          color: const Color(0xFFEFF4FF),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.blue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Save any project to keep it here.'),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/browse'),
                  child: const Text('Browse projects'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<Project>>(
          valueListenable: projectStore,
          builder: (context, projects, _) {
            final savedProjects = projects
                .where((project) => project.isSaved)
                .toList();
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 410,
                mainAxisExtent: 300,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: savedProjects.length,
              itemBuilder: (_, i) => ProjectCard(
                project: savedProjects[i],
                onTap: () => Navigator.pushNamed(
                  context,
                  '/project',
                  arguments: savedProjects[i],
                ),
              ),
            );
          },
        ),
      ],
    ),
  );
}

class PostProjectScreen extends StatefulWidget {
  const PostProjectScreen({super.key});
  @override
  State<PostProjectScreen> createState() => _PostProjectScreenState();
}

class _PostProjectScreenState extends State<PostProjectScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _budgetController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _publishProject() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final budget = _budgetController.text.trim();

    if (title.isEmpty || description.isEmpty || budget.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all project fields.')),
      );
      return;
    }

    try {
      await projectStore.addProject(
        Project(
          title: title,
          client: 'Shruti Gapat',
          category: 'Web Development',
          budget: budget,
          description: description,
          tags: const ['New project'],
          posted: 'Just now',
          status: 'Open',
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not publish project: $error')),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project published successfully.')),
    );
    Navigator.pushReplacementNamed(context, '/my-projects');
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Post a project',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Post a new project',
                subtitle: 'Tell talented students what you need help with.',
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(labelText: 'Project title'),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _descriptionController,
                maxLines: 5,
                decoration: InputDecoration(labelText: 'Project description'),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _budgetController,
                decoration: const InputDecoration(labelText: 'Budget'),
              ),
              const SizedBox(height: 22),
              Align(
                alignment: Alignment.centerRight,
                child: PrimaryButton(
                  label: 'Publish project',
                  onPressed: _publishProject,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'My projects',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SectionTitle(
              title: 'My projects',
              subtitle: 'Manage your posted projects.',
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Post project',
              onPressed: () => Navigator.pushNamed(context, '/post-project'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ValueListenableBuilder<List<Project>>(
          valueListenable: projectStore,
          builder: (context, projects, _) {
            final myProjects = projects
                .where((project) => project.ownerId == 1)
                .toList();
            if (myProjects.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('You have not posted any projects yet.'),
              );
            }
            return Column(
              children: myProjects
                  .map(
                    (p) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(p.title),
                        subtitle: Text('${p.budget} · ${p.status}'),
                        trailing: OutlinedButton(
                          onPressed: () {},
                          child: const Text('Applications'),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    ),
  );
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Messages',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          title: 'Messages',
          subtitle: 'Stay connected with your clients and collaborators.',
        ),
        const SizedBox(height: 24),
        ValueListenableBuilder<List<Message>>(
          valueListenable: messageStore,
          builder: (context, messages, _) {
            final latestByClient = <String, Message>{};
            for (final message in messages) {
              latestByClient.putIfAbsent(message.client, () => message);
            }
            return Card(
              child: Column(
                children: latestByClient.entries
                    .map(
                      (entry) => ListTile(
                        leading: CircleAvatar(
                          child: Text(entry.key.substring(0, 1)),
                        ),
                        title: Text(entry.key),
                        subtitle: Text(
                          '${entry.value.body} · ${entry.value.sentAt}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    )
                    .toList(),
              ),
            );
          },
        ),
      ],
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Profile & portfolio',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 560;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shruti Gapat',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text(
                  'UI/UX Designer & Flutter Developer · Delhi',
                  style: TextStyle(color: AppTheme.muted),
                ),
                SizedBox(height: 5),
                Text(
                  'Available for freelance projects',
                  style: TextStyle(color: Colors.green),
                ),
              ],
            );

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: compact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(radius: 32, child: Text('SG')),
                              SizedBox(width: 16),
                              Expanded(child: details),
                            ],
                          ),
                          const SizedBox(height: 18),
                          OutlinedButton(
                            onPressed: () {},
                            child: const Text('Edit profile'),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          const CircleAvatar(radius: 32, child: Text('SG')),
                          const SizedBox(width: 16),
                          Expanded(child: details),
                          OutlinedButton(
                            onPressed: () {},
                            child: const Text('Edit profile'),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About me',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                const Text(
                  'I create clear, thoughtful digital experiences and love turning ideas into delightful products.',
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Skills',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    'Figma',
                    'Flutter',
                    'User research',
                    'Prototyping',
                  ].map((e) => Chip(label: Text(e))).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Portfolio',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: const [
                    _PortfolioItem(
                      title: 'Campus event app',
                      category: 'Flutter app',
                      icon: Icons.phone_iphone_rounded,
                    ),
                    _PortfolioItem(
                      title: 'GreenBite branding',
                      category: 'Visual identity',
                      icon: Icons.palette_outlined,
                    ),
                    _PortfolioItem(
                      title: 'Learnly dashboard',
                      category: 'UI/UX design',
                      icon: Icons.dashboard_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _PortfolioItem extends StatelessWidget {
  const _PortfolioItem({
    required this.title,
    required this.category,
    required this.icon,
  });

  final String title;
  final String category;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.blue, size: 28),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(category, style: const TextStyle(color: AppTheme.muted)),
        ],
      ),
    ),
  );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Settings',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          title: 'Settings',
          subtitle: 'Manage your account preferences.',
        ),
        const SizedBox(height: 22),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Email notifications'),
              ),
              const Divider(height: 1),
              SwitchListTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Profile visibility'),
              ),
              const Divider(height: 1),
              const ListTile(
                title: Text('Change password'),
                trailing: Icon(Icons.chevron_right),
              ),
              if (kDebugMode) const Divider(height: 1),
              if (kDebugMode) const _DatabaseExportTile(),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DatabaseExportTile extends StatefulWidget {
  const _DatabaseExportTile();

  @override
  State<_DatabaseExportTile> createState() => _DatabaseExportTileState();
}

class _DatabaseExportTileState extends State<_DatabaseExportTile> {
  bool _isExporting = false;

  Future<void> _exportDatabase() async {
    setState(() => _isExporting = true);
    try {
      await DatabaseExportService.exportDatabase();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloaded freelancehub.db')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Database export failed: $error')));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.download_outlined),
    title: const Text('Export Database'),
    subtitle: const Text('Download freelancehub.db for development'),
    trailing: _isExporting
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.chevron_right),
    onTap: _isExporting ? null : _exportDatabase,
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const BrandMark()),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How FreelanceHub works',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'A simple, student-first way to turn your skills into experience.',
                style: TextStyle(color: AppTheme.muted, fontSize: 17),
              ),
              const SizedBox(height: 38),
              ...[
                'Create your profile',
                'Find the right fit',
                'Do meaningful work',
              ].asMap().entries.map(
                (e) => Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(20),
                    leading: CircleAvatar(child: Text('0${e.key + 1}')),
                    title: Text(
                      e.value,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: const Text(
                      'Build skills, connect with teams, and grow your portfolio.',
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                label: 'Join FreelanceHub',
                onPressed: () => Navigator.pushNamed(context, '/register'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
