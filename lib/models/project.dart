import 'dart:convert';

class Project {
  const Project({
    this.id,
    required this.title,
    required this.client,
    required this.category,
    required this.budget,
    required this.description,
    required this.tags,
    required this.posted,
    this.status = 'Open',
    this.ownerId = 1,
    this.isSaved = false,
  });

  final int? id;
  final String title;
  final String client;
  final String category;
  final String budget;
  final String description;
  final List<String> tags;
  final String posted;
  final String status;
  final int ownerId;
  final bool isSaved;

  Map<String, Object?> toMap({int? ownerId}) => {
    if (id != null) 'id': id,
    'title': title,
    'client': client,
    'category': category,
    'budget': budget,
    'description': description,
    'tags': jsonEncode(tags),
    'posted': posted,
    'status': status,
    'owner_id': ownerId ?? this.ownerId,
  };

  factory Project.fromMap(Map<String, Object?> map) {
    final rawTags = map['tags'];
    final tags = rawTags is String
        ? (jsonDecode(rawTags) as List<dynamic>).cast<String>()
        : <String>[];

    return Project(
      id: (map['id'] as num?)?.toInt(),
      title: map['title'] as String,
      client: map['client'] as String,
      category: map['category'] as String,
      budget: map['budget'] as String,
      description: map['description'] as String,
      tags: tags,
      posted: map['posted'] as String,
      status: map['status'] as String? ?? 'Open',
      ownerId: (map['owner_id'] as num?)?.toInt() ?? 1,
      isSaved: (map['is_saved'] as num?)?.toInt() == 1,
    );
  }
}

class Application {
  const Application({
    this.id,
    required this.project,
    required this.status,
    required this.appliedOn,
    this.coverLetter = '',
    this.proposedBudget = '',
  });

  final int? id;
  final Project project;
  final String status;
  final String appliedOn;
  final String coverLetter;
  final String proposedBudget;

  Map<String, Object?> toMap({required int projectId, int userId = 1}) => {
    if (id != null) 'id': id,
    'project_id': projectId,
    'user_id': userId,
    'status': status,
    'applied_on': appliedOn,
    'cover_letter': coverLetter,
    'proposed_budget': proposedBudget,
  };

  factory Application.fromMap(
    Map<String, Object?> map, {
    required Project project,
  }) => Application(
    id: (map['application_id'] as num?)?.toInt(),
    project: project,
    status: map['application_status'] as String,
    appliedOn: map['applied_on'] as String,
    coverLetter: map['cover_letter'] as String? ?? '',
    proposedBudget: map['proposed_budget'] as String? ?? '',
  );
}

class User {
  const User({
    this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final int? id;
  final String name;
  final String email;
  final String role;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    'role': role,
  };

  factory User.fromMap(Map<String, Object?> map) => User(
    id: (map['id'] as num?)?.toInt(),
    name: map['name'] as String,
    email: map['email'] as String,
    role: map['role'] as String,
  );
}

class Message {
  const Message({
    this.id,
    required this.client,
    required this.body,
    required this.sentAt,
    this.isOutgoing = false,
  });

  final int? id;
  final String client;
  final String body;
  final String sentAt;
  final bool isOutgoing;

  Map<String, Object?> toMap({int userId = 1}) => {
    if (id != null) 'id': id,
    'user_id': userId,
    'client': client,
    'body': body,
    'sent_at': sentAt,
    'is_outgoing': isOutgoing ? 1 : 0,
  };

  factory Message.fromMap(Map<String, Object?> map) => Message(
    id: (map['id'] as num?)?.toInt(),
    client: map['client'] as String,
    body: map['body'] as String,
    sentAt: map['sent_at'] as String,
    isOutgoing: (map['is_outgoing'] as num?)?.toInt() == 1,
  );
}
