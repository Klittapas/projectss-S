import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../repositories/note_repository.dart';

class DeleteNote {
  DeleteNote(this._repository);

  final NoteRepository _repository;

  Future<Either<Failure, void>> call(int id) {
    return _repository.delete(id);
  }
}

