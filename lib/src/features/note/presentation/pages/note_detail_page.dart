import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/locator.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';

@RoutePage()
class NoteDetailPage extends ConsumerWidget {
  const NoteDetailPage({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายละเอียดโน้ต'),
        actions: [
          IconButton(
            tooltip: note.isStarred ? 'เลิกติดดาว' : 'ติดดาว',
            onPressed: () async {
              final repository = locator<NoteRepository>();
              await repository.toggleStar(note);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: Icon(
              note.isStarred ? Icons.star : Icons.star_border,
              color: note.isStarred ? Colors.amber.shade700 : null,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'note_${note.id}',
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    note.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (note.imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    note.imagePath!,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'ข้อความจากรูป:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(note.rawText),
              const SizedBox(height: 16),
              if (note.aiSummary != null) ...[
                Text(
                  'สรุปด้วย AI:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(note.aiSummary!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}


