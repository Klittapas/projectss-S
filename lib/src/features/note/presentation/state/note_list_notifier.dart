import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/locator.dart';
import '../../domain/entities/note.dart';
import '../../domain/usecases/create_or_update_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_all_notes.dart';
import '../../domain/usecases/toggle_star.dart';

class NoteListState {
  const NoteListState({
    this.notes = const [],
    this.isLoading = false,
    this.error,
  });

  final List<Note> notes;
  final bool isLoading;
  final String? error;

  NoteListState copyWith({
    List<Note>? notes,
    bool? isLoading,
    String? error,
  }) {
    return NoteListState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class NoteListNotifier extends StateNotifier<NoteListState> {
  NoteListNotifier()
      : _getAllNotes = locator<GetAllNotes>(),
        _createOrUpdateNote = locator<CreateOrUpdateNote>(),
        _toggleStar = locator<ToggleStar>(),
        _deleteNote = locator<DeleteNote>(),
        super(const NoteListState());

  final GetAllNotes _getAllNotes;
  final CreateOrUpdateNote _createOrUpdateNote;
  final ToggleStar _toggleStar;
  final DeleteNote _deleteNote;

  Future<void> addOrUpdateNote(Note note) async {
    final result = await _createOrUpdateNote(note);
    result.fold(
      (l) => state = state.copyWith(error: l.message),
      (_) => load(),
    );
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _getAllNotes();
    result.fold(
      (l) => state = state.copyWith(isLoading: false, error: l.message),
      (r) => state = state.copyWith(isLoading: false, notes: r),
    );
  }

  Future<void> toggleStar(Note note) async {
    final result = await _toggleStar(note);
    result.fold(
      (l) => state = state.copyWith(error: l.message),
      (_) => load(),
    );
  }

  Future<void> delete(int id) async {
    final result = await _deleteNote(id);
    result.fold(
      (l) => state = state.copyWith(error: l.message),
      (_) => load(),
    );
  }
}

final noteListProvider =
    StateNotifierProvider<NoteListNotifier, NoteListState>((ref) {
  final notifier = NoteListNotifier();
  notifier.load();
  return notifier;
});

