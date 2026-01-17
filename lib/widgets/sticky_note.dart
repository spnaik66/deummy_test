import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/sticky_note_service.dart';

class StickyNoteWidget extends StatelessWidget {
  const StickyNoteWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StickyNoteService>(
      builder: (context, service, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sticky Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Add Note',
                  onPressed: () => _showAddNoteDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (service.notes.isEmpty)
              const Center(
                child: Text('No notes yet. Add some notes to get started!'),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: service.notes.map((note) {
                  return _StickyNoteCard(
                    note: note,
                    onDelete: () => _showDeleteConfirmation(context, note),
                    onEdit: () => _showEditNoteDialog(context, note),
                  );
                }).toList(),
              ),
          ],
        );
      },
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Sticky Note'),
        content: TextField(
          controller: contentController,
          decoration: const InputDecoration(
            hintText: 'Enter your note',
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (contentController.text.isNotEmpty) {
                final service = Provider.of<StickyNoteService>(context, listen: false);
                service.addNote(contentController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Note added successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditNoteDialog(BuildContext context, StickyNote note) {
    final contentController = TextEditingController(text: note.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Sticky Note'),
        content: TextField(
          controller: contentController,
          decoration: const InputDecoration(
            hintText: 'Edit your note',
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (contentController.text.isNotEmpty) {
                final service = Provider.of<StickyNoteService>(context, listen: false);
                service.updateNote(StickyNote(
                  id: note.id,
                  content: contentController.text,
                  color: note.color,
                  createdAt: note.createdAt,
                ));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Note updated successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, StickyNote note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final service = Provider.of<StickyNoteService>(context, listen: false);
              service.deleteNote(note.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Note deleted successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _StickyNoteCard extends StatelessWidget {
  final StickyNote note;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _StickyNoteCard({
    required this.note,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Color(int.parse(note.color.replaceAll('#', '0xFF'))),
      child: Container(
        height: 300,
        width: 200,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18),
                  onPressed: onDelete,
                ),
              ],
            ),
            Expanded(
              child: Text(
                note.content,
                style: const TextStyle(fontSize: 14, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 