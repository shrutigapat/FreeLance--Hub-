import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../data/mock_data.dart';
import '../models/project.dart';
import '../utils/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'app_shell.dart';

class BrowseProjectsScreen extends StatefulWidget {
  const BrowseProjectsScreen({super.key});
  @override
  State<BrowseProjectsScreen> createState() => _BrowseProjectsScreenState();
}

class _BrowseProjectsScreenState extends State<BrowseProjectsScreen> {
  String query = '';
  String selectedCategory = 'All projects';

  static const categories = [
    'All projects',
    'Web Development',
    'Design & Creative',
    'Writing',
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Project>>(
      valueListenable: projectStore,
      builder: (context, allProjects, _) {
        final projects = allProjects
            .where(
              (p) =>
                  (selectedCategory == 'All projects' ||
                      (selectedCategory == 'Writing'
                          ? p.category == 'Writing & Translation'
                          : p.category == selectedCategory)) &&
                  (query.trim().isEmpty ||
                      p.title.toLowerCase().contains(query.toLowerCase()) ||
                      p.client.toLowerCase().contains(query.toLowerCase()) ||
                      p.description.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ||
                      p.category.toLowerCase().contains(query.toLowerCase()) ||
                      p.tags.any(
                        (tag) =>
                            tag.toLowerCase().contains(query.toLowerCase()),
                      )),
            )
            .toList();
        return AppShell(
          title: 'Browse projects',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Find your next project',
                subtitle: 'Explore opportunities curated for student talent.',
              ),
              const SizedBox(height: 24),
              TextField(
                onChanged: (value) => setState(() => query = value),
                decoration: const InputDecoration(
                  hintText: 'Search projects, skills or categories',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 23),
              Wrap(
                spacing: 8,
                children: categories
                    .map(
                      (category) => FilterChip(
                        label: Text(category),
                        selected: selectedCategory == category,
                        selectedColor: AppTheme.blue,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selectedCategory == category
                              ? Colors.white
                              : AppTheme.ink,
                          fontWeight: selectedCategory == category
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                        onSelected: (_) {
                          setState(() => selectedCategory = category);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 410,
                  mainAxisExtent: 300,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: projects.length,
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
          ),
        );
      },
    );
  }
}

class ProjectDetailsScreen extends StatefulWidget {
  const ProjectDetailsScreen({super.key, required this.project});
  final Project project;

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  late Future<Project?> _projectFuture;

  @override
  void initState() {
    super.initState();
    _projectFuture = _loadProject();
  }

  Future<Project?> _loadProject() {
    final id = widget.project.id;
    if (id == null) return Future.value(widget.project);
    return DatabaseHelper.instance.getProjectById(id);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Project?>(
    future: _projectFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return AppShell(
          title: 'Project details',
          child: Text('Could not load project: ${snapshot.error}'),
        );
      }
      if (!snapshot.hasData) {
        return const AppShell(
          title: 'Project details',
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final project = snapshot.data!;
      return AppShell(
        title: 'Project details',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to projects'),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.category.toUpperCase(),
                                style: const TextStyle(
                                  color: AppTheme.blue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                project.title,
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.ink,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Posted by ${project.client} · ${project.posted}',
                                style: const TextStyle(color: AppTheme.muted),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: project.id == null
                              ? null
                              : () async {
                                  try {
                                    await projectStore.setSaved(
                                      project,
                                      !project.isSaved,
                                    );
                                    if (!context.mounted) return;
                                    setState(() {
                                      _projectFuture = _loadProject();
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          project.isSaved
                                              ? 'Project removed from saved projects.'
                                              : 'Project saved.',
                                        ),
                                      ),
                                    );
                                  } catch (error) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not save project: $error',
                                        ),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(
                            Icons.bookmark_border_rounded,
                            size: 18,
                          ),
                          label: Text(
                            project.isSaved ? 'Saved project' : 'Save project',
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 38),
                    Text(
                      project.description,
                      style: const TextStyle(fontSize: 16, height: 1.6),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Skills needed',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: project.tags
                          .map((t) => Chip(label: Text(t)))
                          .toList(),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Project budget',
                              style: TextStyle(color: AppTheme.muted),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              project.budget,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        PrimaryButton(
                          label: 'Apply now',
                          icon: Icons.arrow_forward,
                          onPressed: () => Navigator.pushNamed(
                            context,
                            '/apply',
                            arguments: project,
                          ),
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
    },
  );
}

class ApplyScreen extends StatefulWidget {
  const ApplyScreen({super.key, required this.project});
  final Project project;

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _coverLetterController = TextEditingController();
  final _budgetController = TextEditingController();

  @override
  void dispose() {
    _coverLetterController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (widget.project.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This project is not available in SQLite.'),
        ),
      );
      return;
    }
    try {
      await applicationStore.add(
        Application(
          project: widget.project,
          status: 'In review',
          appliedOn: DateTime.now().toIso8601String().substring(0, 10),
          coverLetter: _coverLetterController.text.trim(),
          proposedBudget: _budgetController.text.trim(),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit application: $error')),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Application submitted successfully.')),
    );
    Navigator.pushNamed(context, '/applications');
  }

  @override
  Widget build(BuildContext context) => AppShell(
    title: 'Apply for project',
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apply for ${widget.project.title}',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Tell the client why you are a great fit.',
              style: const TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _coverLetterController,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: 'Cover letter',
                hintText:
                    'Share your approach, relevant experience and availability...',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _budgetController,
              decoration: InputDecoration(labelText: 'Your proposed budget'),
            ),
            const SizedBox(height: 22),
            Align(
              alignment: Alignment.centerRight,
              child: PrimaryButton(
                label: 'Submit application',
                onPressed: _submitApplication,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
