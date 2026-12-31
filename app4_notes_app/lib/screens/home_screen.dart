import 'package:material_ui/material_ui.dart';

import '../logic/storage.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import 'editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Note> notes = [];
  final searchInput = TextEditingController();
  String filter = 'All';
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

  // Filter and search, with pinned notes first and then the newest.
  List<Note> get shown {
    final query = searchInput.text.trim().toLowerCase();
    final code = query.replaceAll(' ', '');
    final list = notes.where((note) {
      if (filter == 'Open' && note.isDone) return false;
      if (filter == 'Done' && !note.isDone) return false;
      return note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query) ||
          note.course.toLowerCase().replaceAll(' ', '').contains(code);
    }).toList();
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

  Widget controls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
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
                    onPressed: () => setState(searchInput.clear),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'All', label: Text('All')),
            ButtonSegment(value: 'Open', label: Text('Open')),
            ButtonSegment(value: 'Done', label: Text('Done')),
          ],
          selected: {filter},
          onSelectionChanged: (picked) => setState(() => filter = picked.first),
        ),
        const SizedBox(height: 16),
      ],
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
                  // Row 0 is the search and filter. The rest are notes.
                  itemCount: list.isEmpty ? 2 : list.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) return controls();
                    if (list.isEmpty) {
                      return Text(
                        notes.isEmpty
                            ? 'No notes yet. Tap Add Note.'
                            : 'No notes match.',
                        textAlign: TextAlign.center,
                      );
                    }
                    final note = list[index - 1];
                    return NoteCard(
                      key: ObjectKey(note),
                      note: note,
                      onTap: () => openEditor(note),
                      onDone: (value) =>
                          replace(note, note.copyWith(isDone: value)),
                      onPin: () => replace(
                        note,
                        note.copyWith(isPinned: !note.isPinned),
                      ),
                      onDelete: () => delete(note),
                    );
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
