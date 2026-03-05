import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fleather/fleather.dart';
import '../../../../core/database/note_model.dart';
import '../../../../core/database/user_category_model.dart';
import '../data/note_repository.dart';
import '../data/user_category_repository.dart';
import '../../../../core/services/notification_service.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleController;
  late FleatherController _contentController;
  final FocusNode _editorFocusNode = FocusNode();
  late TextEditingController _linkController;

  bool _isFavorite = false;
  bool _isReminder = false;
  String? _selectedCategory;
  int _priority = 0; // 0=Biasa, 1=Penting, 2=Urgent
  DateTime? _reminder;

  bool _isSaving = false;

  static const List<String> _defaultCategories = [
    'Kuliah',
    'Pribadi',
    'Tugas',
    'Ide',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _linkController = TextEditingController(text: widget.note?.link ?? '');

    // Parse legacy content (plain text) or new JSON (Delta)
    ParchmentDocument document;
    final content = widget.note?.content ?? '';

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

    if (widget.note != null) {
      _isFavorite = widget.note!.isFavorite;
      _selectedCategory = widget.note!.category;
      _priority = widget.note!.priority;
      _reminder = widget.note!.reminder;
      _isReminder = _reminder != null || _priority > 0;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _editorFocusNode.dispose();
    _linkController.dispose();
    super.dispose();
  }

  /// Auto-save silently (returns true if saved, false if empty)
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

    final repo = ref.read(noteRepositoryProvider);
    final now = DateTime.now();

    final newNote = Note()
      ..title = title
      ..content = content
      ..isFavorite = _isFavorite
      ..category = _selectedCategory
      ..priority = _priority
      ..reminder = _reminder
      ..link = _linkController.text.trim().isEmpty
          ? null
          : _linkController.text.trim()
      ..tags = widget.note?.tags ?? []
      ..createdAt = widget.note?.createdAt ?? now
      ..updatedAt = now;

    if (widget.note != null) {
      newNote.id = widget.note!.id;
    }

    final savedId = await repo.saveNote(newNote);
    newNote.id = savedId;

    if (newNote.reminder != null && newNote.reminder!.isAfter(DateTime.now())) {
      await NotificationService().scheduleReminderNotification(newNote);
    } else {
      await NotificationService().cancelNotification(newNote.id);
    }

    _isSaving = false;
    return true;
  }

  Future<void> _deleteNote() async {
    if (widget.note == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: const Text('Catatan yang dihapus tidak bisa dikembalikan.'),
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

    final repo = ref.read(noteRepositoryProvider);
    await repo.deleteNote(widget.note!.id);
    await NotificationService().cancelNotification(widget.note!.id);
    if (!context.mounted) return;
    Navigator.pop(context);
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _reminder ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: _reminder != null
          ? TimeOfDay.fromDateTime(_reminder!)
          : TimeOfDay.now(),
    );
    if (time == null || !context.mounted) return;

    setState(() {
      _reminder = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _showAddCategoryDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return AlertDialog(
          title: const Text('Kategori Baru'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Nama kategori...',
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) Navigator.pop(ctx, name);
              },
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      final repo = ref.read(userCategoryRepositoryProvider);
      final cat = UserCategory()..name = result;
      await repo.saveCategory(cat);
      if (context.mounted) {
        setState(() => _selectedCategory = result);
      }
    }
  }

  Future<void> _showDeleteCategoryDialog(String categoryName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          'Hapus kategori "$categoryName"? Catatan dengan kategori ini tidak akan terhapus.',
        ),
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

    final repo = ref.read(userCategoryRepositoryProvider);
    final allCats = await repo.getAllCategories();
    final target = allCats.where((c) => c.name == categoryName).firstOrNull;
    if (target != null) {
      await repo.deleteCategory(target.id);
    }
    if (context.mounted && _selectedCategory == categoryName) {
      setState(() => _selectedCategory = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final customCategoriesAsync = ref.watch(userCategoriesProvider);
    final customCategories = customCategoriesAsync.when(
      data: (data) => data,
      loading: () => <UserCategory>[],
      error: (_, _) => <UserCategory>[],
    );
    final customNames = customCategories.map((c) => c.name).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _autoSave();
        if (context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              await _autoSave();
              if (context.mounted) Navigator.pop(context);
            },
          ),
          actions: [
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.push_pin : Icons.push_pin_outlined,
                color: _isFavorite ? cs.primary : null,
              ),
              tooltip: 'Pin catatan',
              onPressed: () => setState(() => _isFavorite = !_isFavorite),
            ),
            if (widget.note != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus',
                onPressed: _deleteNote,
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── CATEGORY CHIPS ───
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ..._defaultCategories.map(
                        (cat) => _buildCategoryChip(cat, cs, isCustom: false),
                      ),
                      ...customNames.map(
                        (cat) => _buildCategoryChip(cat, cs, isCustom: true),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: ActionChip(
                          avatar: Icon(Icons.add, size: 16, color: cs.primary),
                          label: Text(
                            'Tambah',
                            style: TextStyle(color: cs.primary, fontSize: 12),
                          ),
                          side: BorderSide(
                            color: cs.primary.withValues(alpha: 0.4),
                          ),
                          backgroundColor: Colors.transparent,
                          onPressed: _showAddCategoryDialog,
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ─── REMINDER TOGGLE ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isReminder = !_isReminder;
                      if (!_isReminder) {
                        _priority = 0;
                        _reminder = null;
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _isReminder,
                          onChanged: (val) {
                            setState(() {
                              _isReminder = val ?? false;
                              if (!_isReminder) {
                                _priority = 0;
                                _reminder = null;
                              }
                            });
                          },
                          activeColor: Colors.orange.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '🔔 Jadikan Pengingat',
                        style: TextStyle(
                          color: _isReminder
                              ? Colors.orange.shade700
                              : cs.onSurface.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── PRIORITY + REMINDER (shown when toggle ON) ───
              if (_isReminder) ...[
                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📌 Prioritas',
                        style: TextStyle(
                          color: cs.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildPriorityChip(0, '○  Biasa', cs),
                          const SizedBox(width: 8),
                          _buildPriorityChip(1, '◉  Penting', cs),
                          const SizedBox(width: 8),
                          _buildPriorityChip(2, '‼  Urgent', cs),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⏰ Waktu Pengingat',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickReminder,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withValues(
                              alpha: 0.3,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.alarm_outlined,
                                size: 18,
                                color: cs.onSurface.withValues(alpha: 0.4),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _reminder != null
                                      ? _formatReminder(_reminder!)
                                      : 'Pilih tanggal & jam...',
                                  style: TextStyle(
                                    color: _reminder != null
                                        ? cs.onSurface
                                        : cs.onSurface.withValues(alpha: 0.4),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (_reminder != null)
                                GestureDetector(
                                  onTap: () => setState(() => _reminder = null),
                                  child: Icon(
                                    Icons.close,
                                    size: 18,
                                    color: cs.onSurface.withValues(alpha: 0.4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // ─── LINK ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔗 Link',
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(
                          alpha: 0.3,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _linkController,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.link,
                            size: 18,
                            color: cs.onSurface.withValues(alpha: 0.4),
                          ),
                          hintText: 'Paste link meeting / URL...',
                          hintStyle: TextStyle(
                            color: cs.onSurface.withValues(alpha: 0.4),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                        ),
                        style: TextStyle(fontSize: 14, color: cs.onSurface),
                        keyboardType: TextInputType.url,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ─── TITLE ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Judul catatan...',
                    hintStyle: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.25),
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  maxLines: null,
                ),
              ),

              // ─── CONTENT ───
              ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height * 0.4,
                ),
                child: FleatherEditor(
                  controller: _contentController,
                  focusNode: _editorFocusNode,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  minHeight: 300,
                  expands: false,
                ),
              ),

              const SizedBox(height: 40),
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

  Widget _buildCategoryChip(
    String label,
    ColorScheme cs, {
    required bool isCustom,
  }) {
    final isSelected = _selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onLongPress: isCustom ? () => _showDeleteCategoryDialog(label) : null,
        child: ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? cs.onPrimary
                  : cs.onSurface.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedCategory = selected ? label : null;
            });
          },
          selectedColor: cs.primary,
          backgroundColor: Colors.transparent,
          side: BorderSide(
            color: isSelected
                ? cs.primary
                : cs.onSurface.withValues(alpha: 0.2),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(int value, String label, ColorScheme cs) {
    final isSelected = _priority == value;

    Color chipColor;
    Color textColor;
    Color borderColor;

    switch (value) {
      case 1: // Penting
        chipColor = isSelected ? Colors.amber.shade800 : Colors.transparent;
        textColor = isSelected ? Colors.white : Colors.amber.shade700;
        borderColor = Colors.amber.shade700;
        break;
      case 2: // Urgent
        chipColor = isSelected ? Colors.red.shade700 : Colors.transparent;
        textColor = isSelected ? Colors.white : Colors.red.shade600;
        borderColor = Colors.red.shade600;
        break;
      default: // Biasa
        chipColor = isSelected
            ? cs.surfaceContainerHighest
            : Colors.transparent;
        textColor = cs.onSurface.withValues(alpha: isSelected ? 0.9 : 0.5);
        borderColor = cs.onSurface.withValues(alpha: 0.2);
    }

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => setState(() => _priority = value),
      selectedColor: chipColor,
      backgroundColor: Colors.transparent,
      side: BorderSide(color: borderColor),
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      visualDensity: VisualDensity.compact,
    );
  }

  String _formatReminder(DateTime dt) {
    final months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month]} ${dt.year}, $hour:$minute';
  }
}
