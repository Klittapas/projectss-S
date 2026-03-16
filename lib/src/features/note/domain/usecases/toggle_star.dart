import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class ToggleStar {
  ToggleStar(this._repository);

  final NoteRepository _repository;

  Future<Either<Failure, Note>> call(Note note) {
    return _repository.toggleStar(note);
  }
}

