import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/note.dart';

abstract class NoteRepository {
  Future<Either<Failure, List<Note>>> getAllNotes();

  Future<Either<Failure, Note>> createOrUpdate(Note note);

  Future<Either<Failure, void>> delete(int id);

  Future<Either<Failure, String>> summarizeWithAi(String text);

  Future<Either<Failure, Note>> toggleStar(Note note);
}

