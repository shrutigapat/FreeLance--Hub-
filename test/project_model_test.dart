import 'package:flutter_test/flutter_test.dart';
import 'package:freelancehub/models/project.dart';

void main() {
  test('Project converts all stored fields to and from SQLite values', () {
    const project = Project(
      id: 24,
      title: 'SQLite test project',
      client: 'Test client',
      category: 'Web Development',
      budget: '₹2,000',
      description: 'A project created by the model test.',
      tags: ['Flutter', 'SQLite'],
      posted: 'Just now',
      status: 'Open',
      ownerId: 1,
      isSaved: true,
    );

    final databaseValues = project.toMap();
    databaseValues['is_saved'] = 1;
    final restored = Project.fromMap(databaseValues);

    expect(restored.id, project.id);
    expect(restored.title, project.title);
    expect(restored.client, project.client);
    expect(restored.category, project.category);
    expect(restored.budget, project.budget);
    expect(restored.description, project.description);
    expect(restored.tags, project.tags);
    expect(restored.posted, project.posted);
    expect(restored.status, project.status);
    expect(restored.ownerId, project.ownerId);
    expect(restored.isSaved, isTrue);
  });
}
