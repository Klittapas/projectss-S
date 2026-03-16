import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/note.dart';

abstract class NoteLocalDataSource {
  Future<List<Note>> getAll();

  Future<Note> upsert(Note note);

  Future<void> delete(int id);
}

class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  static const _dbName = 'notes.db';
  static const _tableName = 'notes';

  Database? _db;

  Future<Database> get _database async {
    if (_db != null) return _db!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            rawText TEXT NOT NULL,
            aiSummary TEXT,
            imagePath TEXT,
            createdAt TEXT NOT NULL,
            isStarred INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE $_tableName ADD COLUMN isStarred INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    );
    return _db!;
  }

  @override
  Future<List<Note>> getAll() async {
    final db = await _database;
    final result = await db.query(
      _tableName,
      orderBy: 'isStarred DESC, createdAt DESC',
    );
    return result
        .map(
          (e) => Note(
            id: e['id'] as int,
            title: e['title'] as String,
            rawText: e['rawText'] as String,
            aiSummary: e['aiSummary'] as String?,
            imagePath: e['imagePath'] as String?,
            createdAt: DateTime.parse(e['createdAt'] as String),
            isStarred: (e['isStarred'] as int? ?? 0) == 1,
          ),
        )
        .toList();
  }

  @override
  Future<Note> upsert(Note note) async {
    final db = await _database;
    final data = {
      'title': note.title,
      'rawText': note.rawText,
      'aiSummary': note.aiSummary,
      'imagePath': note.imagePath,
      'createdAt': note.createdAt.toIso8601String(),
      'isStarred': note.isStarred ? 1 : 0,
    };

    int id;
    if (note.id == null) {
      id = await db.insert(_tableName, data);
    } else {
      id = note.id!;
      await db.update(
        _tableName,
        data,
        where: 'id = ?',
        whereArgs: [note.id],
      );
    }

    return Note(
      id: id,
      title: note.title,
      rawText: note.rawText,
      aiSummary: note.aiSummary,
      imagePath: note.imagePath,
      createdAt: note.createdAt,
      isStarred: note.isStarred,
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

