import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../router/app_router.dart';
import '../../domain/entities/note.dart';
import '../state/note_list_notifier.dart';

@RoutePage()
class NoteListPage extends ConsumerWidget {
  const NoteListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noteListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Vision Journal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggle();
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildBody(context, ref, state),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        onPressed: () async {
          final result = await context.pushRoute(NoteFormRoute());
          if (result != null && result is Note) {
            await ref.read(noteListProvider.notifier).addOrUpdateNote(result);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('เพิ่มโน้ตจากรูป'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    NoteListState state,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(child: Text(state.error!));
    }

    if (state.notes.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'ยังไม่มีโน้ต',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'กดปุ่ม “เพิ่มโน้ตจากรูป” เพื่อเริ่มสร้างโน้ตใหม่',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (context, index) {
        final note = state.notes[index];
        return _NoteListItem(
          note: note,
          onToggleStar: () {
            ref.read(noteListProvider.notifier).toggleStar(note);
          },
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: state.notes.length,
    );
  }
}

class _NoteListItem extends StatelessWidget {
  const _NoteListItem({required this.note, required this.onToggleStar});

  final Note note;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'note_${note.id}',
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            context.pushRoute(NoteDetailRoute(note: note));
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: note.isStarred ? 'เลิกติดดาว' : 'ติดดาว',
                      onPressed: onToggleStar,
                      icon: Icon(
                        note.isStarred ? Icons.star : Icons.star_border,
                        color: note.isStarred
                            ? Colors.amber.shade700
                            : Theme.of(context).iconTheme.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  note.aiSummary ?? note.rawText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


