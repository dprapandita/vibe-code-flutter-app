import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fleather/fleather.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/services/export_import_service.dart';
import '../data/note_repository.dart';
import 'note_editor_screen.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          PopupMenuButton<String>(
            onSelected: (value) async {
              final service = ref.read(exportImportServiceProvider);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              if (value == 'export') {
                try {
                  final path = await service.exportData();
                  if (path != null) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text('Exported to $path')),
                    );
                  }
                } catch (e) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(content: Text('Export failed: $e')),
                  );
                }
              } else if (value == 'import') {
                try {
                  final count = await service.importData();
                  if (count > 0) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Imported $count items. Please restart the app or refresh.',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(content: Text('Import failed: $e')),
                  );
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'export', child: Text('Export Data')),
              const PopupMenuItem(value: 'import', child: Text('Import Data')),
            ],
          ),
        ],
      ),
      body: ref
          .watch(notesProvider)
          .when(
            data: (notes) {
              if (notes.isEmpty) {
                return Center(
                  child: Text(
                    'No notes yet. Add one!',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  final isChecklist =
                      note.content?.contains('☑') == true ||
                      note.content?.contains('☐') == true;

                  // Priority color indicator
                  Color? priorityAccent;
                  if (note.priority == 1) {
                    priorityAccent = Colors.amber.shade700;
                  } else if (note.priority == 2) {
                    priorityAccent = Colors.red.shade600;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: theme.cardTheme.color ?? cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: priorityAccent != null
                          ? Border(
                              left: BorderSide(color: priorityAccent, width: 3),
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: cs.shadow.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  NoteEditorScreen(note: note),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    isChecklist
                                        ? Icons.checklist
                                        : Icons.sticky_note_2_outlined,
                                    size: 18,
                                    color: cs.primary.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      note.title?.isNotEmpty == true
                                          ? note.title!
                                          : 'Untitled',
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(fontSize: 16),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (note.isFavorite)
                                    Icon(
                                      Icons.push_pin,
                                      size: 16,
                                      color: cs.primary,
                                    )
                                  else
                                    Text(
                                      DateFormat(
                                        'MMM d',
                                      ).format(note.createdAt),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurface.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _getPlainText(note.content),
                                style: theme.textTheme.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              // Category + tags row
                              if (note.category != null ||
                                  (note.tags != null &&
                                      note.tags!.isNotEmpty)) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    if (note.category != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          note.category!,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: cs.onPrimaryContainer,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    if (note.tags != null)
                                      ...note.tags!.map((tag) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.tertiaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            tag,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: cs.onTertiaryContainer,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        );
                                      }),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notes_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const NoteEditorScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

String _getPlainText(String? content) {
  if (content == null || content.trim().isEmpty) return 'No content';
  try {
    final List<dynamic> jsonDelta = jsonDecode(content);
    final document = ParchmentDocument.fromJson(jsonDelta);
    final text = document.toPlainText().trim();
    return text.isEmpty ? 'No content' : text;
  } catch (e) {
    return content.trim().isEmpty ? 'No content' : content;
  }
}
