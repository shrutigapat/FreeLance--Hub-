import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/project.dart';
import '../utils/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppTheme.blue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.hub_rounded, color: Colors.white, size: 21),
      ),
      const SizedBox(width: 9),
      Flexible(
        child: Text(
          'FreelanceHub',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: dark ? Colors.white : AppTheme.ink,
          ),
        ),
      ),
    ],
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
    label: Text(label),
    style: FilledButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, this.onTap});
  final Project project;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE8F0FF),
                  foregroundColor: AppTheme.blue,
                  child: Text(project.client.substring(0, 1)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    project.client,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                  ),
                ),
                TextButton.icon(
                  onPressed: project.id == null
                      ? null
                      : () async {
                          try {
                            await projectStore.setSaved(
                              project,
                              !project.isSaved,
                            );
                            if (!context.mounted) return;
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
                                content: Text('Could not save project: $error'),
                              ),
                            );
                          }
                        },
                  icon: Icon(
                    project.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                  ),
                  label: Text(project.isSaved ? 'Saved' : 'Save'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              project.title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              project.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.muted, height: 1.45),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: project.tags
                  .map(
                    (tag) => Chip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: const Color(0xFFF0F4FF),
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        color: AppTheme.blue,
                        fontSize: 11,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Text(
                  project.budget,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  project.posted,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w800,
          color: AppTheme.ink,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(subtitle!, style: const TextStyle(color: AppTheme.muted)),
      ],
    ],
  );
}
