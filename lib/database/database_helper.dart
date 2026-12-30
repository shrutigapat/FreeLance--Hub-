import 'package:flutter/foundation.dart';
import 'package:sqlite3/common.dart';

import '../models/project.dart';
import 'sqlite_platform.dart' as platform;

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  CommonDatabase? _database;
  Future<CommonDatabase>? _opening;

  Future<void> initialize() async {
    await database;
    _createTables();
    await platform.flushFreelanceHubDatabase();
  }

  Future<Uint8List> exportDatabaseBytes() async {
    await database;
    await platform.flushFreelanceHubDatabase();
    final bytes = await platform.readFreelanceHubDatabaseFile();
    const sqliteHeader = <int>[
      83,
      81,
      76,
      105,
      116,
      101,
      32,
      102,
      111,
      114,
      109,
      97,
      116,
      32,
      51,
      0,
    ];
    if (bytes.length < sqliteHeader.length) {
      throw const FormatException('The exported SQLite file is incomplete.');
    }
    for (var index = 0; index < sqliteHeader.length; index++) {
      if (bytes[index] != sqliteHeader[index]) {
        throw const FormatException(
          'The exported file does not have a valid SQLite database header.',
        );
      }
    }
    return bytes;
  }

  Future<CommonDatabase> get database {
    if (_database != null) return Future.value(_database!);
    return _opening ??= _open();
  }

  Future<CommonDatabase> _open() async {
    try {
      final opened = await platform.openFreelanceHubDatabase();
      _database = opened;
      return opened;
    } catch (error, stackTrace) {
      _opening = null;
      debugPrint('SQLite database open failed: $error');
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  void _createTables() {
    final db = _database!;
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        role TEXT NOT NULL
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        client TEXT NOT NULL,
        category TEXT NOT NULL,
        budget TEXT NOT NULL,
        description TEXT NOT NULL,
        tags TEXT NOT NULL,
        posted TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Open',
        owner_id INTEGER NOT NULL REFERENCES users(id)
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS applications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        user_id INTEGER NOT NULL REFERENCES users(id),
        status TEXT NOT NULL,
        applied_on TEXT NOT NULL,
        cover_letter TEXT NOT NULL DEFAULT '',
        proposed_budget TEXT NOT NULL DEFAULT ''
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS saved_projects (
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        saved_at TEXT NOT NULL,
        PRIMARY KEY (user_id, project_id)
      )
    ''');
    db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        client TEXT NOT NULL,
        body TEXT NOT NULL,
        sent_at TEXT NOT NULL,
        is_outgoing INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> seedInitialData({
    required List<User> users,
    required List<Project> projects,
    required List<Application> applications,
    required List<Message> messages,
  }) async {
    final db = await database;
    db.execute('BEGIN');
    try {
      for (final user in users) {
        db.execute(
          'INSERT OR IGNORE INTO users (id, name, email, role) VALUES (?, ?, ?, ?)',
          [user.id, user.name, user.email, user.role],
        );
      }

      final projectCount =
          db.select('SELECT COUNT(*) AS count FROM projects').first['count']
              as int;
      if (projectCount == 0) {
        for (final project in projects) {
          _insertProject(db, project, ownerId: project.ownerId);
        }
        for (final application in applications) {
          final row = db.select(
            'SELECT id FROM projects WHERE title = ? LIMIT 1',
            [application.project.title],
          );
          if (row.isNotEmpty) {
            _insertApplication(db, application, row.first['id'] as int);
          }
        }
        for (final project in projects.take(2)) {
          final row = db.select(
            'SELECT id FROM projects WHERE title = ? LIMIT 1',
            [project.title],
          );
          if (row.isNotEmpty) {
            db.execute(
              'INSERT OR IGNORE INTO saved_projects (user_id, project_id, saved_at) VALUES (1, ?, ?)',
              [row.first['id'], DateTime.now().toIso8601String()],
            );
          }
        }
        for (final message in messages) {
          _insertMessage(db, message);
        }
      }
      db.execute('COMMIT');
      await platform.flushFreelanceHubDatabase();
    } catch (error, stackTrace) {
      db.execute('ROLLBACK');
      debugPrint('SQLite initial data seeding failed: $error');
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<List<Project>> getProjects({int userId = 1}) async {
    final db = await database;
    return db
        .select(
          '''
          SELECT p.*,
            EXISTS (
              SELECT 1 FROM saved_projects s
              WHERE s.project_id = p.id AND s.user_id = ?
            ) AS is_saved
          FROM projects p
          ORDER BY p.id DESC
          ''',
          [userId],
        )
        .map((row) => Project.fromMap(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<Project?> getProjectById(int id, {int userId = 1}) async {
    final db = await database;
    final rows = db.select(
      '''
      SELECT p.*,
        EXISTS (
          SELECT 1 FROM saved_projects s
          WHERE s.project_id = p.id AND s.user_id = ?
        ) AS is_saved
      FROM projects p WHERE p.id = ?
      ''',
      [userId, id],
    );
    return rows.isEmpty
        ? null
        : Project.fromMap(Map<String, Object?>.from(rows.first));
  }

  Future<int> insertProject(Project project, {int ownerId = 1}) async {
    final db = await database;
    _insertProject(db, project, ownerId: ownerId);
    final id = db.lastInsertRowId;
    await platform.flushFreelanceHubDatabase();
    return id;
  }

  void _insertProject(CommonDatabase db, Project project, {int ownerId = 1}) {
    final values = project.toMap(ownerId: ownerId)..remove('id');
    db.execute(
      '''
      INSERT INTO projects
        (title, client, category, budget, description, tags, posted, status, owner_id)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        values['title'],
        values['client'],
        values['category'],
        values['budget'],
        values['description'],
        values['tags'],
        values['posted'],
        values['status'],
        ownerId,
      ],
    );
  }

  Future<void> updateProject(Project project) async {
    if (project.id == null) {
      throw ArgumentError('Cannot update a project without a database id.');
    }
    final db = await database;
    final values = project.toMap();
    db.execute(
      '''
      UPDATE projects
      SET title = ?, client = ?, category = ?, budget = ?, description = ?,
          tags = ?, posted = ?, status = ?
      WHERE id = ?
      ''',
      [
        values['title'],
        values['client'],
        values['category'],
        values['budget'],
        values['description'],
        values['tags'],
        values['posted'],
        values['status'],
        project.id,
      ],
    );
    await platform.flushFreelanceHubDatabase();
  }

  Future<void> deleteProject(int id) async {
    final db = await database;
    db.execute('DELETE FROM projects WHERE id = ?', [id]);
    await platform.flushFreelanceHubDatabase();
  }

  Future<void> setProjectSaved(
    int projectId,
    bool saved, {
    int userId = 1,
  }) async {
    final db = await database;
    if (saved) {
      db.execute(
        'INSERT OR IGNORE INTO saved_projects (user_id, project_id, saved_at) VALUES (?, ?, ?)',
        [userId, projectId, DateTime.now().toIso8601String()],
      );
    } else {
      db.execute(
        'DELETE FROM saved_projects WHERE user_id = ? AND project_id = ?',
        [userId, projectId],
      );
    }
    await platform.flushFreelanceHubDatabase();
  }

  Future<int> insertApplication(
    Application application, {
    required int projectId,
    int userId = 1,
  }) async {
    final db = await database;
    _insertApplication(db, application, projectId, userId: userId);
    final id = db.lastInsertRowId;
    await platform.flushFreelanceHubDatabase();
    return id;
  }

  void _insertApplication(
    CommonDatabase db,
    Application application,
    int projectId, {
    int userId = 1,
  }) {
    db.execute(
      '''
      INSERT INTO applications
        (project_id, user_id, status, applied_on, cover_letter, proposed_budget)
      VALUES (?, ?, ?, ?, ?, ?)
      ''',
      [
        projectId,
        userId,
        application.status,
        application.appliedOn,
        application.coverLetter,
        application.proposedBudget,
      ],
    );
  }

  Future<List<Application>> getApplications({int userId = 1}) async {
    final db = await database;
    return db
        .select(
          '''
          SELECT a.id AS application_id, a.status AS application_status,
            a.applied_on, a.cover_letter, a.proposed_budget,
            p.id AS project_id, p.title, p.client, p.category, p.budget,
            p.description, p.tags, p.posted, p.status AS project_status
          FROM applications a
          INNER JOIN projects p ON p.id = a.project_id
          WHERE a.user_id = ?
          ORDER BY a.id DESC
          ''',
          [userId],
        )
        .map((row) {
          final project = Project.fromMap({
            'id': row['project_id'],
            'title': row['title'],
            'client': row['client'],
            'category': row['category'],
            'budget': row['budget'],
            'description': row['description'],
            'tags': row['tags'],
            'posted': row['posted'],
            'status': row['project_status'],
          });
          return Application.fromMap(
            Map<String, Object?>.from(row),
            project: project,
          );
        })
        .toList();
  }

  Future<int> countApplicationsForOwner({int ownerId = 1}) async {
    final db = await database;
    return db
            .select(
              '''
              SELECT COUNT(*) AS count
              FROM applications a
              INNER JOIN projects p ON p.id = a.project_id
              WHERE p.owner_id = ?
              ''',
              [ownerId],
            )
            .first['count']
        as int;
  }

  Future<void> updateApplication(Application application) async {
    if (application.id == null || application.project.id == null) {
      throw ArgumentError('Application and project database ids are required.');
    }
    final db = await database;
    db.execute(
      '''
      UPDATE applications
      SET project_id = ?, status = ?, applied_on = ?, cover_letter = ?, proposed_budget = ?
      WHERE id = ?
      ''',
      [
        application.project.id,
        application.status,
        application.appliedOn,
        application.coverLetter,
        application.proposedBudget,
        application.id,
      ],
    );
    await platform.flushFreelanceHubDatabase();
  }

  Future<void> deleteApplication(int id) async {
    final db = await database;
    db.execute('DELETE FROM applications WHERE id = ?', [id]);
    await platform.flushFreelanceHubDatabase();
  }

  Future<List<Message>> getMessages({int userId = 1}) async {
    final db = await database;
    return db
        .select('SELECT * FROM messages WHERE user_id = ? ORDER BY id DESC', [
          userId,
        ])
        .map((row) => Message.fromMap(Map<String, Object?>.from(row)))
        .toList();
  }

  void _insertMessage(CommonDatabase db, Message message, {int userId = 1}) {
    final values = message.toMap(userId: userId);
    db.execute(
      '''
      INSERT INTO messages (user_id, client, body, sent_at, is_outgoing)
      VALUES (?, ?, ?, ?, ?)
      ''',
      [
        userId,
        values['client'],
        values['body'],
        values['sent_at'],
        values['is_outgoing'],
      ],
    );
  }

  Future<int> insertMessage(Message message, {int userId = 1}) async {
    final db = await database;
    final values = message.toMap(userId: userId);
    db.execute(
      '''
      INSERT INTO messages (user_id, client, body, sent_at, is_outgoing)
      VALUES (?, ?, ?, ?, ?)
      ''',
      [
        userId,
        values['client'],
        values['body'],
        values['sent_at'],
        values['is_outgoing'],
      ],
    );
    final id = db.lastInsertRowId;
    await platform.flushFreelanceHubDatabase();
    return id;
  }

  Future<void> updateMessage(Message message) async {
    if (message.id == null) {
      throw ArgumentError('Cannot update a message without a database id.');
    }
    final db = await database;
    final values = message.toMap();
    db.execute(
      'UPDATE messages SET client = ?, body = ?, sent_at = ?, is_outgoing = ? WHERE id = ?',
      [
        values['client'],
        values['body'],
        values['sent_at'],
        values['is_outgoing'],
        message.id,
      ],
    );
    await platform.flushFreelanceHubDatabase();
  }

  Future<void> deleteMessage(int id) async {
    final db = await database;
    db.execute('DELETE FROM messages WHERE id = ?', [id]);
    await platform.flushFreelanceHubDatabase();
  }

  Future<User?> getUser(int id) async {
    final db = await database;
    final rows = db.select('SELECT * FROM users WHERE id = ?', [id]);
    return rows.isEmpty
        ? null
        : User.fromMap(Map<String, Object?>.from(rows.first));
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    db.execute('INSERT INTO users (name, email, role) VALUES (?, ?, ?)', [
      user.name,
      user.email,
      user.role,
    ]);
    final id = db.lastInsertRowId;
    await platform.flushFreelanceHubDatabase();
    return id;
  }

  Future<void> updateUser(User user) async {
    if (user.id == null) {
      throw ArgumentError('Cannot update a user without a database id.');
    }
    final db = await database;
    db.execute('UPDATE users SET name = ?, email = ?, role = ? WHERE id = ?', [
      user.name,
      user.email,
      user.role,
      user.id,
    ]);
    await platform.flushFreelanceHubDatabase();
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    db.execute('DELETE FROM users WHERE id = ?', [id]);
    await platform.flushFreelanceHubDatabase();
  }
}
