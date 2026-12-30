import '../models/project.dart';
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';

final initialMockProjects = <Project>[
  Project(
    title: 'Build a modern portfolio website',
    client: 'Maya Studios',
    category: 'Web Development',
    budget: '₹8,000 - ₹12,000',
    description:
        'Create a polished responsive portfolio for a growing design studio.',
    tags: ['Flutter', 'UI/UX', 'Responsive'],
    posted: '2 hours ago',
    ownerId: 2,
  ),
  Project(
    title: 'Landing page for a student startup',
    client: 'Orbit Labs',
    category: 'Web Development',
    budget: '₹10,000 - ₹15,000',
    description:
        'Build a fast, friendly landing page that explains a new student productivity app.',
    tags: ['React', 'HTML/CSS', 'Responsive'],
    posted: '3 hours ago',
    ownerId: 3,
  ),
  Project(
    title: 'Social media content designer',
    client: 'GreenBite Cafe',
    category: 'Design & Creative',
    budget: '₹5,000 - ₹8,000',
    description: 'Design a month of fun, friendly Instagram posts and stories.',
    tags: ['Canva', 'Branding', 'Social Media'],
    posted: '5 hours ago',
    ownerId: 4,
  ),
  Project(
    title: 'Create a visual identity kit',
    client: 'Northstar Events',
    category: 'Design & Creative',
    budget: '₹7,000 - ₹11,000',
    description:
        'Create a logo, color palette, and social templates for a college event series.',
    tags: ['Figma', 'Illustrator', 'Branding'],
    posted: '8 hours ago',
    ownerId: 5,
  ),
  Project(
    title: 'Write 10 SEO blog articles',
    client: 'Learnly EdTech',
    category: 'Writing & Translation',
    budget: '₹4,000 - ₹6,000',
    description:
        'Research and write approachable articles for college learners.',
    tags: ['Writing', 'SEO', 'Research'],
    posted: 'Yesterday',
    ownerId: 6,
  ),
  Project(
    title: 'Write scripts for educational reels',
    client: 'StudySpark',
    category: 'Writing & Translation',
    budget: '₹3,000 - ₹5,000',
    description:
        'Write concise, engaging scripts that make exam preparation tips easy to understand.',
    tags: ['Copywriting', 'Research', 'Social Media'],
    posted: 'Yesterday',
    ownerId: 7,
  ),
  Project(
    title: 'Short-form video editor',
    client: 'Campus Creators',
    category: 'Video & Animation',
    budget: '₹6,000 - ₹10,000',
    description:
        'Edit energetic reels from supplied footage for a student community.',
    tags: ['Premiere Pro', 'Reels', 'Editing'],
    posted: 'Yesterday',
    ownerId: 8,
  ),
];

final projectStore = ProjectStore(initialMockProjects);

class ProjectStore extends ValueNotifier<List<Project>> {
  ProjectStore(List<Project> projects) : super(List<Project>.of(projects));

  Future<void> initialize() async {
    await DatabaseHelper.instance.initialize();
    await DatabaseHelper.instance.seedInitialData(
      users: mockUsers,
      projects: initialMockProjects,
      applications: mockApplications,
      messages: mockMessages,
    );
    await refresh();
  }

  Future<void> refresh() async {
    value = await DatabaseHelper.instance.getProjects();
  }

  Future<Project> addProject(Project project) async {
    final id = await DatabaseHelper.instance.insertProject(project);
    await refresh();
    return value.firstWhere((item) => item.id == id);
  }

  Future<void> setSaved(Project project, bool saved) async {
    if (project.id == null) {
      throw ArgumentError('Project must be saved in the database first.');
    }
    await DatabaseHelper.instance.setProjectSaved(project.id!, saved);
    await refresh();
  }
}

List<Project> get mockProjects => projectStore.value;

final mockUsers = <User>[
  const User(
    id: 1,
    name: 'Shruti Gapat',
    email: 'shruti@example.test',
    role: 'student',
  ),
  const User(
    id: 2,
    name: 'Maya Studios',
    email: 'maya@example.test',
    role: 'client',
  ),
  const User(
    id: 3,
    name: 'Orbit Labs',
    email: 'orbit@example.test',
    role: 'client',
  ),
  const User(
    id: 4,
    name: 'GreenBite Cafe',
    email: 'greenbite@example.test',
    role: 'client',
  ),
  const User(
    id: 5,
    name: 'Northstar Events',
    email: 'northstar@example.test',
    role: 'client',
  ),
  const User(
    id: 6,
    name: 'Learnly EdTech',
    email: 'learnly@example.test',
    role: 'client',
  ),
  const User(
    id: 7,
    name: 'StudySpark',
    email: 'studyspark@example.test',
    role: 'client',
  ),
  const User(
    id: 8,
    name: 'Campus Creators',
    email: 'campus@example.test',
    role: 'client',
  ),
];

final mockApplications = <Application>[
  Application(
    project: mockProjects[0],
    status: 'In review',
    appliedOn: 'Sep 12, 2026',
  ),
  Application(
    project: mockProjects[2],
    status: 'Shortlisted',
    appliedOn: 'Sep 08, 2026',
  ),
  Application(
    project: mockProjects[3],
    status: 'Completed',
    appliedOn: 'Aug 26, 2026',
  ),
];

final mockMessages = <Message>[
  const Message(
    client: 'Maya Studios',
    body: 'Thanks for sharing the update!',
    sentAt: '10:42 AM',
  ),
  const Message(
    client: 'GreenBite Cafe',
    body: 'The first draft looks great.',
    sentAt: 'Yesterday',
  ),
  const Message(
    client: 'Learnly EdTech',
    body: 'Could you send the next version?',
    sentAt: 'Sep 20',
  ),
];

final applicationStore = ApplicationStore();

class ApplicationStore extends ValueNotifier<List<Application>> {
  ApplicationStore() : super(List<Application>.of(mockApplications));

  int clientApplicationCount = 0;

  Future<void> initialize() async {
    value = await DatabaseHelper.instance.getApplications();
    clientApplicationCount = await DatabaseHelper.instance
        .countApplicationsForOwner();
  }

  Future<void> add(Application application) async {
    final projectId = application.project.id;
    if (projectId == null) {
      throw ArgumentError('Project must have a database id to apply.');
    }
    await DatabaseHelper.instance.insertApplication(
      application,
      projectId: projectId,
    );
    value = await DatabaseHelper.instance.getApplications();
    clientApplicationCount = await DatabaseHelper.instance
        .countApplicationsForOwner();
    notifyListeners();
  }
}

final messageStore = MessageStore();

class MessageStore extends ValueNotifier<List<Message>> {
  MessageStore() : super(List<Message>.of(mockMessages));

  Future<void> initialize() async {
    value = await DatabaseHelper.instance.getMessages();
  }

  Future<void> add(Message message) async {
    await DatabaseHelper.instance.insertMessage(message);
    value = await DatabaseHelper.instance.getMessages();
  }
}
