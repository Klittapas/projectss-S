import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetAllNotes {
  GetAllNotes(this._repository);

  final NoteRepository _repository;

  Future<Either<Failure, List<Note>>> call() {
    return _repository.getAllNotes();
  }
}

