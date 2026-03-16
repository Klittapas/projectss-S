import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/note/domain/entities/note.dart';
import '../features/note/presentation/pages/note_detail_page.dart';
import '../features/note/presentation/pages/note_form_page.dart';
import '../features/note/presentation/pages/note_list_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: NoteListRoute.page, initial: true),
        AutoRoute(page: NoteFormRoute.page),
        AutoRoute(page: NoteDetailRoute.page),
      ];
}

final appRouterProvider = Provider<AppRouter>((ref) => AppRouter());
