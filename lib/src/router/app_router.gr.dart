// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [NoteDetailPage]
class NoteDetailRoute extends PageRouteInfo<NoteDetailRouteArgs> {
  NoteDetailRoute({Key? key, required Note note, List<PageRouteInfo>? children})
    : super(
        NoteDetailRoute.name,
        args: NoteDetailRouteArgs(key: key, note: note),
        initialChildren: children,
      );

  static const String name = 'NoteDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NoteDetailRouteArgs>();
      return NoteDetailPage(key: args.key, note: args.note);
    },
  );
}

class NoteDetailRouteArgs {
  const NoteDetailRouteArgs({this.key, required this.note});

  final Key? key;

  final Note note;

  @override
  String toString() {
    return 'NoteDetailRouteArgs{key: $key, note: $note}';
  }
}

/// generated route for
/// [NoteFormPage]
class NoteFormRoute extends PageRouteInfo<NoteFormRouteArgs> {
  NoteFormRoute({Key? key, Note? initialNote, List<PageRouteInfo>? children})
    : super(
        NoteFormRoute.name,
        args: NoteFormRouteArgs(key: key, initialNote: initialNote),
        initialChildren: children,
      );

  static const String name = 'NoteFormRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NoteFormRouteArgs>(
        orElse: () => const NoteFormRouteArgs(),
      );
      return NoteFormPage(key: args.key, initialNote: args.initialNote);
    },
  );
}

class NoteFormRouteArgs {
  const NoteFormRouteArgs({this.key, this.initialNote});

  final Key? key;

  final Note? initialNote;

  @override
  String toString() {
    return 'NoteFormRouteArgs{key: $key, initialNote: $initialNote}';
  }
}

/// generated route for
/// [NoteListPage]
class NoteListRoute extends PageRouteInfo<void> {
  const NoteListRoute({List<PageRouteInfo>? children})
    : super(NoteListRoute.name, initialChildren: children);

  static const String name = 'NoteListRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NoteListPage();
    },
  );
}
