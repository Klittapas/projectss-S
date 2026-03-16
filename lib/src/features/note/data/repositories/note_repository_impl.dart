import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_data_source.dart';
import '../datasources/note_remote_ai_data_source.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({
    required this.local,
    required this.remoteAi,
  });

  final NoteLocalDataSource local;
  final NoteRemoteAiDataSource remoteAi;

  @override
  Future<Either<Failure, List<Note>>> getAllNotes() async {
    try {
      final result = await local.getAll();
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Note>> createOrUpdate(Note note) async {
    try {
      final result = await local.upsert(note);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await local.delete(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> summarizeWithAi(String text) async {
    try {
      final summary = await remoteAi.summarizeText(text);
      return Right(summary);
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Note>> toggleStar(Note note) async {
    try {
      final updated = Note(
        id: note.id,
        title: note.title,
        rawText: note.rawText,
        aiSummary: note.aiSummary,
        imagePath: note.imagePath,
        createdAt: note.createdAt,
        isStarred: !note.isStarred,
      );
      final result = await local.upsert(updated);
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}

