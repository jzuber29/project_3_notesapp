import 'package:flutter/material.dart';
import 'package:project_3_notesapp/database/notes_database.dart';
import 'package:project_3_notesapp/screens/note_card.dart';
import 'package:project_3_notesapp/screens/note_dialog.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    final fetchedNotes = await NotesDatabase.instance.getNotes();
    setState(() {
      notes = List<Map<String, dynamic>>.from(fetchedNotes);
    });
  }

  final List<Color> noteColors = [
    const Color(0xFFFFF59D),
    const Color(0xFFB39DDB),
    const Color(0xFF80DEEA),
    const Color(0xFFA5D6A7),
    const Color(0xFFFFAB91),
    const Color(0xFF90CAF9),
  ];

  void showNoteDialog({
    int? noteId,
    String? title,
    String? description,
    int colorIndex = 0,
  }) {
    showDialog(
      context: context,
      builder: (_) => NoteDialog(
        noteId: noteId,
        title: title,
        content: description,
        colorIndex: colorIndex,
        noteColors: noteColors,
        onNoteSaved: (newTitle, newDescription, selectedColorIndex, currentDate) async {
          if (noteId == null) {
            await NotesDatabase.instance.addNote(
              newTitle,
              newDescription,
              currentDate.toIso8601String(),
              selectedColorIndex,
            );
          } else {
            await NotesDatabase.instance.updateNote(
              noteId,
              newTitle,
              newDescription,
              currentDate.toIso8601String(),
              selectedColorIndex,
            );
          }
          fetchNotes();
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Notes',
          style: TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.w500),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showNoteDialog(),
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.black87),
      ),
      body: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_outlined, size: 80, color: Colors.grey[600]),
                  const SizedBox(height: 20),
                  Text(
                    "No notes found",
                    style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500, fontSize: 20),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: notes.length,
                itemBuilder: (context, index) {
                  final note = notes[index];
                  return NoteCard(
                    note: note,
                    noteColors: noteColors,
                    onTap: () => showNoteDialog(
                      noteId: note['id'],
                      title: note['title'],
                      description: note['description'],
                      colorIndex: note['color'],
                    ),
                    onDelete: () async {
                      await NotesDatabase.instance.deleteNote(note['id']);
                      fetchNotes();
                    },
                  );
                },
              ),
            ),
    );
  }
}
