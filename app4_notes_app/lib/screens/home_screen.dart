import 'package:material_ui/material_ui.dart';

import '../logic/storage.dart';
import '../models/note.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Note> notes = [];
  final searchInput = TextEditingController();
  bool isLoading = true;
  bool canSave = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchInput.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final saved = await loadNotes();
      if (!mounted) return;
      setState(() {
        notes.addAll(saved);
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      // Do not save over notes that could not be read.
      setState(() {
        canSave = false;
        isLoading = false;
      });
      showMessage('Could not load your saved notes.');
    }
  }

  Future<void> save() async {
    if (!canSave) return;
    try {
      final ok = await saveNotes(List.of(notes));
      if (!ok && mounted) showMessage('Could not save. Try again.');
    } catch (_) {
      if (mounted) showMessage('Could not save. Try again.');
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Search results, with pinned notes first and then the newest.
  List<Note> get shown {
    final query = searchInput.text.trim().toLowerCase();
    final list = notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(query) ||
              note.body.toLowerCase().contains(query),
        )
        .toList();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  Future<void> openEditor([Note? old]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => EditorScreen(note: old)),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (old == null) {
        notes.add(result);
      } else {
        notes[notes.indexOf(old)] = result;
      }
    });
    save();
  }

  void replace(Note old, Note changed) {
    setState(() => notes[notes.indexOf(old)] = changed);
    save();
  }

  void delete(Note note) {
    setState(() => notes.remove(note));
    save();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Note deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() => notes.add(note));
              save();
            },
          ),
        ),
      );
  }

  String time(DateTime value) {
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.day}/${value.month}/${value.year}, ${value.hour}:$minute';
  }

  Widget noteCard(Note note) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        onTap: () => openEditor(note),
        leading: Checkbox(
          value: note.isDone,
          semanticLabel: 'Done',
          onChanged: (value) => replace(note, note.copyWith(isDone: value)),
        ),
        title: Text(
          note.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            decoration: note.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.body.isNotEmpty)
              Text(note.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(time(note.updatedAt)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
              icon: Icon(
                note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              onPressed: () =>
                  replace(note, note.copyWith(isPinned: !note.isPinned)),
            ),
            IconButton(
              tooltip: 'Delete note',
              icon: const Icon(Icons.delete_outline),
              color: Theme.of(context).colorScheme.error,
              onPressed: () => delete(note),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = shown;

    return Scaffold(
      appBar: AppBar(title: const Text('Campus Notes')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  // Row 0 is the search box. The rest are notes.
                  itemCount: list.isEmpty ? 2 : list.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TextField(
                          controller: searchInput,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Search notes',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: searchInput.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    icon: const Icon(Icons.close),
                                    onPressed: () =>
                                        setState(searchInput.clear),
                                  ),
                          ),
                        ),
                      );
                    }
                    if (list.isEmpty) {
                      return Text(
                        notes.isEmpty
                            ? 'No notes yet. Tap Add Note.'
                            : 'No notes match your search.',
                        textAlign: TextAlign.center,
                      );
                    }
                    return noteCard(list[index - 1]);
                  },
                ),
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: isLoading ? null : openEditor,
            child: const Text('Add Note'),
          ),
        ),
      ),
    );
  }
}
