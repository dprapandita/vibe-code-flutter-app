import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme_picker_sheet.dart';
import '../../../core/services/export_import_service.dart';
import '../data/diary_repository.dart';
import 'diary_editor_screen.dart';
import 'package:talker_flutter/talker_flutter.dart';
import '../../../core/services/logger_service.dart';

class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Diary'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => ThemePickerSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.bug_report_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => TalkerScreen(talker: talker),
              ),
            ),
          ),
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
          .watch(diariesProvider)
          .when(
            data: (diaries) {
              if (diaries.isEmpty) {
                return Center(
                  child: Text(
                    'No diaries yet. Start writing!',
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
                itemCount: diaries.length,
                itemBuilder: (context, index) {
                  final diary = diaries[index];
                  final isLocked = diary.isLocked;

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DiaryEditorScreen(diary: diary),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Elegant date column
                          SizedBox(
                            width: 50,
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('MMM').format(diary.createdAt),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  DateFormat('d').format(diary.createdAt),
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Floating card
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    theme.cardTheme.color ??
                                    cs.surfaceContainer,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: cs.shadow.withValues(alpha: 0.06),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          diary.title?.isNotEmpty == true
                                              ? diary.title!
                                              : 'Untitled',
                                          style: theme.textTheme.titleLarge,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (isLocked)
                                        Icon(
                                          Icons.lock_outline,
                                          size: 18,
                                          color: cs.onSurface.withValues(
                                            alpha: 0.3,
                                          ),
                                        )
                                      else if (diary.mood != null)
                                        Text(
                                          diary.mood!,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    isLocked
                                        ? 'This entry is locked. Tap to authenticate.'
                                        : (diary.content?.isNotEmpty == true
                                              ? diary.content!
                                              : 'No content'),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontStyle: isLocked
                                          ? FontStyle.italic
                                          : FontStyle.normal,
                                      color: isLocked
                                          ? cs.onSurface.withValues(alpha: 0.4)
                                          : null,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (diary.tags != null &&
                                      diary.tags!.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      children: diary.tags!.map((tag) {
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cs.secondaryContainer,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            tag,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: cs.onSecondaryContainer,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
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
        heroTag: 'diary_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const DiaryEditorScreen()),
          );
        },
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}
