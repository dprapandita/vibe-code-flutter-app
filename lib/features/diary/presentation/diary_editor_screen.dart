import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fleather/fleather.dart';
import '../../../../core/database/diary_model.dart';
import '../data/diary_repository.dart';

class DiaryEditorScreen extends ConsumerStatefulWidget {
  final Diary? diary;

  const DiaryEditorScreen({super.key, this.diary});

  @override
  ConsumerState<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends ConsumerState<DiaryEditorScreen> {
  late TextEditingController _titleController;
  late FleatherController _contentController;
  final FocusNode _editorFocusNode = FocusNode();

  String _selectedMood = '✨';
  bool _isLocked = false;
  bool _isFavorite = false;
  List<String> _tags = [];

  bool _isSaving = false;
  final List<String> _availableMoods = ['✨', '🌤️', '🌧️', '⛈️', '🔥', '🌸'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.diary?.title ?? '');

    // Parse legacy content (plain text) or new JSON (Delta)
    ParchmentDocument document;
    final content = widget.diary?.content ?? '';

    if (content.isEmpty) {
      document = ParchmentDocument();
    } else {
      try {
        final List<dynamic> jsonDelta = jsonDecode(content);
        document = ParchmentDocument.fromJson(jsonDelta);
      } catch (e) {
        // Fallback for legacy plain text/markdown
        final delta = Delta()..insert('$content\n');
        document = ParchmentDocument.fromDelta(delta);
      }
    }

    // Pass the document to FleatherController
    _contentController = FleatherController(document: document);

    if (widget.diary != null) {
      _selectedMood = widget.diary!.mood ?? '✨';
      _isLocked = widget.diary!.isLocked;
      _isFavorite = widget.diary!.isFavorite;
      _tags = List.from(widget.diary!.tags ?? []);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _editorFocusNode.dispose();
    super.dispose();
  }

  /// Auto-save silently
  Future<bool> _autoSave() async {
    if (_isSaving) return false;
    _isSaving = true;

    final title = _titleController.text.trim();
    final document = _contentController.document;

    // Check if both are functionally empty
    final isContentEmpty =
        document.length <= 1 && document.toPlainText().trim().isEmpty;
    if (title.isEmpty && isContentEmpty) {
      _isSaving = false;
      return false;
    }

    final content = jsonEncode(document.toDelta().toJson());

    final repo = ref.read(diaryRepositoryProvider);
    final now = DateTime.now();

    final newDiary = Diary()
      ..title = title
      ..content = content
      ..mood = _selectedMood
      ..isLocked = _isLocked
      ..isFavorite = _isFavorite
      ..tags = _tags
      ..createdAt = widget.diary?.createdAt ?? now
      ..updatedAt = now;

    if (widget.diary != null) {
      newDiary.id = widget.diary!.id;
    }

    await repo.saveDiary(newDiary);
    _isSaving = false;
    return true;
  }

  Future<void> _deleteDiary() async {
    if (widget.diary == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Diary?'),
        content: const Text('Diary yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repo = ref.read(diaryRepositoryProvider);
    await repo.deleteDiary(widget.diary!.id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _autoSave();
        if (mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              await _autoSave();
              if (mounted) Navigator.pop(context);
            },
          ),
          actions: [
            IconButton(
              icon: Icon(_isLocked ? Icons.lock : Icons.lock_open),
              tooltip: _isLocked ? 'Terkunci' : 'Tidak terkunci',
              onPressed: () => setState(() => _isLocked = !_isLocked),
            ),
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red.shade400 : null,
              ),
              tooltip: 'Favorit',
              onPressed: () => setState(() => _isFavorite = !_isFavorite),
            ),
            if (widget.diary != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus',
                onPressed: _deleteDiary,
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Mood Selector
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _availableMoods.length,
                  itemBuilder: (context, index) {
                    final mood = _availableMoods[index];
                    final isSelected = mood == _selectedMood;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMood = mood),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? cs.primaryContainer
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: cs.primary, width: 2)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            mood,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Judul...',
                  hintStyle: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.25),
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                  border: InputBorder.none,
                ),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                maxLines: null,
              ),
              const Divider(),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: FleatherEditor(
                  controller: _contentController,
                  focusNode: _editorFocusNode,
                  padding: const EdgeInsets.only(bottom: 24),
                  minHeight: 300,
                  expands: false, // Don't expand in SingleChildScrollView
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1),
              FleatherToolbar.basic(controller: _contentController),
            ],
          ),
        ),
      ),
    );
  }
}
