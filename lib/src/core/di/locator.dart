import 'package:get_it/get_it.dart';

import '../../features/note/data/datasources/note_local_data_source.dart';
import '../../features/note/data/datasources/note_remote_ai_data_source.dart';
import '../../features/note/data/repositories/note_repository_impl.dart';
import '../../features/note/domain/repositories/note_repository.dart';
import '../../features/note/domain/usecases/create_or_update_note.dart';
import '../../features/note/domain/usecases/delete_note.dart';
import '../../features/note/domain/usecases/get_all_notes.dart';
import '../../features/note/domain/usecases/toggle_star.dart';
import '../network/dio_client.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // Low level
  locator.registerLazySingleton<DioClient>(() => DioClient());

  // Data sources
  locator.registerLazySingleton<NoteLocalDataSource>(
    () => NoteLocalDataSourceImpl(),
  );
  locator.registerLazySingleton<NoteRemoteAiDataSource>(
    () => NoteRemoteAiDataSourceImpl(locator<DioClient>()),
  );

  // Repository
  locator.registerLazySingleton<NoteRepository>(
    () => NoteRepositoryImpl(
      local: locator<NoteLocalDataSource>(),
      remoteAi: locator<NoteRemoteAiDataSource>(),
    ),
  );

  // Use cases
  locator.registerLazySingleton(() => GetAllNotes(locator<NoteRepository>()));
  locator
      .registerLazySingleton(() => CreateOrUpdateNote(locator<NoteRepository>()));
  locator.registerLazySingleton(() => DeleteNote(locator<NoteRepository>()));
  locator.registerLazySingleton(() => ToggleStar(locator<NoteRepository>()));
}
