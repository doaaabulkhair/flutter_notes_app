import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/notes_cubit.dart';
import '../model/note_model.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteModel? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _content;
  late final bool _isNew;

  @override
  void initState() {
    super.initState();
    _isNew = widget.note == null;
    _title = TextEditingController(text: widget.note?.title ?? '');
    _content = TextEditingController(text: widget.note?.content ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _save(BuildContext context) async {
    final cubit = BlocProvider.of<NotesCubit>(context);
    final t = _title.text.trim();
    final c = _content.text.trim();
    if (_isNew) {
      if (t.isEmpty && c.isEmpty) {
        Navigator.pop(context);
        return;
      }
      await cubit.addNote(NoteModel(title: t, content: c, updatedAt: DateTime.now()));
    } else {
      final note = widget.note!;
      note.title = t;
      note.content = c;
      note.updatedAt = DateTime.now();
      await cubit.updateNote(note);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final titleText = _isNew ? 'New Note' : 'Edit Note';
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(titleText),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _save(context),
          child: const Text('Done'),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              CupertinoTextField(
                controller: _title,
                placeholder: 'Title',
                decoration: const BoxDecoration(color: CupertinoColors.secondarySystemBackground),
                padding: const EdgeInsets.all(12),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: CupertinoTextField(
                  controller: _content,
                  placeholder: 'Note',
                  expands: true,
                  minLines: null,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const BoxDecoration(color: CupertinoColors.secondarySystemBackground),
                  padding: const EdgeInsets.all(12),
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
