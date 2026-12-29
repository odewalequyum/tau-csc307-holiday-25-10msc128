import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NotesManagerApp());

class NoteTaskItem {
  NoteTaskItem({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.isCompleted = false,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool isCompleted;
  final bool isPinned;

  NoteTaskItem copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? isCompleted,
    bool? isPinned,
  }) {
    return NoteTaskItem(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
        'isCompleted': isCompleted,
        'isPinned': isPinned,
      };

  factory NoteTaskItem.fromJson(Map<String, dynamic> json) => NoteTaskItem(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        isCompleted: json['isCompleted'] as bool? ?? false,
        isPinned: json['isPinned'] as bool? ?? false,
      );
}

class NotesManagerApp extends StatelessWidget {
  const NotesManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Offline Notes & Task Manager',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepPurple),
      home: const NotesHomeScreen(),
    );
  }
}

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  static const _storageKey = 'tau_csc307_notes_v1';

  final TextEditingController _searchController = TextEditingController();
  List<NoteTaskItem> _items = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _items = decoded
          .map((e) => NoteTaskItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  List<NoteTaskItem> get _filteredItems {
    final q = _query.trim().toLowerCase();
    final list = q.isEmpty
        ? List<NoteTaskItem>.from(_items)
        : _items.where((item) {
            return item.title.toLowerCase().contains(q) ||
                item.body.toLowerCase().contains(q);
          }).toList();

    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  Future<void> _openEditor({NoteTaskItem? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'New Note / Task' : 'Edit Note / Task'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: bodyCtrl,
                  decoration: const InputDecoration(labelText: 'Details'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final now = DateTime.now();
      setState(() {
        if (existing == null) {
          _items.add(
            NoteTaskItem(
              id: now.microsecondsSinceEpoch.toString(),
              title: titleCtrl.text.trim(),
              body: bodyCtrl.text.trim(),
              updatedAt: now,
            ),
          );
        } else {
          final idx = _items.indexWhere((e) => e.id == existing.id);
          if (idx != -1) {
            _items[idx] = existing.copyWith(
              title: titleCtrl.text.trim(),
              body: bodyCtrl.text.trim(),
              updatedAt: now,
            );
          }
        }
      });
      await _saveItems();
    }
  }

  Future<void> _toggleComplete(NoteTaskItem item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx == -1) return;
    setState(() {
      _items[idx] = item.copyWith(isCompleted: !item.isCompleted);
    });
    await _saveItems();
  }

  Future<void> _togglePin(NoteTaskItem item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx == -1) return;
    setState(() {
      _items[idx] = item.copyWith(
        isPinned: !item.isPinned,
        updatedAt: DateTime.now(),
      );
    });
    await _saveItems();
  }

  Future<void> _deleteItem(NoteTaskItem item) async {
    setState(() => _items.removeWhere((e) => e.id == item.id));
    await _saveItems();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Notes & Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBar(
              controller: _searchController,
              hintText: 'Search notes or tasks...',
              leading: const Icon(Icons.search),
              trailing: _query.isEmpty
                  ? null
                  : [
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                    ],
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : items.isEmpty
                    ? const Center(child: Text('No notes or tasks yet.'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: item.isCompleted,
                                onChanged: (_) => _toggleComplete(item),
                              ),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  decoration: item.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${item.body.isEmpty ? 'No details' : item.body}\n${item.updatedAt.toLocal().toString().substring(0, 16)}',
                              ),
                              isThreeLine: true,
                              onTap: () => _openEditor(existing: item),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      item.isPinned
                                          ? Icons.push_pin
                                          : Icons.push_pin_outlined,
                                    ),
                                    onPressed: () => _togglePin(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteItem(item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
