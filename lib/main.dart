import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/database_factory_init.dart';
import 'src/core/di/locator.dart';
import 'src/core/theme/app_theme.dart';
import 'src/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDatabaseFactoryIfNeeded();
  await dotenv.load(fileName: '.env');
  await setupLocator();

  runApp(const ProviderScope(child: SmartVisionJournalApp()));
}

class SmartVisionJournalApp extends ConsumerWidget {
  const SmartVisionJournalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appRouter = ref.read(appRouterProvider);

    return MaterialApp.router(
      title: 'Smart Vision Journal',
      themeMode: ref.watch(themeModeProvider),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: appRouter.config(),
    );
  }
}
